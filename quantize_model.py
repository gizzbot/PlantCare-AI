import tensorflow as tf
from pathlib import Path

MODEL_PATH = Path("models/plant_disease_model.keras")
OUTPUT_PATH = Path("mobile_export/plant_disease_model_float16.tflite")

print("Loading Keras model...")
model = tf.keras.models.load_model(MODEL_PATH)

print("Starting Float16 optimization...")

converter = tf.lite.TFLiteConverter.from_keras_model(model)

converter.optimizations = [tf.lite.Optimize.DEFAULT]
converter.target_spec.supported_types = [tf.float16]

tflite_model = converter.convert()

OUTPUT_PATH.parent.mkdir(exist_ok=True)

with open(OUTPUT_PATH, "wb") as f:
    f.write(tflite_model)

original_size = Path(
    "mobile_export/plant_disease_model.tflite"
).stat().st_size / (1024 * 1024)

optimized_size = OUTPUT_PATH.stat().st_size / (1024 * 1024)

print("\nOptimization completed!")
print(f"Original model size: {original_size:.2f} MB")
print(f"Float16 model size: {optimized_size:.2f} MB")
print(f"Saved: {OUTPUT_PATH}")