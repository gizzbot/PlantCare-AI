import os
import csv
import cv2
import numpy as np
from PIL import Image

def estimate_severity(image):
    """
    Experimental candidate lesion detection using:
    - HSV colour information
    - LAB local contrast
    - Yellow halo detection near dark candidate spots
    - Leaf boundary exclusion
    - Connected component filtering

    This is NOT a validated bacterial lesion detector.
    """

    image_array = np.array(image)
    hsv = cv2.cvtColor(image_array, cv2.COLOR_RGB2HSV)
    h, s, v = cv2.split(hsv)

    # STEP 1: Leaf segmentation
    leaf_mask = (
        (h >= 5) &
        (h <= 100) &
        (s >= 35) &
        (v >= 25)
    ).astype(np.uint8) * 255

    kernel = np.ones((5, 5), np.uint8)

    leaf_mask = cv2.morphologyEx(
        leaf_mask, cv2.MORPH_CLOSE, kernel
    )

    leaf_mask = cv2.morphologyEx(
        leaf_mask, cv2.MORPH_OPEN, kernel
    )

    contours, _ = cv2.findContours(
        leaf_mask,
        cv2.RETR_EXTERNAL,
        cv2.CHAIN_APPROX_SIMPLE
    )

    if not contours:
        return None, None, image_array, None, None, 0

    largest_contour = max(
        contours,
        key=cv2.contourArea
    )

    clean_leaf_mask = np.zeros_like(leaf_mask)

    cv2.drawContours(
        clean_leaf_mask,
        [largest_contour],
        -1,
        255,
        thickness=cv2.FILLED
    )

    leaf_pixels = np.count_nonzero(clean_leaf_mask)

    if leaf_pixels == 0:
        return None, None, image_array, None, None, 0

    # STEP 2: Exclude the leaf boundary
    inner_leaf_mask = cv2.erode(
        clean_leaf_mask,
        np.ones((11, 11), np.uint8),
        iterations=1
    )

    # STEP 3: Detect dark brown candidate spots
    brown_mask = (
        (h >= 5) &
        (h <= 25) &
        (s >= 40) &
        (v >= 25) &
        (v <= 165)
    )

    dark_mask = (
        (v <= 90) &
        (s >= 25)
    )

    dark_colour = (
        brown_mask | dark_mask
    ).astype(np.uint8) * 255

    
    # STEP 4: Local contrast detection
    lab = cv2.cvtColor(
        image_array,
        cv2.COLOR_RGB2LAB
    )

    L, A, B = cv2.split(lab)

    local_average = cv2.GaussianBlur(
        L,
        (21, 21),
        0
    )

    dark_contrast = (
        local_average.astype(np.int16) -
        L.astype(np.int16)
    ) > 15

    contrast_mask = (
        dark_contrast.astype(np.uint8) * 255
    )

    # Detect dark spots using colour and local contrast
    dark_core = cv2.bitwise_and(
        dark_colour,
        contrast_mask
    )

    # Exclude leaf boundary
    dark_core = cv2.bitwise_and(
        dark_core,
        inner_leaf_mask
    )


    # STEP 5: Detect yellow halos near dark candidate spots
    yellow_mask = (
        (h >= 15) &
        (h <= 38) &
        (s >= 55) &
        (v >= 80) &
        (v <= 220)
    ).astype(np.uint8) * 255

    nearby_region = cv2.dilate(
        dark_core,
        np.ones((11, 11), np.uint8),
        iterations=1
    )

    nearby_yellow = cv2.bitwise_and(
        yellow_mask,
        nearby_region
    )

    # Combine dark spots and nearby yellow regions
    combined_mask = cv2.bitwise_or(
        dark_core,
        nearby_yellow
    )

    combined_mask = cv2.bitwise_and(
        combined_mask,
        inner_leaf_mask
    )

    # STEP 6: Clean candidate regions
    combined_mask = cv2.morphologyEx(
        combined_mask,
        cv2.MORPH_OPEN,
        np.ones((3, 3), np.uint8)
    )

    combined_mask = cv2.morphologyEx(
        combined_mask,
        cv2.MORPH_CLOSE,
        np.ones((3, 3), np.uint8)
    )

    # STEP 7: Connected component filtering
    number, labels, stats, centroids = (
        cv2.connectedComponentsWithStats(
            combined_mask,
            connectivity=8
        )
    )

    affected_mask = np.zeros_like(combined_mask)

    minimum_area = max(
        10,
        int(leaf_pixels * 0.00003)
    )

    maximum_area = int(
        leaf_pixels * 0.10
    )

    lesion_count = 0

    for i in range(1, number):

        area = stats[i, cv2.CC_STAT_AREA]
        width = stats[i, cv2.CC_STAT_WIDTH]
        height = stats[i, cv2.CC_STAT_HEIGHT]

        # Ignore tiny and unusually large regions
        if not (minimum_area <= area <= maximum_area):
            continue

        # Ignore very long, thin regions such as veins
        aspect_ratio = max(width, height) / max(
            1, min(width, height)
        )

        if aspect_ratio > 4:
            continue

        affected_mask[labels == i] = 255
        lesion_count += 1

    # STEP 8: Calculate estimated candidate area
    affected_pixels = np.count_nonzero(affected_mask)

    percentage = (
        affected_pixels / leaf_pixels
    ) * 100

    if percentage < 10:
        severity = "Low"
    elif percentage <= 30:
        severity = "Moderate"
    else:
        severity = "High"

    # STEP 9: Create visualisation
    highlighted_image = image_array.copy()

    red_overlay = highlighted_image.copy()
    red_overlay[affected_mask > 0] = (255, 0, 0)

    highlighted_image = cv2.addWeighted(
        highlighted_image,
        0.65,
        red_overlay,
        0.35,
        0
    )

    lesion_contours, _ = cv2.findContours(
        affected_mask,
        cv2.RETR_EXTERNAL,
        cv2.CHAIN_APPROX_SIMPLE
    )

    cv2.drawContours(
        highlighted_image,
        lesion_contours,
        -1,
        (255, 255, 0),
        2
    )

    return (
        percentage,
        severity,
        highlighted_image,
        clean_leaf_mask,
        affected_mask,
        lesion_count
    )

