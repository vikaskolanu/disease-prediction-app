# Disease Diagnosis from Symptoms

A neural network-based system for diagnosing diseases based on patient symptoms using deep learning.

## Overview

This project implements a multi-class classification model using TensorFlow/Keras to predict diseases from symptom data. The model processes a dataset of symptoms and their corresponding diseases, then uses a deep neural network to learn patterns and make predictions.

## Features

- Multi-class disease classification from symptom data
- Deep neural network with batch normalization and regularization
- Comprehensive data preprocessing and encoding
- Model evaluation with confusion matrix and classification reports
- Visual analysis of model performance
- Trained model persistence for future use
- Random symptom testing capability
- **REST API with FastAPI** for easy integration and deployment
- GPU support for faster inference

## Requirements

```
tensorflow
keras
scikit-learn
pandas
numpy
matplotlib
seaborn
fastapi
uvicorn
joblib
```

Install dependencies:
```bash
pip install tensorflow keras scikit-learn pandas numpy matplotlib seaborn fastapi uvicorn joblib
```

## Dataset

The project expects a CSV file named `dataset.csv` containing:
- Multiple symptom columns
- A disease/prognosis column

Symptoms are encoded numerically for neural network processing.

## Model Architecture

The neural network consists of:
- Input layer matching the number of symptom features
- Multiple dense hidden layers with batch normalization
- L2 regularization to prevent overfitting
- Output layer with softmax activation for multi-class classification
- Adam optimizer
- Early stopping callback to prevent overfitting

## Usage

### Training the Model

1. Place your `dataset.csv` file in the project directory
2. Run the Jupyter notebook `disease-diagnosis-from-symptoms.ipynb`
3. The notebook will:
   - Load and preprocess the data
   - Encode symptoms and diseases
   - Split data into training and testing sets
   - Train the neural network
   - Evaluate model performance
   - Save the trained model as `disease_model.keras`
   - Save encoded data as `encoded.joblib`

### Running the REST API

Start the FastAPI server:

```
uvicorn app:app --reload
```

The API will be available at `http://localhost:8000`

#### API Endpoints

**POST /diagnose**

Diagnose a disease based on provided symptoms.

Request body:
```json
{
  "symptoms": [
    "itching",
    "skin_rash",
    "nodal_skin_eruptions",
    "continuous_sneezing"
  ]
}
```

Response:
```json
{
  "disease": "Fungal infection"
}
```
#### Starting up locally
After the training and saving model (keras and joblib files) you can use the docker environment to start the API
```
docker compose up
```
#### Example using curl:

```
curl -X POST "http://localhost:8000/diagnose" \
  -H "Content-Type: application/json" \
  -d '{
    "symptoms": ["itching", "skin_rash", "nodal_skin_eruptions"]
  }'
```

#### Example using Python:

```python
import requests

response = requests.post(
    "http://localhost:8000/diagnose",
    json={"symptoms": ["itching", "skin_rash", "nodal_skin_eruptions"]}
)
print(response.json())
```

#### Interactive API Documentation

Once the server is running, visit:
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

### Making Predictions

The notebook includes functionality to test the model with random symptoms:

```python
# Random symptom prediction example included in the notebook
random_symptoms = random.sample(list(symptoms), len(columns))
# Model predicts the most likely disease
```

## Model Evaluation

The project provides several evaluation metrics:
- **Confusion Matrix**: Visual representation of prediction accuracy across all disease classes
- **Classification Report**: Precision, recall, and F1-score for each disease
- **Training History**: Loss and accuracy plots over epochs

## File Structure

```
.
├── disease-diagnosis-from-symptoms.ipynb  # Main notebook
├── dataset.csv                            # Training data (not included)
├── api                                    # FastAPI REST API
│   └── app.py
│   └── disease_model.keras                # Saved trained model
│   └── encoded.joblib                     # Encoded symptoms and label encoder
│   └── app.py
│   └── models/
│       └── symptom.py                     # Pydantic model for symptoms
└── README.md                              # This file
```

## Results

The model's performance can be evaluated through:
- Test set accuracy metrics
- Confusion matrix visualization
- Per-class precision and recall scores

## Notes

- This is an educational/research project and should not be used for actual medical diagnosis
- Always consult healthcare professionals for medical concerns
- The model's accuracy depends on the quality and quantity of training data
