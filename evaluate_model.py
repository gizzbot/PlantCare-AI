
import tensorflow as tf
import numpy as np

from pathlib import Path
from sklearn.metrics import (
    classification_report,
    confusion_matrix,
    accuracy_score
)

# Load saved model
model = tf.keras.models.load_model(
    "models/plant_disease_model.keras"
)

# Load test dataset
test_data = tf.keras.utils.image_dataset_from_directory(
    "data/test",
    image_size=(224, 224),
    batch_size=16,
    label_mode="categorical",
    shuffle=False
)

class_names = test_data.class_names

# Get actual labels
y_true = np.concatenate([
    np.argmax(labels.numpy(), axis=1)
    for _, labels in test_data
])

# Get model predictions
predictions = model.predict(test_data)
y_pred = np.argmax(predictions, axis=1)

# Calculate accuracy
accuracy = accuracy_score(y_true, y_pred)

print("\n========== TEST RESULTS ==========")
print(f"Test Accuracy: {accuracy * 100:.2f}%")

# Detailed evaluation
print("\nClassification Report:")
print(
    classification_report(
        y_true,
        y_pred,
        target_names=class_names,
        digits=4
    )
)

# Confusion matrix
print("\nConfusion Matrix:")
print(confusion_matrix(y_true, y_pred))

print("\nEvaluation completed!")