def detect_bacterial_candidates(image, leaf_mask):
    """
    Experimental bacterial-spot candidate detection.

    Uses brown colour information and connected-component
    filtering to reduce vein-related false detections.

    This is not a validated disease detector.
    """

    image_array = np.array(image.convert("RGB"))

    hsv = cv2.cvtColor(
        image_array,
        cv2.COLOR_RGB2HSV
    )

    h, s, v = cv2.split(hsv)

    # STEP 1: Detect brown-coloured candidate pixels
    brown_mask = (
        (h >= 5) &
        (h <= 25) &
        (s >= 35) &
        (v >= 30) &
        (v <= 180)
    ).astype(np.uint8) * 255

    # STEP 2: Restrict detection to the inner leaf region
    safe_leaf_mask = cv2.erode(
        leaf_mask,
        np.ones((15, 15), np.uint8),
        iterations=1
    )
    print(
        "Original leaf pixels:",
        np.count_nonzero(leaf_mask)
    )

    print(
        "Inner leaf pixels:",
        np.count_nonzero(safe_leaf_mask)
    )

    brown_mask = cv2.bitwise_and(
        brown_mask,
        safe_leaf_mask
    )

    # STEP 3: Remove small noise and connect nearby pixels
    brown_mask = cv2.morphologyEx(
        brown_mask,
        cv2.MORPH_OPEN,
        np.ones((3, 3), np.uint8)
    )

    brown_mask = cv2.morphologyEx(
        brown_mask,
        cv2.MORPH_CLOSE,
        np.ones((5, 5), np.uint8)
    )

    # STEP 4: Filter connected components
    number, labels, stats, centroids = (
        cv2.connectedComponentsWithStats(
            brown_mask,
            connectivity=8
        )
    )

    candidate_mask = np.zeros_like(brown_mask)

    leaf_pixels = np.count_nonzero(leaf_mask)

    minimum_area = max(8, int(leaf_pixels * 0.00002))
    maximum_area = int(leaf_pixels * 0.05)

    candidate_count = 0

    for i in range(1, number):

        area = stats[i, cv2.CC_STAT_AREA]
        width = stats[i, cv2.CC_STAT_WIDTH]
        height = stats[i, cv2.CC_STAT_HEIGHT]

        if not (minimum_area <= area <= maximum_area):
            continue

        aspect_ratio = max(width, height) / max(
            1, min(width, height)
        )

        # Reject very elongated regions, which may be veins
        if aspect_ratio > 3:
            continue

        candidate_mask[labels == i] = 255
        candidate_count += 1

    # STEP 5: Calculate candidate area
    affected_pixels = np.count_nonzero(candidate_mask)

    percentage = (
        affected_pixels / leaf_pixels * 100
        if leaf_pixels > 0 else 0
    )
    print(
        "Detected candidate pixels:",
        np.count_nonzero(candidate_mask)
    )
    return candidate_mask, percentage, candidate_count



