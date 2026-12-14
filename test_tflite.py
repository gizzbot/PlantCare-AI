
import tensorflow as tf
import numpy as np

from pathlib import Path
from PIL import Image

# Model paths
KERAS_PATH = Path("models/plant_disease_model.keras")
TFLITE_PATH = Path("mobile_export/plant_disease_model.tflite")
TEST_DIR = Path("data/test")

IMAGE_SIZE = (224, 224)

CLASS_NAMES = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___healthy"
]

print("Loading Keras model...")

keras_model = tf.keras.models.load_model(KERAS_PATH)

print("Loading TFLite model...")

interpreter = tf.lite.Interpreter(
    model_path=str(TFLITE_PATH)
)

interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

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

    # Load and preprocess image
    image = Image.open(image_path).convert("RGB")
    image = image.resize(IMAGE_SIZE)

    image_array = np.asarray(
        image,
        dtype=np.float32
    )

    image_array = np.expand_dims(
        image_array,
        axis=0
    )

    # Original Keras prediction
    keras_prediction = keras_model.predict(
        image_array,
        verbose=0
    )[0]

    # TFLite prediction
    interpreter.set_tensor(
        input_details[0]["index"],
        image_array
    )

    interpreter.invoke()

    tflite_prediction = interpreter.get_tensor(
        output_details[0]["index"]
    )[0]

    # Compare results
    keras_index = np.argmax(keras_prediction)
    tflite_index = np.argmax(tflite_prediction)

    max_difference = np.max(
        np.abs(keras_prediction - tflite_prediction)
    )

    same_prediction = keras_index == tflite_index

    if not same_prediction:
        all_passed = False

    print("=" * 55)
    print("Test class:", class_name)
    print("Image:", image_path.name)

    print("\nKeras prediction:")
    print(CLASS_NAMES[keras_index])
    print("Confidence:", f"{keras_prediction[keras_index] * 100:.2f}%")

    print("\nTFLite prediction:")
    print(CLASS_NAMES[tflite_index])
    print("Confidence:", f"{tflite_prediction[tflite_index] * 100:.2f}%")

    print("\nMaximum probability difference:",
          f"{max_difference:.8f}")

    print("Same predicted class:", same_prediction)

print("\n" + "=" * 55)

if all_passed:
    print("SUCCESS: All five predictions match!")
else:
    print("CHECK REQUIRED: Some predictions did not match.")
