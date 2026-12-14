from pathlib import Path

DATASET_DIR = Path("dataset")

print("Dataset folder:", DATASET_DIR.resolve())
print()

if not DATASET_DIR.exists():
    print("ERROR: Dataset folder does not exist.")
    exit()

classes = [folder for folder in DATASET_DIR.iterdir() if folder.is_dir()]

if not classes:
    print("No class folders found yet.")
    print("We will add the dataset next.")
else:
    print("Classes found:")
    
    for folder in sorted(classes):
        image_count = sum(
            1 for file in folder.iterdir()
            if file.suffix.lower() in [".jpg", ".jpeg", ".png", ".bmp"]
        )
        
        print(f"{folder.name}: {image_count} images")

print()
print("Dataset check completed.")