# Test dataset location
TEST_DIR = "data/test"

class_names = [
    "Tomato___Bacterial_spot",
    "Tomato___Early_blight",
    "Tomato___healthy",
    "Tomato___Late_blight",
    "Tomato___Tomato_Yellow_Leaf_Curl_Virus"
]

results = []

print("\nSEVERITY EVALUATION STARTED")
print("=" * 60)

for class_name in class_names:

    folder = os.path.join(TEST_DIR, class_name)
    if not os.path.isdir(folder):
        print(f"Folder not found: {folder}")
        continue

    total_images = 0
    detected_images = 0
    total_area = 0
    total_regions = 0
    valid_images = 0

    for filename in os.listdir(folder):

        if not filename.lower().endswith((".jpg", ".jpeg", ".png")):
            continue

        image_path = os.path.join(folder, filename)

        try:
            image = Image.open(image_path).convert("RGB")

            percentage, severity, highlighted, leaf_mask, affected_mask, lesion_count = (
                estimate_severity(image)
            )

            total_images += 1

            if percentage is not None:
                valid_images += 1
                total_area += percentage
                total_regions += lesion_count

                if percentage > 0:
                    detected_images += 1

        except Exception as e:
            print(f"Error processing {filename}: {e}")

    average_area = (
        total_area / valid_images if valid_images > 0 else 0
    )

    average_regions = (
        total_regions / valid_images if valid_images > 0 else 0
    )

    detection_rate = (
        detected_images / valid_images * 100
        if valid_images > 0 else 0
    )

    results.append({
        "Class": class_name,
        "Images": total_images,
        "Valid Images": valid_images,
        "Average Candidate Area (%)": round(average_area, 3),
        "Average Candidate Regions": round(average_regions, 2),
        "Images With Candidates (%)": round(detection_rate, 2)
    })

    print(f"\nClass: {class_name}")
    print(f"Images processed: {total_images}")
    print(f"Average candidate area: {average_area:.3f}%")
    print(f"Average candidate regions: {average_regions:.2f}")
    print(f"Images with candidates: {detection_rate:.2f}%")

# Save results
with open("severity_evaluation.csv", "w", newline="") as file:
    writer = csv.DictWriter(file, fieldnames=results[0].keys())
    writer.writeheader()
    writer.writerows(results)

print("\n" + "=" * 60)
print("SEVERITY EVALUATION COMPLETED")
print("Results saved to severity_evaluation.csv")# Test dataset location
# ==========================================
# VISUAL DIAGNOSTIC: 5 HEALTHY + 5 DISEASED
# ==========================================

from PIL import ImageDraw

diagnostic_classes = [
    "Tomato___healthy",
    "Tomato___Bacterial_spot"
]

output_dir = "severity_diagnostics"
os.makedirs(output_dir, exist_ok=True)

print("\nGENERATING VISUAL DIAGNOSTICS")
print("=" * 60)

for class_name in diagnostic_classes:

    folder = os.path.join(TEST_DIR, class_name)

    class_output = os.path.join(output_dir, class_name)
    os.makedirs(class_output, exist_ok=True)

    image_files = sorted([
        f for f in os.listdir(folder)
        if f.lower().endswith((".jpg", ".jpeg", ".png"))
    ])[:5]

    for filename in image_files:

        image_path = os.path.join(folder, filename)

        image = Image.open(image_path).convert("RGB")

        percentage, severity, highlighted, leaf_mask, affected_mask, lesion_count = (
            estimate_severity(image)
        )

        original = image.resize((256, 256))

        overlay = Image.fromarray(highlighted).resize((256, 256))

        if leaf_mask is not None:
            leaf_visual = Image.fromarray(leaf_mask).convert("RGB").resize((256, 256))
        else:
            leaf_visual = Image.new("RGB", (256, 256), "black")

        if affected_mask is not None:
            affected_visual = Image.fromarray(affected_mask).convert("RGB").resize((256, 256))
        else:
            affected_visual = Image.new("RGB", (256, 256), "black")

        # Create a 2x2 diagnostic image
        canvas = Image.new("RGB", (512, 560), "white")

        canvas.paste(original, (0, 48))
        canvas.paste(overlay, (256, 48))
        canvas.paste(leaf_visual, (0, 304))
        canvas.paste(affected_visual, (256, 304))

        draw = ImageDraw.Draw(canvas)

        draw.text((10, 15), "Original Image", fill="black")
        draw.text((266, 15), "Detected Overlay", fill="black")
        draw.text((10, 280), "Leaf Mask", fill="black")
        draw.text((266, 280), "Candidate Mask", fill="black")

        result = (
            f"Area: {percentage:.2f}% | "
            f"Regions: {lesion_count} | "
            f"Severity: {severity}"
            if percentage is not None
            else "Leaf segmentation failed"
        )

        draw.text((10, 535), result, fill="black")

        output_path = os.path.join(
            class_output,
            filename.rsplit(".", 1)[0] + "_diagnostic.jpg"
        )

        canvas.save(output_path)

        print(f"Saved: {output_path}")

