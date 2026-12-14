# PlantCare AI



\*\*Lightweight Plant Disease Detection and Severity Assessment Using Deep Learning\*\*



PlantCare AI is an offline Android application for identifying common tomato leaf diseases using a MobileNetV2-based TensorFlow Lite model. Classification runs directly on the device without requiring a remote inference server.



The project also includes an experimental OpenCV-based visible discoloration estimator. This is a supplementary visual indicator, not a validated measurement of disease severity.



## Features



\- Offline tomato leaf disease classification.

\- Camera and gallery image selection.

\- On-device TensorFlow Lite inference.

\- Prediction confidence display.

\- Experimental visible discoloration estimation using OpenCV.

\- Localized recommendations in English, Hindi, Kannada, Tamil and Telugu.



## Supported Classes



1\. Bacterial Spot

2\. Early Blight

3\. Late Blight

4\. Tomato Yellow Leaf Curl Virus (TYLCV)

5\. Healthy



## Technology Stack



| Component | Technology |

|---|---|

| Android application | Flutter and Dart |

| Deep learning | MobileNetV2 |

| Model training | TensorFlow and Keras |

| Mobile inference | TensorFlow Lite |

| Optimization | Float16 quantization |

| Image processing | OpenCV |

| Evaluation | scikit-learn |



## Model Details



| Parameter | Value |

|---|---|

| Architecture | MobileNetV2 |

| Input dimensions | 224 x 224 |

| Input format | RGB |

| Output classes | 5 |

| Dataset size | 5,000 images |

| Training epochs | 5 |

| Batch size | 16 |



### Dataset Split



| Dataset | Images | Percentage |

|---|---:|---:|

| Training | 3,500 | 70% |

| Validation | 750 | 15% |

| Testing | 750 | 15% |

| Total | 5,000 | 100% |



### Evaluation Results



| Model | Test Accuracy |

|---|---:|

| Keras model | 92.93% |

| Float16 TensorFlow Lite model | 92.80% |



The original TensorFlow Lite model is approximately 8.50 MB. The Float16 version is approximately 4.31 MB, representing a size reduction of approximately 49.31%.



These results are based on the held-out test dataset. They do not establish equivalent performance under real-world field conditions.



## Experimental Discoloration Estimation



The OpenCV module uses image-processing techniques and connected-component analysis to identify candidate discoloured regions.



It displays an estimated visible discoloration percentage and candidate region information.



\*\*Limitation:\*\* This module is experimental and has not been validated as a disease-severity measurement or lesion-segmentation method. Healthy leaves may also produce candidate regions. Its output should be treated as an approximate visual indicator.



## Project Structure



```text

PlantCare-AI/

|-- plant\_disease\_app/

|   |-- android/

|   |-- assets/

|   |   |-- data/

|   |   |-- models/

|   |-- lib/

|   |-- pubspec.yaml

|

|-- dataset/

|-- data/

|   |-- train/

|   |-- validation/

|   |-- test/

|

|-- models/

|-- mobile\_export/

|

|-- train\_model.py

|-- split\_dataset.py

|-- evaluate\_model.py

|-- evaluate\_float16.py

|-- evaluate\_severity.py

|-- export\_model.py

|-- quantize\_model.py

|-- predict\_image.py

|-- app.py

|-- requirements.txt

|-- README.md

```



## Run the Android Application



### Requirements



\- Flutter SDK

\- Android Studio or Android SDK

\- Android device or emulator



### Setup



Clone the repository:



```bash

git clone https://github.com/gizzbot/PlantCare-AI.git

cd PlantCare-AI/plant\_disease\_app

```



Install dependencies:



```bash

flutter pub get

```



Run the application:



```bash

flutter run

```



The model and recommendation files are included in the Flutter application's assets.



## Run the Python Experiments



### Requirements



\- Python 3.11

\- pip



Create and activate a virtual environment:



```bash

python -m venv .venv

```



Windows:



```bash

.venv\\Scripts\\activate

```



Install dependencies:



```bash

python -m pip install --upgrade pip

pip install -r requirements.txt

```



### Dataset Preparation



The project expects the selected PlantVillage images in the `dataset/` directory. The `split\_dataset.py` script creates the training, validation and test directories under `data/`.



The `download\_dataset.py` script uses a local TensorFlow Datasets extraction path. This path may need to be modified for another computer.



### Training and Evaluation



The repository includes scripts for:



\- Dataset checking and splitting

\- Model training

\- Image prediction

\- Model evaluation

\- TensorFlow Lite export

\- Float16 quantization and evaluation

\- Experimental discoloration analysis



To launch the optional Streamlit interface:



```bash

streamlit run app.py

```



## Limitations



\- The model was trained using a selected PlantVillage tomato dataset subset.

\- Separate real-world field evaluation has not been established.

\- Lighting, background, image quality and leaf orientation may affect predictions.

\- The discoloration estimator is experimental and is not a validated severity assessment system.

\- The application currently focuses on tomato leaves.



## Disclaimer



PlantCare AI is an academic project and experimental decision-support application. Its predictions and recommendations should not replace professional agricultural diagnosis or expert advice.



## Author



\*\*U Kowshick Bala\*\*



B.Tech - Computer Science and Engineering



Central University of Karnataka



## License



No license has been specified yet. Check the repository's licensing terms before reusing or redistributing its code, models or dataset.

