"""Risk Score calculation service — mirrors the Flutter RiskCalculator logic."""


SKIN_MULTIPLIERS = {
    "Sensitive": 1.25,
    "Dry": 1.15,
    "Oily": 1.05,
    "Combination": 1.0,
    "Normal": 0.95,
}

HIGH_RISK_DISEASES = {"melanoma", "psoriasis", "eczema"}


def calculate_risk_score(
    confidence: float,
    uv_index: float,
    aqi: int,
    humidity: float,
    temperature: float,
    skin_type: str = "Normal",
    disease_key: str = "healthy",
    outdoor_hours: float = 2.0,
    has_existing_condition: bool = False,
) -> float:
    """
    Weighted Skin Risk Score (0–100).

    Weights:
      UV Index      → 25 pts
      AQI           → 20 pts
      Outdoor hours → 15 pts
      Disease conf  → 12 pts
      Temperature   → 10 pts
      Humidity      →  8 pts
      History       → 10 pts
    Total base = 100 pts × skin_multiplier
    """

    def norm(v, lo, hi):
        return max(0.0, min(1.0, (v - lo) / (hi - lo)))

    uv_score        = norm(uv_index, 0, 11) * 25
    aqi_score       = norm(aqi, 0, 300) * 20
    outdoor_score   = norm(outdoor_hours, 0, 12) * 15
    disease_score   = norm(confidence, 0, 1) * 12
    temp_score      = norm(max(0, temperature - 15), 0, 25) * 10
    humidity_score  = norm(abs(humidity - 50), 0, 50) * 8
    history_score   = 10.0 if has_existing_condition else 0.0

    # Melanoma gets max disease score
    if disease_key == "melanoma":
        disease_score = 12.0

    raw = (
        uv_score + aqi_score + outdoor_score + disease_score
        + temp_score + humidity_score + history_score
    )

    multiplier = SKIN_MULTIPLIERS.get(skin_type, 1.0)
    return round(min(100.0, raw * multiplier), 1)
