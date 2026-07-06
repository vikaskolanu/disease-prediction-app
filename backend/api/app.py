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
app = FastAPI()


@app.post("/diagnose")
def check_diagnosis(
    data: Symptoms
):
    columns = ['Symptom_1', 'Symptom_2', 'Symptom_3', 'Symptom_4', 'Symptom_5',
       'Symptom_6', 'Symptom_7', 'Symptom_8', 'Symptom_9', 'Symptom_10',
       'Symptom_11']

    symptoms = data.symptoms
    label_encoder = data_encoded['encoder']
    encoded_symptoms = data_encoded['encoded_symptoms']
    dict_symp = {}
    i = 0
    for col in columns:
        if i < len(symptoms):
            dict_symp[col] = encoded_symptoms.get(symptoms[i], np.nan)
        else:
            dict_symp[col] = np.nan
        i += 1

    dataset_symp = pd.DataFrame(dict_symp, index=[0])
    y_pred_symp = model.predict(dataset_symp)
    y_pred_symp_classes = np.argmax(y_pred_symp, axis=1)
    result = label_encoder.inverse_transform(y_pred_symp_classes)

    return {
        "disease": result[0],
    }
