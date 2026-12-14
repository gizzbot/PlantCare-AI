import tensorflow as tf
import numpy as np

from pathlib import Path
from PIL import Image
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix
)

TEST_DIR = Path("data/test")

ORIGINAL_PATH = "mobile_export/plant_disease_model.tflite"
FLOAT16_PATH = "mobile_export/plant_disease_model_float16.tflite"

IMAGE_SIZE = (224, 224)

CLASS_NAMES = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___healthy"
]


def load_interpreter(model_path):
    interpreter = tf.lite.Interpreter(
        model_path=model_path
    )
    interpreter.allocate_tensors()

    return interpreter


def predict(interpreter, image_array):
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    interpreter.set_tensor(
        input_details[0]["index"],
        image_array.astype(input_details[0]["dtype"])
    )

    interpreter.invoke()

    return interpreter.get_tensor(
        output_details[0]["index"]
    )[0].astype(np.float32)


print("Loading original TFLite model...")
original_model = load_interpreter(ORIGINAL_PATH)

print("Loading Float16 TFLite model...")
float16_model = load_interpreter(FLOAT16_PATH)

y_true = []
original_predictions = []
float16_predictions = []

probability_differences = []

print("\nStarting full test evaluation...\n")

for class_index, class_name in enumerate(CLASS_NAMES):

    class_folder = TEST_DIR / class_name

    images = sorted(
        path for path in class_folder.iterdir()
        if path.is_file()
        and path.suffix.lower() in [".jpg", ".jpeg", ".png"]
    )

    print("Processing:", class_name)

    for image_path in images:

        image = Image.open(image_path).convert("RGB")
        image = image.resize(IMAGE_SIZE)

        image_array = np.asarray(
            image, dtype=np.float32
        )

        image_array = np.expand_dims(
            image_array, axis=0
        )

        original_output = predict(
            original_model, image_array
        )

        float16_output = predict(
            float16_model, image_array
        )

        y_true.append(class_index)

        original_predictions.append(
            np.argmax(original_output)
        )

        float16_predictions.append(
            np.argmax(float16_output)
        )

        probability_differences.append(
            np.max(
                np.abs(original_output - float16_output)
            )
        )

print("\n" + "=" * 60)
print("FULL TEST RESULTS")
print("=" * 60)

y_true = np.array(y_true)
original_predictions = np.array(original_predictions)
float16_predictions = np.array(float16_predictions)

original_accuracy = accuracy_score(
    y_true, original_predictions
)

float16_accuracy = accuracy_score(
    y_true, float16_predictions
)

agreement = np.mean(
    original_predictions == float16_predictions
) * 100

print("\nTotal test images:", len(y_true))

print(
    f"Original TFLite accuracy: {original_accuracy * 100:.2f}%"
)

print(
    f"Float16 TFLite accuracy: {float16_accuracy * 100:.2f}%"
)

print(
    f"Prediction agreement: {agreement:.2f}%"
)

print(
    "Mean probability difference:",
    f"{np.mean(probability_differences):.8f}"
)

print(
    "Maximum probability difference:",
    f"{np.max(probability_differences):.8f}"
)

print("\nFLOAT16 CLASSIFICATION REPORT")

print(
    classification_report(
        y_true,
        float16_predictions,
        labels=list(range(len(CLASS_NAMES))),
        target_names=CLASS_NAMES,
        zero_division=0,
        digits=4
    )
)

print("\nFLOAT16 CONFUSION MATRIX")

print(
    confusion_matrix(
        y_true,
        float16_predictions,
        labels=list(range(len(CLASS_NAMES)))
    )
)

print("\nEVALUATION COMPLETED!")