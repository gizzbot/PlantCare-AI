
from pathlib import Path
from sklearn.model_selection import train_test_split
import shutil

SOURCE = Path("dataset")
DESTINATION = Path("data")

CLASSES = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___healthy",
    "Tomato___Late_blight",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
]

IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png"}

def main():
    print("Starting dataset splitting...\n")

    for class_name in CLASSES:
        class_folder = SOURCE / class_name

        images = [
            file for file in class_folder.iterdir()
            if file.is_file()
            and file.suffix.lower() in IMAGE_EXTENSIONS
        ]

        # 70% training, 30% temporary
        train_images, temp_images = train_test_split(
            images,
            test_size=0.30,
            random_state=42
        )

        # Divide remaining 30% equally into validation and testing
        val_images, test_images = train_test_split(
            temp_images,
            test_size=0.50,
            random_state=42
        )

        splits = {
            "train": train_images,
            "validation": val_images,
            "test": test_images,
        }

        for split_name, split_images in splits.items():
            target_folder = DESTINATION / split_name / class_name
            target_folder.mkdir(parents=True, exist_ok=True)

            for image in split_images:
                shutil.copy2(image, target_folder / image.name)

        print(
            f"{class_name}: "
            f"Train={len(train_images)}, "
            f"Validation={len(val_images)}, "
            f"Test={len(test_images)}"
        )

    print("\nDataset splitting completed!")

if __name__ == "__main__":
    main()
