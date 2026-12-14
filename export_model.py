
import tensorflow as tf
import json
from pathlib import Path

# Paths
MODEL_PATH = Path("models/plant_disease_model.keras")
EXPORT_DIR = Path("mobile_export")

EXPORT_DIR.mkdir(exist_ok=True)

print("Loading trained MobileNetV2 model...")

# Load existing trained model
model = tf.keras.models.load_model(MODEL_PATH)

# Display model information
print("\nModel input shape:", model.input_shape)
print("Model output shape:", model.output_shape)

# Preserve the exact alphabetical class order
class_names = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___healthy"
]

# Save class names for Android
with open(EXPORT_DIR / "class_names.json", "w") as file:
    json.dump(class_names, file, indent=4)

print("\nConverting model to TensorFlow Lite...")

# Create Float32 TFLite model
converter = tf.lite.TFLiteConverter.from_keras_model(model)

tflite_model = converter.convert()

# Save converted model
tflite_path = EXPORT_DIR / "plant_disease_model.tflite"

with open(tflite_path, "wb") as file:
    file.write(tflite_model)

print("\nConversion completed successfully!")

print("TFLite model saved at:", tflite_path)
print("Model size:", round(tflite_path.stat().st_size / (1024 * 1024), 2), "MB")

print("\nExported class names:")
for index, name in enumerate(class_names):
    print(index, ":", name)
