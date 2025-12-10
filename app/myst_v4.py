# This file must be run in the command line with: streamlit run myst_v4.py
# Previously, Streamlit has to be installed with pip install streamlit

import streamlit as st
from joblib import load
import numpy as np
import pandas as pd

st.set_page_config(page_title="Iris dataset", page_icon="🧮", layout="centered")
st.title("MLFBDM 25-26 - UC3M")
st.caption("Making Predictions on New Data by the Deployed Model on the Iris Dataset")

@st.cache_resource
def load_pack():
    return load("/app/pack_for_streamlit.joblib")

pack = load_pack()
model = pack["model"]
num_cols = pack["num_cols"]
cat_cols = pack["cat_cols"]
num_summary = pack["num_summary"]
cat_options = pack["cat_options"]
classes_ = pack["classes_"]
acc = pack.get("accuracy", None)

if acc is not None:
    st.caption(f"Accuracy en test (entrenado): **{acc:.3f}**")

st.markdown("Input values for the features and press **Predict**:")

with st.form("form"):
    st.subheader("Numerical features")

    num_inputs = {}
    for c in num_cols:
        p1 = num_summary[c]["p1"]
        p99 = num_summary[c]["p99"]
        med = num_summary[c]["median"]

        # If empty in numerical features, it is considered a missing value
        raw = st.text_input(
            c,
            value=str(med),
            placeholder="(leave empty for missing value)"
        )

        # Convert empty to missing (np.nan)
        if raw.strip() == "":
            num_inputs[c] = np.nan
        else:
            try:
                num_inputs[c] = float(raw)
            except:
                num_inputs[c] = np.nan  # in case the value is non-numerical

    st.subheader("Categorical features")

    cat_inputs = {}
    for c in cat_cols:
        opts = cat_options[c]
        default = opts[0] if opts else ""
        cat_inputs[c] = st.selectbox(c, opts, index=0)

    submitted = st.form_submit_button("Predict")

if submitted:
    # Construct the data point with values given for each feature
    data = {**num_inputs, **cat_inputs}
    X_one = pd.DataFrame([data], columns=num_cols + cat_cols)

    try:
        proba = model.predict_proba(X_one)[0]
        y_pred = classes_[int(np.argmax(proba))]
    except Exception as e:
        st.error(f"Error the prediction: {e}")
        st.stop()

    st.success(f"Prediction: **{y_pred}**")

    st.write("Probabilities per class:")
    st.write({str(cls): f"{100*p:.1f}%" for cls, p in zip(classes_, proba)})
