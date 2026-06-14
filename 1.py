
# Import libraries
import pandas as pd
import numpy as np
import lightgbm as lgb
from sklearn.model_selection import train_test_split
from sklearn.metrics import (
    mean_absolute_error, mean_squared_error, r2_score, # Regression metrics
    accuracy_score, classification_report, confusion_matrix # Classification metrics
)
from sklearn.preprocessing import LabelEncoder # For encoding target variable
from IPython.display import FileLink, display, HTML
import ipywidgets as widgets
import matplotlib.pyplot as plt
import seaborn as sns # For confusion matrix heatmap


# Set random seed for reproducibility
np.random.seed(42)

# ======================
# 1. Generate Synthetic Dataset
# ======================
print("1. Generating Synthetic Dataset...")
n_samples = 1000
data = pd.DataFrame({
    # Soil properties
    "soil_moisture": np.random.uniform(20, 80, n_samples),
    "soil_ph": np.random.uniform(5.0, 8.0, n_samples),
    "soil_nitrogen": np.random.uniform(10, 100, n_samples),
    "soil_type": np.random.choice(["clay", "loam", "sandy"], n_samples),

    # Weather
    "temperature": np.random.uniform(10, 35, n_samples),
    "rainfall": np.random.uniform(0, 50, n_samples),
    "humidity": np.random.uniform(40, 90, n_samples),

    # Pesticide/fertilizer
    "pesticide_type": np.random.choice(["organic", "chemical", "none"], n_samples),
    "pesticide_amount": np.random.exponential(5, n_samples).round(1),
    "fertilizer_amount": np.random.uniform(0, 20, n_samples),

    # Crop
    "crop_type": np.random.choice(["wheat", "corn", "soybean"], n_samples),
    "growth_days": np.random.randint(30, 120, n_samples),
})

# --- Simulate crop yield (target 1) ---
# (Yield simulation remains the same)
data["crop_yield"] = (
    1000 + 10 * data["soil_moisture"] - 5 * (data["soil_ph"] - 6.5)**2
    + 0.5 * data["soil_nitrogen"] - 2 * data["pesticide_amount"]
    + 3 * data["fertilizer_amount"] + 15 * (data['soil_type'] == 'loam')
    - 10 * (data['soil_type'] == 'sandy') + 5 * (data['temperature'] - 20)
    - 3 * (data['temperature'] - 25)**2 + 0.5 * data['rainfall']
    + np.random.normal(0, 50, n_samples)
).astype(int)
data['crop_yield'] = data['crop_yield'].clip(lower=500)
# Interactions
data.loc[(data['crop_type'] == 'corn') & (data['pesticide_type'] == 'chemical'), 'crop_yield'] *= 1.05
data.loc[(data['crop_type'] == 'wheat') & (data['pesticide_type'] == 'organic'), 'crop_yield'] *= 1.03
data.loc[(data['crop_type'] == 'soybean') & (data['temperature'] > 28), 'crop_yield'] *= 0.95

# --- Simulate Mutation Risk (target 2) ---
# (Mutation risk simulation remains the same)
base_risk = np.zeros(n_samples)
base_risk[data['pesticide_type'] == 'chemical'] = 0.4
base_risk[data['pesticide_type'] == 'organic'] = 0.1
temp_factor = ((data['temperature'] - 15) / 20).clip(0, 1)
risk_increase_from_temp = temp_factor * 0.2
amount_factor = np.log1p(data['pesticide_amount']) / np.log1p(data['pesticide_amount'].max())
risk_increase_from_amount = amount_factor * 0.15
pesticide_used = data['pesticide_type'] != 'none'
data['mutation_risk'] = base_risk + (risk_increase_from_temp + risk_increase_from_amount) * pesticide_used
data['mutation_risk'] += np.random.normal(0, 0.05, n_samples)
data['mutation_risk'] = data['mutation_risk'].clip(0, 0.9)

# --- Define an "Optimal" Crop (target 3) - simplified for demonstration ---
# Let's create a rule based on which crop *might* be better suited,
# This is what the crop selection model will try to learn.
# Example rules (can be more complex in reality):
# - Corn likes warmer temps and loam soil.
# - Wheat prefers moderate temps and less sensitive to soil.
# - Soybean prefers moderate temps, sensitive to high heat, okay with various soils.
conditions = [
    (data['temperature'] > 22) & (data['soil_type'] == 'loam'),                  # Good for Corn
    (data['temperature'] < 18),                                                 # Good for Wheat
    (data['temperature'] >= 18) & (data['temperature'] <= 28) & (data['soil_ph'] < 7.0) # Good for Soybean
]
choices = ['corn', 'wheat', 'soybean']
# Assign based on rules, with a default (e.g., wheat if no specific condition met)
data['optimal_crop_target'] = np.select(conditions, choices, default='wheat')
# Add some noise/randomness so it's not perfectly deterministic
random_choice_mask = np.random.rand(n_samples) < 0.15 # 15% chance to pick randomly
data.loc[random_choice_mask, 'optimal_crop_target'] = np.random.choice(choices, size=random_choice_mask.sum())
print(f"   Simulated 'optimal_crop_target' column added.")


# Save to CSV
csv_filename = "farm_data_with_3_targets.csv"
data.to_csv(csv_filename, index=False)
print(f"   Dataset saved to {csv_filename}")

# Label Encode the target crop type for classification models
label_encoder_crop = LabelEncoder()
data['optimal_crop_target_encoded'] = label_encoder_crop.fit_transform(data['optimal_crop_target'])
crop_classes = label_encoder_crop.classes_
print(f"   Crop types encoded: {dict(zip(crop_classes, label_encoder_crop.transform(crop_classes)))}")

