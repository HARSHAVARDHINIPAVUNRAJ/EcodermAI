"""
Skin Disease Prediction endpoint
Uses EfficientNetB3 TensorFlow model with Grad-CAM heatmap generation
"""

import io
import uuid
import numpy as np
from datetime import datetime
from typing import Optional

from fastapi import APIRouter, File, UploadFile, HTTPException, Depends, Form
from fastapi.responses import JSONResponse
from PIL import Image

from app.core.security import get_current_user
from app.core.database import get_db, get_bucket
from app.services.ml_service import MLService
from app.models.prediction import PredictionResponse, DiseaseInfo

router = APIRouter()
_ml_service: Optional[MLService] = None


def get_ml_service() -> MLService:
    global _ml_service
    if _ml_service is None:
        _ml_service = MLService()
    return _ml_service


@router.post("/predict", response_model=PredictionResponse)
async def predict_skin_disease(
    image: UploadFile = File(..., description="Skin image (JPG/PNG, max 10MB)"),
    uv_index: float = Form(0.0),
    aqi: int = Form(0),
    humidity: float = Form(50.0),
    temperature: float = Form(25.0),
    skin_type: str = Form("Normal"),
    current_user: dict = Depends(get_current_user),
    ml: MLService = Depends(get_ml_service),
):
    """
    Predict skin disease from uploaded image using EfficientNetB3.
    Returns prediction with confidence, Grad-CAM heatmap URL, and recommendations.
    """
    # ── Validation ────────────────────────────────────────────────────────────
    if image.content_type not in ("image/jpeg", "image/png", "image/webp"):
        raise HTTPException(status_code=400, detail="Only JPG, PNG, WEBP images allowed")

    contents = await image.read()
    if len(contents) > 10 * 1024 * 1024:  # 10MB
        raise HTTPException(status_code=400, detail="Image too large. Max 10MB")

    # ── Preprocess ────────────────────────────────────────────────────────────
    try:
        pil_image = Image.open(io.BytesIO(contents)).convert("RGB")
        pil_image = pil_image.resize((224, 224))
    except Exception:
        raise HTTPException(status_code=400, detail="Invalid image file")

    # ── ML Inference ──────────────────────────────────────────────────────────
    result = await ml.predict(pil_image)

    # ── Upload original image to Firebase Storage ─────────────────────────────
    image_id = str(uuid.uuid4())
    original_url = await _upload_image(
        contents, f"skin_images/{current_user['uid']}/{image_id}_original.jpg"
    )

    # ── Generate Grad-CAM heatmap ─────────────────────────────────────────────
    heatmap_bytes = await ml.generate_gradcam(pil_image, result["class_index"])
    heatmap_url = await _upload_image(
        heatmap_bytes, f"skin_images/{current_user['uid']}/{image_id}_heatmap.jpg"
    )

    # ── Calculate risk score ──────────────────────────────────────────────────
    from app.services.risk_service import calculate_risk_score
    risk_score = calculate_risk_score(
        confidence=result["confidence"],
        uv_index=uv_index,
        aqi=aqi,
        humidity=humidity,
        temperature=temperature,
        skin_type=skin_type,
        disease_key=result["disease_key"],
    )

    # ── Build response ────────────────────────────────────────────────────────
    response = PredictionResponse(
        prediction_id=image_id,
        disease_name=result["disease_name"],
        disease_key=result["disease_key"],
        confidence=round(result["confidence"] * 100, 2),
        severity=_get_severity(result["confidence"], result["disease_key"]),
        affected_area="Detected Region",
        description=DiseaseInfo.get_description(result["disease_key"]),
        possible_causes=DiseaseInfo.get_causes(result["disease_key"]),
        environmental_triggers=DiseaseInfo.get_triggers(result["disease_key"]),
        recommended_actions=DiseaseInfo.get_actions(result["disease_key"]),
        medications=DiseaseInfo.get_medications(result["disease_key"]),
        heatmap_url=heatmap_url,
        original_image_url=original_url,
        analyzed_at=datetime.utcnow(),
        requires_dermatologist=risk_score > 70 or result["disease_key"] == "melanoma",
        risk_score=round(risk_score, 1),
        all_probabilities={
            k: round(v * 100, 2) for k, v in result["all_probabilities"].items()
        },
    )

    # ── Save to Firestore ──────────────────────────────────────────────────────
    await _save_prediction(current_user["uid"], response)

    return response


async def _upload_image(data: bytes, path: str) -> str:
    try:
        bucket = get_bucket()
        blob = bucket.blob(path)
        blob.upload_from_string(data, content_type="image/jpeg")
        blob.make_public()
        return blob.public_url
    except Exception:
        return ""  # Return empty string if upload fails; non-critical


async def _save_prediction(uid: str, prediction: PredictionResponse):
    try:
        db = get_db()
        db.collection("predictions").document(prediction.prediction_id).set(
            prediction.dict()
        )
        # Also add to user's prediction history
        db.collection("users").document(uid).collection("predictions").document(
            prediction.prediction_id
        ).set({"prediction_id": prediction.prediction_id, "created_at": datetime.utcnow()})
    except Exception as e:
        print(f"Warning: Could not save prediction to Firestore: {e}")


def _get_severity(confidence: float, disease_key: str) -> str:
    if disease_key == "healthy":
        return "None"
    if disease_key == "melanoma":
        return "Critical"
    if confidence > 0.85:
        return "Severe"
    if confidence > 0.65:
        return "Moderate"
    return "Mild"
