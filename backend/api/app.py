import pandas as pd
import numpy as np
import joblib
import tensorflow as tf
from tensorflow import keras
from fastapi import FastAPI
from models.symptom import Symptoms

# Configure GPU
gpus = tf.config.list_physical_devices('GPU')
if gpus:
    try:
        for gpu in gpus:
            tf.config.experimental.set_memory_growth(gpu, True)
        print(f"✓ Using GPU: {gpus[0].name}")
    except RuntimeError as e:
        print(f"⚠ GPU config warning: {e}")
else:
    print("ℹ Using CPU")


# Load Keras model
print("Loading model...")
model = keras.models.load_model('disease_model.keras')
data_encoded = joblib.load('encoded.joblib')
from fastapi.middleware.cors import CORSMiddleware
app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.post("/diagnose")
def check_diagnosis(
    data: Symptoms
):
    symptoms = data.symptoms
    label_encoder = data_encoded['encoder']
    symptoms_list = data_encoded['symptoms']
    
    symp_to_idx = {s: i for i, s in enumerate(symptoms_list)}
    X_array = np.zeros((1, len(symptoms_list)))
    
    for symp in symptoms:
        if symp in symp_to_idx:
            X_array[0, symp_to_idx[symp]] = 1

    dataset_symp = pd.DataFrame(X_array, columns=symptoms_list)
    y_pred_symp = model.predict(dataset_symp)
    y_pred_symp_classes = np.argmax(y_pred_symp, axis=1)
    result = label_encoder.inverse_transform(y_pred_symp_classes)

    return {
        "disease": result[0],
    }
