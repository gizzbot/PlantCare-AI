
import tensorflow as tf
import numpy as np
from pathlib import Path

# Load trained model
model = tf.keras.models.load_model(
    "models/plant_disease_model.keras"
)

# Class names must match the training folder order
class_names = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___Late_blight",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
    "Tomato___healthy",
]

# Ask user for image path
image_path = input("Enter the leaf image path: ").strip().strip('"')

image_path = Path(image_path)

if not image_path.exists():
    print("Error: Image file not found.")
    raise SystemExit

# Load and resize image
image = tf.keras.utils.load_img(
    image_path,
    target_size=(224, 224)
)

# Convert image to array
image_array = tf.keras.utils.img_to_array(image)
image_array = np.expand_dims(image_array, axis=0)

# Predict
predictions = model.predict(image_array, verbose=0)[0]

predicted_index = np.argmax(predictions)
predicted_class = class_names[predicted_index]
confidence = predictions[predicted_index] * 100

# Display result
print("\n========== PREDICTION RESULT ==========")
print("Predicted class:", predicted_class)
print(f"Model confidence: {confidence:.2f}%")

print("\nAll class probabilities:")

for name, probability in zip(class_names, predictions):
    print(f"{name}: {probability * 100:.2f}%")

print("\n=======================================")
