
from pathlib import Path
import random
import shutil

# Location of the already extracted PlantVillage dataset
SOURCE = (
    Path.home()
    / "tensorflow_datasets"
    / "downloads"
    / "extracted"
    / "ZIP.data.mend.com_publ-file_data_tywb_file_d565-c1rDQyRTmE0CqGGXmH53WlQp0NWefMfDW89aj1A0m5D_A"
    / "Plant_leave_diseases_dataset_without_augmentation"
)

# Destination: dataset folder inside this project
DESTINATION = Path(__file__).resolve().parent / "dataset"

# Five classes for our first model
SELECTED_CLASSES = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___healthy",
    "Tomato___Late_blight",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus",
]

IMAGES_PER_CLASS = 1000
IMAGE_EXTENSIONS = {".jpg", ".jpeg", ".png"}

random.seed(42)

def main():
    if not SOURCE.exists():
        print("ERROR: Source dataset folder was not found.")
        print(SOURCE)
        return

    DESTINATION.mkdir(parents=True, exist_ok=True)

    print("Preparing tomato disease dataset...\n")

    total_copied = 0

    for class_name in SELECTED_CLASSES:
        source_folder = SOURCE / class_name

        if not source_folder.exists():
            print(f"ERROR: Missing class folder: {class_name}")
            return

        images = [
            file for file in source_folder.iterdir()
            if file.is_file()
            and file.suffix.lower() in IMAGE_EXTENSIONS
        ]

        random.shuffle(images)
        selected_images = images[:IMAGES_PER_CLASS]

        destination_folder = DESTINATION / class_name
        destination_folder.mkdir(parents=True, exist_ok=True)

        copied = 0

        for index, image_path in enumerate(selected_images):
            new_name = f"{class_name}_{index:04d}{image_path.suffix.lower()}"
            shutil.copy2(image_path, destination_folder / new_name)
            copied += 1

        total_copied += copied

        print(f"{class_name}: {copied} images copied")

    print("\n--------------------------------")
    print("DATASET PREPARATION COMPLETED")
    print("--------------------------------")
    print(f"Total images copied: {total_copied}")
    print(f"Dataset location: {DESTINATION}")

if __name__ == "__main__":
    main()
