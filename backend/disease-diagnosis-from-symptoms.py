#!/usr/bin/env python
# coding: utf-8

# 
# # Disease Diagnosis with Neural Networks
# 
# This notebook demonstrates the development of a neural network model to diagnose diseases based on symptoms.
# 
# ## Sections:
# 1. **Imports and Dependencies**: Load required libraries.
# 2. **Data Preprocessing**: Prepare the dataset for training and testing.
# 3. **Model Building**: Define and train the neural network.
# 4. **Evaluation**: Assess the model's performance.

# In[1]:


from sklearn.preprocessing import LabelEncoder
from sklearn.model_selection import train_test_split
from tensorflow.keras.utils import to_categorical
from keras.callbacks import EarlyStopping
from keras.models import Sequential
from keras.layers import Dense, BatchNormalization, Input
from sklearn.metrics import classification_report, confusion_matrix
from keras.layers import BatchNormalization
from keras.regularizers import l2
import seaborn as sns
import numpy as np
import joblib
import matplotlib.pyplot as plt
import pandas as pd
from tensorflow.keras.optimizers import Adam


# In[2]:


path = 'dataset.csv'

df = pd.read_csv(path)


# In[3]:


df


# In[4]:


df.shape


# In[5]:


df.isna().sum()


# In[6]:


col_drop = ['Symptom_12', 'Symptom_13','Symptom_14','Symptom_15','Symptom_16','Symptom_17']
df = df.drop(columns=col_drop)


# In[7]:


df


# In[8]:


Disease = df['Disease'].unique()
Disease


# In[9]:


len(Disease)


# In[10]:


columns = df.columns[1:]
columns


# In[11]:


symptoms = pd.unique(df[columns].values.ravel())
symptoms


# In[12]:


len(symptoms)-1


# In[13]:


label_encoder = LabelEncoder()
symp = label_encoder.fit_transform(symptoms)
symp


# In[38]:


encodedSymp = dict(zip(symptoms, symp))
joblib.dump({'encoder': label_encoder, 'encoded_symptoms': encodedSymp}, './api/encoded.joblib')
encodedSymp


# In[15]:


for col in columns:
    df[col] = df[col].map(encodedSymp)


# In[16]:


df


# In[17]:


df['Disease'] = label_encoder.fit_transform(df['Disease'])


# In[18]:


df


# In[19]:


X = df.drop('Disease', axis=1)
y = df['Disease']
y


# In[20]:


class_counts = y.value_counts()
class_counts


# In[21]:


y = to_categorical(y, num_classes=len(df['Disease'].unique()))
y.shape


# In[22]:


X_train, X_temp, y_train, y_temp = train_test_split(X, y, test_size=0.3, random_state=42)

X_val, X_test, y_val, y_test = train_test_split(X_temp, y_temp, test_size=0.5, random_state=42)

print(f"Train set shape: {X_train.shape}")
print(f"Test set shape: {X_test.shape}")
print(f"Features in each sample: {X_train.shape[1]}")


# In[23]:


model = Sequential()

model.add(Input(shape=(X_train.shape[1],)))

model.add(Dense(64, activation='relu', kernel_regularizer=l2(0.02)))
model.add(BatchNormalization())

model.add(Dense(32, activation='relu', kernel_regularizer=l2(0.02)))
model.add(BatchNormalization())

model.add(Dense(y_train.shape[1], activation='softmax'))

optimizer = Adam(learning_rate=0.0005)
model.compile(optimizer=optimizer, loss='categorical_crossentropy', metrics=['accuracy'])


# In[24]:


early_stopping = EarlyStopping(monitor='val_loss', patience=3, restore_best_weights=True)


# In[25]:


model.summary()


# In[26]:


history = model.fit(X_train, y_train, epochs=50, batch_size=64, validation_data=(X_val, y_val), callbacks=[early_stopping])


# In[27]:


test_loss, test_accuracy = model.evaluate(X_test, y_test)
print("Test loss:", test_loss)
print("Test accuracy:", test_accuracy)


# In[28]:


y_pred = model.predict(X_test)
y_pred_classes = np.argmax(y_pred, axis=1)

y_true = np.argmax(y_test, axis=1)

print(classification_report(y_true, y_pred_classes))


# In[29]:


conf_matrix = confusion_matrix(y_true, y_pred_classes)
plt.figure(figsize=(10, 7))
sns.heatmap(conf_matrix, annot=True, fmt="d", cmap="Blues", xticklabels=df['Disease'].unique(), yticklabels=df['Disease'].unique())
plt.xlabel('Predicted')
plt.ylabel('True')
plt.title('Confusion Matrix')
# plt.show()


# In[30]:


plt.subplot(1, 2, 1)
plt.plot(history.history['accuracy'], label='Training Accuracy')
plt.plot(history.history['val_accuracy'], label='Validation Accuracy')
plt.title('Accuracy')
plt.xlabel('Epochs')
plt.ylabel('Accuracy')
plt.legend()

plt.subplot(1, 2, 2)
plt.plot(history.history['loss'], label='Training Loss')
plt.plot(history.history['val_loss'], label='Validation Loss')
plt.title('Loss')
plt.xlabel('Epochs')
plt.ylabel('Loss')
plt.legend()

plt.tight_layout()
# plt.show()


# ## Save model to next uses

# In[31]:


model.save('./api/disease_model.keras')


# ## Testing the model giving it a random of symptoms to predict

# In[39]:


import random

random_symptoms = random.sample(list(symptoms), len(columns))

dict_symp = {}
i = 0
for col in columns:
    dict_symp[col] = encodedSymp.get(random_symptoms[i])
    i = i + 1

dataset_symp = pd.DataFrame(dict_symp, index=[0])

y_pred_symp = model.predict(dataset_symp)
y_pred_symp_classes = np.argmax(y_pred_symp, axis=1)
result = label_encoder.inverse_transform(y_pred_symp_classes)
result

