import tensorflow as tf
import numpy as np
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score
from pathlib import Path

TEST_DIR = Path("data/test")
MODEL_PATH = "models/plant_disease_model.keras"

IMG_SIZE = (224, 224)
BATCH_SIZE = 16

test_data = tf.keras.utils.image_dataset_from_directory(
    TEST_DIR,
    image_size=IMG_SIZE,
    batch_size=BATCH_SIZE,
    label_mode="categorical",
    shuffle=False
)

class_names = test_data.class_names

model = tf.keras.models.load_model(MODEL_PATH)

y_true = np.concatenate([y.numpy() for _, y in test_data], axis=0)
y_true = np.argmax(y_true, axis=1)

predictions = model.predict(test_data, verbose=1)
y_pred = np.argmax(predictions, axis=1)

print("\nCLASS ORDER:")
for i, name in enumerate(class_names):
    print(f"{i}: {name}")

print("\nTEST ACCURACY:")
print(f"{accuracy_score(y_true, y_pred) * 100:.2f}%")

print("\nCLASSIFICATION REPORT:")
print(classification_report(
    y_true,
    y_pred,
    target_names=class_names,
    digits=4
))

print("\nCONFUSION MATRIX:")
print(confusion_matrix(y_true, y_pred))

print("\nEvaluation completed.")