print("\nDIAGNOSTICS COMPLETED")


# ==========================================
# TEST NEW BACTERIAL CANDIDATE DETECTOR
# ==========================================

print("\nTESTING NEW BACTERIAL CANDIDATE DETECTOR")
print("=" * 60)

for class_name in [
    "Tomato___healthy",
    "Tomato___Bacterial_spot"
]:

    folder = os.path.join(TEST_DIR, class_name)

    output_folder = os.path.join(
        "bacterial_method_results",
        class_name
    )

    os.makedirs(output_folder, exist_ok=True)

    image_files = sorted([
        f for f in os.listdir(folder)
        if f.lower().endswith((".jpg", ".jpeg", ".png"))
    ])[:5]

    for filename in image_files:

        image_path = os.path.join(folder, filename)

        image = Image.open(image_path).convert("RGB")

        # Obtain leaf mask from existing segmentation
        _, _, _, leaf_mask, _, _ = estimate_severity(image)

        if leaf_mask is None:
            print(f"Leaf segmentation failed: {filename}")
            continue

        # Run new bacterial candidate detector
        candidate_mask, percentage, count = (
            detect_bacterial_candidates(image, leaf_mask)
        )

        # Create visual overlay
        original = np.array(image)

        overlay = original.copy()
        overlay[candidate_mask > 0] = (255, 0, 0)

        highlighted = cv2.addWeighted(
            original, 0.65,
            overlay, 0.35,
            0
        )

        # Save side-by-side comparison
        comparison = np.concatenate(
            [original, highlighted],
            axis=1
        )

        output_path = os.path.join(
            output_folder,
            filename.rsplit(".", 1)[0] + "_new_method.jpg"
        )

        Image.fromarray(comparison).save(output_path)

        print(
            f"{class_name} | {filename} | "
            f"Area: {percentage:.3f}% | "
            f"Regions: {count}"
        )

print("\nNEW METHOD TEST COMPLETED")


# ==========================================
# FULL EVALUATION OF NEW BACTERIAL DETECTOR
# ==========================================

print("\nFULL BACTERIAL DETECTOR EVALUATION")
print("=" * 60)

for class_name in [
    "Tomato___healthy",
    "Tomato___Bacterial_spot"
]:

    folder = os.path.join(TEST_DIR, class_name)

    total = 0
    detected = 0
    total_area = 0
    total_regions = 0
    valid = 0

    for filename in os.listdir(folder):

        if not filename.lower().endswith(
            (".jpg", ".jpeg", ".png")
        ):
            continue

        image_path = os.path.join(folder, filename)

        try:
            image = Image.open(image_path).convert("RGB")

            _, _, _, leaf_mask, _, _ = estimate_severity(image)

            if leaf_mask is None:
                continue

            mask, area, regions = detect_bacterial_candidates(
                image, leaf_mask
            )

            total += 1
            valid += 1
            total_area += area
            total_regions += regions

            if regions > 0:
                detected += 1

        except Exception as e:
            print(f"Error: {filename}: {e}")

    average_area = (
        total_area / valid if valid else 0
    )

    average_regions = (
        total_regions / valid if valid else 0
    )

    detection_rate = (
        detected / valid * 100 if valid else 0
    )

    print(f"\nClass: {class_name}")
    print(f"Images processed: {total}")
    print(f"Average candidate area: {average_area:.3f}%")
    print(f"Average candidate regions: {average_regions:.2f}")
    print(f"Images with candidates: {detection_rate:.2f}%")

print("\nFULL EVALUATION COMPLETED")
