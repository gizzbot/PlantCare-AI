import tensorflow as tf
import numpy as np
from pathlib import Path
from PIL import Image

KERAS_PATH = "models/plant_disease_model.keras"

ORIGINAL_PATH = "mobile_export/plant_disease_model.tflite"
FLOAT16_PATH = "mobile_export/plant_disease_model_float16.tflite"

TEST_DIR = Path("data/test")
IMAGE_SIZE = (224, 224)

CLASS_NAMES = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___healthy"
]

print("Loading models...")

keras_model = tf.keras.models.load_model(KERAS_PATH)

original_interpreter = tf.lite.Interpreter(
    model_path=ORIGINAL_PATH
)
original_interpreter.allocate_tensors()

float16_interpreter = tf.lite.Interpreter(
    model_path=FLOAT16_PATH
)
float16_interpreter.allocate_tensors()


def predict_tflite(interpreter, image_array):
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    input_data = image_array.astype(
        input_details[0]["dtype"]
    )

    interpreter.set_tensor(
        input_details[0]["index"],
        input_data
    )

    interpreter.invoke()

    prediction = interpreter.get_tensor(
        output_details[0]["index"]
    )[0]

    return prediction.astype(np.float32)


print("\nComparing predictions...\n")

all_passed = True

for class_name in CLASS_NAMES:

    class_folder = TEST_DIR / class_name
    images = sorted(class_folder.glob("*"))

    if not images:
        print("No images found:", class_name)
        all_passed = False
        continue

    image_path = images[0]

    image = Image.open(image_path).convert("RGB")
    image = image.resize(IMAGE_SIZE)

    image_array = np.asarray(
        image, dtype=np.float32
    )

    image_array = np.expand_dims(
        image_array, axis=0
    )

    keras_prediction = keras_model.predict(
        image_array, verbose=0
    )[0]

    original_prediction = predict_tflite(
        original_interpreter, image_array
    )

    float16_prediction = predict_tflite(
        float16_interpreter, image_array
    )

    keras_index = np.argmax(keras_prediction)
    original_index = np.argmax(original_prediction)
    float16_index = np.argmax(float16_prediction)

    original_match = keras_index == original_index
    float16_match = keras_index == float16_index

    if not original_match or not float16_match:
        all_passed = False

    difference = np.max(
        np.abs(original_prediction - float16_prediction)
    )

    print("=" * 55)
    print("Test class:", class_name)
    print("Image:", image_path.name)

    print("\nKeras:")
    print(CLASS_NAMES[keras_index])
    print(f"Confidence: {keras_prediction[keras_index] * 100:.2f}%")

    print("\nOriginal TFLite:")
    print(CLASS_NAMES[original_index])
    print(f"Confidence: {original_prediction[original_index] * 100:.2f}%")

    print("\nFloat16 TFLite:")
    print(CLASS_NAMES[float16_index])
    print(f"Confidence: {float16_prediction[float16_index] * 100:.2f}%")

    print("\nKeras and Float16 match:", float16_match)
    print("Original and Float16 max difference:",
          f"{difference:.8f}")

print("\n" + "=" * 55)

if all_passed:
    print("SUCCESS: All model predictions match!")
else:
    print("CHECK REQUIRED: Some predictions differ.")