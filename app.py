
import streamlit as st
import tensorflow as tf
import numpy as np
import cv2
from PIL import Image

st.set_page_config(
    page_title="Plant Disease Detection",
    page_icon="🌿",
    layout="centered"
)

CLASS_NAMES = [
    "Tomato Bacterial Spot",
    "Tomato Early Blight",
    "Tomato Late Blight",
    "Tomato Yellow Leaf Curl Virus",
    "Tomato Healthy"
]


@st.cache_resource
def load_model():
    return tf.keras.models.load_model(
        "models/plant_disease_model.keras"
    )


model = load_model()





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
        np.ones((7, 7), np.uint8),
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

    # Dark spots must satisfy colour and contrast conditions
    dark_core = cv2.bitwise_and(
        dark_colour,
        contrast_mask
    )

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
        leaf_pixels * 0.015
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
    """

    image_array = np.array(image.convert("RGB"))

    hsv = cv2.cvtColor(
        image_array,
        cv2.COLOR_RGB2HSV
    )

    h, s, v = cv2.split(hsv)

    # Detect brown-coloured candidate pixels
    brown_mask = (
        (h >= 5) &
        (h <= 25) &
        (s >= 35) &
        (v >= 30) &
        (v <= 180)
    ).astype(np.uint8) * 255

    # Exclude the leaf boundary
    safe_leaf_mask = cv2.erode(
        leaf_mask,
        np.ones((15, 15), np.uint8),
        iterations=1
    )

    # Restrict detection to the inner leaf
    brown_mask = cv2.bitwise_and(
        brown_mask,
        safe_leaf_mask
    )

    # Remove noise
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

    # Connected component filtering
    number, labels, stats, centroids = (
        cv2.connectedComponentsWithStats(
            brown_mask,
            connectivity=8
        )
    )

    candidate_mask = np.zeros_like(brown_mask)

    leaf_pixels = np.count_nonzero(leaf_mask)

    minimum_area = max(
        8, int(leaf_pixels * 0.00002)
    )

    maximum_area = int(
        leaf_pixels * 0.05
    )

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

        if aspect_ratio > 3:
            continue

        candidate_mask[labels == i] = 255
        candidate_count += 1

    affected_pixels = np.count_nonzero(
        candidate_mask
    )

    percentage = (
        affected_pixels / leaf_pixels * 100
        if leaf_pixels > 0 else 0
    )

    return candidate_mask, percentage, candidate_count


# Application interface
st.title("🌿 Plant Disease Detection")

st.write(
    "Upload a tomato leaf image to detect its "
    "predicted disease and estimate visible discoloration."
)

st.info(
    "Supported classes: 4 tomato diseases and healthy leaves."
)

uploaded_file = st.file_uploader(
    "Choose a tomato leaf image",
    type=["jpg", "jpeg", "png"]
)


if uploaded_file is not None:

    image = Image.open(uploaded_file).convert("RGB")

    st.image(
        image,
        caption="Uploaded tomato leaf",
        use_container_width=True
    )

    if st.button("Detect Disease", type="primary"):

        with st.spinner("Analysing leaf image..."):

            # Disease classification
            resized_image = image.resize((224, 224))

            image_array = tf.keras.utils.img_to_array(
                resized_image
            )

            image_array = np.expand_dims(
                image_array,
                axis=0
            )

            predictions = model.predict(
                image_array,
                verbose=0
            )[0]

            predicted_index = np.argmax(predictions)

            predicted_class = CLASS_NAMES[predicted_index]

            confidence = predictions[predicted_index] * 100

            # Visible discoloration estimation
            (
                percentage,
                severity,
                highlighted_image,
                clean_leaf_mask,
                affected_mask,
                lesion_count
            ) = estimate_severity(image)

            # Separate experimental bacterial-spot detection
            bacterial_mask = None
            bacterial_percentage = None
            bacterial_count = None

            is_bacterial_spot = (
                "bacterial_spot" in predicted_class.lower()
                or "bacterial spot" in predicted_class.lower()
            )

            if is_bacterial_spot and clean_leaf_mask is not None:

                (
                    bacterial_mask,
                    bacterial_percentage,
                    bacterial_count
                ) = detect_bacterial_candidates(
                    image,
                    clean_leaf_mask
                )

        st.success("Analysis completed!")

        st.subheader("Disease Detection Result")

        st.write("**Predicted disease:**", predicted_class)

        st.metric(
            "Model Confidence",
            f"{confidence:.2f}%"
        )

        st.subheader("Class Probabilities")

        for name, probability in zip(CLASS_NAMES, predictions):

            st.write(
                f"{name}: {probability * 100:.2f}%"
            )

            st.progress(float(probability))

        st.divider()

        # General visible discoloration estimation
        st.subheader("🌱 Visible Discoloration Estimation")

        is_healthy = (
            "healthy" in predicted_class.lower()
        )

        if is_healthy:

            st.info(
                "The classifier predicts a healthy leaf. "
                "Disease severity is not applicable."
            )

        elif percentage is None:

            st.warning(
                "Unable to estimate the leaf area. "
                "Please upload a clearer leaf photograph."
            )

        else:

            col1, col2 = st.columns(2)

            with col1:
                st.metric(
                    "Estimated Affected Area",
                    f"{percentage:.2f}%"
                )

            with col2:
                st.metric(
                    "Candidate Detected Regions",
                    lesion_count
                )

            st.write(
                f"**Preliminary severity category:** {severity}"
            )

            st.subheader("🔍 Visual Analysis")

            col1, col2 = st.columns(2)

            with col1:
                st.image(
                    image,
                    caption="Original Leaf",
                    use_container_width=True
                )

            with col2:
                st.image(
                    clean_leaf_mask,
                    caption="Leaf Segmentation Mask",
                    use_container_width=True
                )

            st.image(
                affected_mask,
                caption="General Candidate Regions",
                use_container_width=True
            )

            st.image(
                highlighted_image,
                caption="Potential Discoloration Overlay",
                use_container_width=True
            )

        # Separate bacterial-spot analysis
        if is_bacterial_spot:

            st.divider()

            st.subheader("🦠 Experimental Bacterial Spot Analysis")

            if bacterial_mask is None:

                st.warning(
                    "Unable to perform bacterial-spot candidate "
                    "analysis because leaf segmentation was unavailable."
                )

            else:

                col1, col2 = st.columns(2)

                with col1:
                    st.metric(
                        "Candidate Area",
                        f"{bacterial_percentage:.3f}%"
                    )

                with col2:
                    st.metric(
                        "Candidate Regions",
                        bacterial_count
                    )

                st.image(
                    bacterial_mask,
                    caption="Experimental Bacterial-Spot Candidate Mask",
                    clamp=True,
                    use_container_width=True
                )

                st.caption(
                    "The mask identifies regions with colour characteristics "
                    "associated with possible bacterial spots."
                )

                st.warning(
                    "These are experimental colour-based candidates, "
                    "not confirmed bacterial lesions or a validated "
                    "disease-severity measurement."
                )

        st.divider()

        st.caption(
            "Results are preliminary. Lighting, shadows, leaf age and "
            "natural colour variations can affect image-processing estimates. "
            "Further validation using manually labelled field images is required."
        )
