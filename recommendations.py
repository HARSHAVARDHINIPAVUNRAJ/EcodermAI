from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field
from typing import List
from app.core.security import get_current_user
from app.services.risk_service import calculate_risk_score

router = APIRouter()


class RecommendationRequest(BaseModel):
    disease_key: str = "healthy"
    confidence: float = Field(0.0, ge=0, le=1)
    uv_index: float = Field(0.0, ge=0)
    aqi: int = Field(0, ge=0)
    humidity: float = Field(50.0)
    temperature: float = Field(25.0)
    skin_type: str = "Normal"
    outdoor_hours: float = Field(2.0, ge=0)


class RecommendationItem(BaseModel):
    title: str
    description: str
    category: str
    priority: str
    icon: str


class RecommendationsResponse(BaseModel):
    risk_score: float
    recommendations: List[RecommendationItem]


@router.post("/recommendations", response_model=RecommendationsResponse)
async def get_recommendations(
    request: RecommendationRequest,
    current_user: dict = Depends(get_current_user),
):
    risk_score = calculate_risk_score(
        confidence=request.confidence,
        uv_index=request.uv_index,
        aqi=request.aqi,
        humidity=request.humidity,
        temperature=request.temperature,
        skin_type=request.skin_type,
        disease_key=request.disease_key,
        outdoor_hours=request.outdoor_hours,
    )

    recs: List[RecommendationItem] = []

    # Sunscreen
    if request.uv_index > 3:
        spf = "70+" if request.uv_index > 8 else "50+" if request.uv_index > 6 else "30+"
        recs.append(RecommendationItem(
            title=f"Apply SPF {spf} Sunscreen",
            description=f"UV index {request.uv_index:.1f} detected. Apply broad-spectrum SPF {spf} every 2 hours outdoors.",
            category="sunscreen",
            priority="urgent" if request.uv_index > 7 else "high",
            icon="wb_sunny",
        ))

    # Hydration
    water = "3.5L" if request.temperature > 30 else "2.5L"
    recs.append(RecommendationItem(
        title=f"Stay Hydrated ({water}/day)",
        description=f"Temperature {request.temperature:.1f}°C requires increased water intake for optimal skin health.",
        category="hydration",
        priority="high",
        icon="water_drop",
    ))

    # Pollution mask
    if request.aqi > 100:
        recs.append(RecommendationItem(
            title="Wear N95 Mask Outdoors",
            description=f"AQI {request.aqi} exceeds healthy limits. Protect skin and lungs from fine particulate matter.",
            category="pollution",
            priority="urgent" if request.aqi > 150 else "high",
            icon="masks",
        ))

    # Outdoor timing
    if request.uv_index > 6 and request.outdoor_hours > 2:
        recs.append(RecommendationItem(
            title="Avoid Outdoors 10AM–4PM",
            description="Peak UV hours detected. Schedule outdoor activities for early morning or evening.",
            category="avoidOutdoor",
            priority="high",
            icon="schedule",
        ))

    # Skincare
    moisturizer = {
        "Dry": "heavy ceramide-based cream",
        "Oily": "lightweight oil-free gel moisturizer",
        "Sensitive": "fragrance-free hypoallergenic lotion",
    }.get(request.skin_type, "hydrating lotion with hyaluronic acid")
    recs.append(RecommendationItem(
        title=f"Skincare for {request.skin_type} Skin",
        description=f"Use a {moisturizer} twice daily. Cleanse gently morning and night.",
        category="skincare",
        priority="medium",
        icon="face_retouching_natural",
    ))

    # Doctor
    if risk_score > 70:
        recs.append(RecommendationItem(
            title="Consult a Dermatologist",
            description=f"Your risk score ({risk_score:.0f}/100) is elevated. Professional evaluation recommended.",
            category="medical",
            priority="urgent",
            icon="local_hospital",
        ))

    # Diet
    recs.append(RecommendationItem(
        title="Antioxidant-Rich Diet",
        description="Eat foods rich in vitamins C & E, omega-3s, and zinc to protect skin from damage.",
        category="diet",
        priority="low",
        icon="restaurant",
    ))

    return RecommendationsResponse(risk_score=risk_score, recommendations=recs)
