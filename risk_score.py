from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
from app.core.security import get_current_user
from app.services.risk_service import calculate_risk_score

router = APIRouter()


class RiskScoreRequest(BaseModel):
    confidence: float = Field(0.0, ge=0, le=1)
    uv_index: float = Field(0.0, ge=0, le=20)
    aqi: int = Field(0, ge=0, le=500)
    humidity: float = Field(50.0, ge=0, le=100)
    temperature: float = Field(25.0)
    skin_type: str = "Normal"
    disease_key: str = "healthy"
    outdoor_hours: float = Field(2.0, ge=0, le=24)
    has_existing_condition: bool = False


class RiskScoreResponse(BaseModel):
    score: float
    level: str
    color: str
    summary: str
    auto_find_doctor: bool


@router.post("/risk-score", response_model=RiskScoreResponse)
async def get_risk_score(
    request: RiskScoreRequest,
    current_user: dict = Depends(get_current_user),
):
    score = calculate_risk_score(
        confidence=request.confidence,
        uv_index=request.uv_index,
        aqi=request.aqi,
        humidity=request.humidity,
        temperature=request.temperature,
        skin_type=request.skin_type,
        disease_key=request.disease_key,
        outdoor_hours=request.outdoor_hours,
        has_existing_condition=request.has_existing_condition,
    )

    if score <= 25:
        level, color = "Low", "#2ECC8A"
        summary = "Your skin is in great condition. Maintain current routine."
    elif score <= 50:
        level, color = "Moderate", "#F7B731"
        summary = "Moderate risk. Apply sunscreen and stay hydrated."
    elif score <= 75:
        level, color = "High", "#FF8C42"
        summary = "High risk. Take protective measures and monitor symptoms."
    else:
        level, color = "Very High", "#E74C3C"
        summary = "Critical risk! Consult a dermatologist immediately."

    return RiskScoreResponse(
        score=score,
        level=level,
        color=color,
        summary=summary,
        auto_find_doctor=score > 70,
    )
