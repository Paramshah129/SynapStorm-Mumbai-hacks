# api_server.py
import os
import uuid
import re
import asyncio

from fastapi import FastAPI, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from PyPDF2 import PdfReader
import pytesseract
import pdf2image
from PIL import Image
from langchain_groq import ChatGroq
import requests

# ------------------------------
# CONFIG: TESSERACT
# ------------------------------
pytesseract.pytesseract.tesseract_cmd = r"C:\Program Files\Tesseract-OCR\tesseract.exe"

# ------------------------------
# CONFIG: GROQ MODEL
# ------------------------------
llm = ChatGroq(
    api_key=os.getenv("GROQ_API_KEY"),
    model="llama-3.1-8b-instant",
    temperature=0.2,
)

app = FastAPI()

# Enable CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

UPLOAD_DIR = "uploads"
os.makedirs(UPLOAD_DIR, exist_ok=True)

N8N_WEBHOOK_URL = os.getenv(
    "N8N_WEBHOOK_URL",
    "https://synapstorm.app.n8n.cloud/webhook/post-ai-report",
)


# =====================================
# Extract Text
# =====================================
def extract_text_from_file(file_path: str) -> str:
    try:
        if file_path.endswith(".pdf"):
            text = ""
            reader = PdfReader(file_path)
            for page in reader.pages:
                text += page.extract_text() or ""

            if len(text.strip()) < 20:
                images = pdf2image.convert_from_path(file_path)
                for image in images:
                    text += pytesseract.image_to_string(image)

            return text

        image = Image.open(file_path)
        return pytesseract.image_to_string(image)

    except Exception as e:
        print("❗ OCR ERROR:", e)
        return ""


# =====================================
# Patient-Friendly Explanation
# =====================================
def explain_for_patient(text: str) -> str:
    prompt = f"""
Explain this medical report in simple language.
Avoid medical terminology.
Be short, clear, human, and supportive.

Report Text:
{text}
"""
    response = llm.invoke(prompt)
    msg = response.text.strip() if hasattr(response, "text") else str(response).strip()

    if len(msg) < 10:
        return "(Unable to generate patient-friendly explanation)"
    return msg


# =====================================
# Medical Explanation
# =====================================
def analyze_report_text(text: str) -> str:
    prompt = f"""
You are a medical AI analyzing a diagnostic report.

Extracted text:
{text}

You MUST return all 8 sections.
If the model cannot determine data, write "-".

FORMAT:

1. 🩺 Summary
2. 🔎 Key findings
3. ⚠ Potential risks
4. 🩻 Interpretation of abnormal values
5. 💊 Recommended next actions
6. 👨‍⚕ Follow-up medical advice
7. 🧠 Explainability Insights (XAI)
8. 🎯 Disease-Specific Risk Estimation
🫁 Lung Cancer Risk: NN% or "-"
🧠 Brain Cancer Risk: NN% or "-"
🩸 Anemia Risk: NN% or "-"
🧬 Colon Cancer Risk: NN% or "-"
🫀 Heart Disease Risk: NN% or "-"

RULES:
- NEVER return "0%"
- ALWAYS return all 5 risks
"""
    response = llm.invoke(prompt)
    msg = response.text.strip() if hasattr(response, "text") else str(response).strip()

    if "Explainability Insights" not in msg:
        msg += "\n\n7. 🧠 Explainability Insights (XAI)\n(XAI unavailable — model did not return explanation)\n"

    if "Disease-Specific Risk Estimation" not in msg:
        msg += """
8. 🎯 Disease-Specific Risk Estimation
🫁 Lung Cancer Risk: -
🧠 Brain Cancer Risk: -
🩸 Anemia Risk: -
🧬 Colon Cancer Risk: -
🫀 Heart Disease Risk: -
"""
    return msg


# =====================================
# Extract Risk
# =====================================
def extract_disease_risk(ai_text: str, disease_name: str):
    pattern = rf"{disease_name} Risk[: ]+(\d+)%"
    match = re.search(pattern, ai_text)
    if match:
        val = int(match.group(1))
        return val if val > 0 else None
    return None


# =====================================
# API Endpoint
# =====================================
@app.post("/analyze")
async def analyze_endpoint(file: UploadFile = File(...)):
    filename = None
    try:
        file_ext = file.filename.split(".")[-1]
        filename = f"{UPLOAD_DIR}/{uuid.uuid4()}.{file_ext}"

        with open(filename, "wb") as f:
            f.write(await file.read())

        extracted_text = extract_text_from_file(filename)

        patient_explain = await asyncio.to_thread(explain_for_patient, extracted_text)
        medical_result = await asyncio.to_thread(analyze_report_text, extracted_text)

        ai_result = f"🧍 Patient-Friendly Explanation:\n{patient_explain}\n\n{medical_result}"
        formatted_output = ai_result.replace("\\n", "\n")

        disease_risk = {
            "lung_cancer": extract_disease_risk(formatted_output, "Lung Cancer"),
            "brain_cancer": extract_disease_risk(formatted_output, "Brain Cancer"),
            "anemia": extract_disease_risk(formatted_output, "Anemia"),
            "colon_cancer": extract_disease_risk(formatted_output, "Colon Cancer"),
            "heart_disease": extract_disease_risk(formatted_output, "Heart Disease"),
        }

        return JSONResponse({
            "success": True,
            "analysis": formatted_output,
            "urgency": "LOW",
            "disease_risk": disease_risk
        })

    except Exception as e:
        print("❗ SERVER ERROR:", e)
        return {
            "success": False,
            "analysis": "⚠ The AI system is temporarily unavailable.\nPlease try again later.",
            "urgency": "LOW",
            "disease_risk": {}
        }

    finally:
        if filename and os.path.exists(filename):
            os.remove(filename)
