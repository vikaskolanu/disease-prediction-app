# Disease Prediction System (Full-Stack) ⚕️

A modern, full-stack application that leverages Deep Learning to predict potential diseases based on a patient's symptoms. This project features a robust Keras neural network, a blazing-fast FastAPI backend, and a premium, responsive Flutter frontend.

## 🚀 Key Features

* **Advanced Machine Learning:** Uses a deep neural network trained on 131 unique symptoms mapped to 41 diseases with a perfect 100% test accuracy.
* **Smart "Bag of Symptoms" Architecture:** Unlike traditional models, this architecture uses Multi-Hot Encoding, making it completely invariant to the order in which a user selects symptoms.
* **FastAPI Backend:** A lightweight, high-performance API that handles data preprocessing, model inference, and cross-origin (CORS) requests.
* **Premium Flutter UI:** A beautifully designed, dark-mode frontend featuring smooth animations, an intuitive symptom selection interface, and dynamic result rendering.

## 🧠 Machine Learning Architecture

The underlying model is a Deep Neural Network built with TensorFlow/Keras. 
* **Input Layer:** 131 neurons (Multi-Hot Encoded bag of symptoms).
* **Hidden Layers:** Dense layers with Batch Normalization and L2 Regularization to prevent overfitting.
* **Output Layer:** 41 neurons (Softmax) representing the probability distribution across all possible diseases.
* **Performance:** Reaches 100% precision, recall, and F1-score on the evaluation test set.

## 🛠️ Tech Stack

* **Frontend:** Flutter, Dart
* **Backend:** Python, FastAPI, Uvicorn
* **Machine Learning:** TensorFlow, Keras, Scikit-Learn, Pandas, NumPy

## Demo
<img width="2936" height="1546" alt="image" src="https://github.com/user-attachments/assets/8697f2ae-efad-44b4-bd0a-9307984eea25" />


## 💻 Running Locally

### 1. Start the FastAPI Backend
Ensure you have Python installed, then set up the environment and run the server:
```bash
cd backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
cd api
uvicorn app:app --host 0.0.0.0 --port 8001
```

### 2. Start the Flutter Frontend
Ensure you have the Flutter SDK installed, then run the web server:
```bash
cd frontend
flutter pub get
flutter run -d web-server --web-port 3000
```
Open your browser and navigate to `http://localhost:3000`.

## 📜 License
This project is open-source and available under the MIT License.
