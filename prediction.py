from pydantic import BaseModel, Field
from typing import Dict, List, Optional
from datetime import datetime


class PredictionResponse(BaseModel):
    prediction_id: str
    disease_name: str
    disease_key: str
    confidence: float = Field(..., ge=0, le=100, description="Confidence percentage")
    severity: str
    affected_area: str
    description: str
    possible_causes: List[str]
    environmental_triggers: List[str]
    recommended_actions: List[str]
    medications: List[str]
    heatmap_url: str
    original_image_url: str
    analyzed_at: datetime
    requires_dermatologist: bool
    risk_score: float
    all_probabilities: Dict[str, float]


class DiseaseInfo:
    _data = {
        "acne": {
            "description": "Acne vulgaris is a common skin condition where hair follicles become clogged with oil and dead skin cells, causing pimples, blackheads, and cysts.",
            "causes": ["Excess sebum production", "Bacterial infection (C. acnes)", "Hormonal changes", "Clogged hair follicles", "Stress"],
            "triggers": ["High humidity increases oil production", "UV radiation worsens inflammation", "Air pollutants clog pores"],
            "actions": ["Wash face twice daily with gentle cleanser", "Apply non-comedogenic moisturizer", "Use SPF 30+ sunscreen", "Avoid touching face", "Stay hydrated"],
            "medications": ["Benzoyl Peroxide 2.5–5%", "Salicylic Acid Cleanser", "Niacinamide Serum (10%)", "Retinoid Cream (prescription)"],
        },
        "eczema": {
            "description": "Atopic dermatitis (eczema) is a chronic condition causing inflamed, itchy, and cracked skin, commonly occurring on hands, feet, ankles, neck, and eyelids.",
            "causes": ["Genetic factors", "Immune system dysfunction", "Skin barrier defects", "Environmental triggers", "Allergens"],
            "triggers": ["Dry air reduces skin barrier", "High AQI irritates sensitive skin", "Temperature extremes trigger flares"],
            "actions": ["Moisturize 2–3 times daily", "Use fragrance-free products", "Identify and avoid triggers", "Cool compresses for itching"],
            "medications": ["Hydrocortisone cream 1%", "Tacrolimus ointment (prescription)", "Antihistamines for itch", "Emollients"],
        },
        "psoriasis": {
            "description": "Psoriasis is a chronic autoimmune condition that accelerates the skin cell lifecycle, causing cells to build up rapidly on the skin surface.",
            "causes": ["Autoimmune response", "Genetic predisposition", "Immune system triggers", "Medications"],
            "triggers": ["Stress worsens psoriasis", "UV exposure can trigger flares", "Cold dry weather"],
            "actions": ["Keep skin moisturized", "Avoid triggers", "Use prescribed topical treatments", "Consider light therapy"],
            "medications": ["Topical corticosteroids", "Vitamin D analogues", "Methotrexate (prescription)", "Biologics"],
        },
        "melanoma": {
            "description": "⚠️ Melanoma is the most serious type of skin cancer. Early detection is critical. Please consult a dermatologist immediately.",
            "causes": ["UV radiation exposure", "Genetic factors", "Multiple moles", "Fair skin", "Family history"],
            "triggers": ["UV index > 6 significantly increases risk", "Tanning beds", "Repeated sunburns"],
            "actions": ["CONSULT A DERMATOLOGIST IMMEDIATELY", "Avoid all sun exposure", "Apply SPF 50+ daily", "Document and monitor lesion"],
            "medications": ["Surgical excision (treatment)", "Immunotherapy", "Targeted therapy", "Chemotherapy"],
        },
        "healthy": {
            "description": "Your skin appears healthy! No significant skin conditions detected. Maintain your current skincare routine.",
            "causes": [],
            "triggers": [],
            "actions": ["Continue current skincare routine", "Apply SPF daily", "Stay hydrated", "Eat antioxidant-rich foods"],
            "medications": [],
        },
    }

    @classmethod
    def _get(cls, key: str, field: str, default=None):
        return cls._data.get(key, cls._data.get("healthy", {})).get(field, default or [])

    @classmethod
    def get_description(cls, key: str) -> str:
        return cls._get(key, "description") or "Condition detected by AI analysis."

    @classmethod
    def get_causes(cls, key: str) -> List[str]:
        return cls._get(key, "causes")

    @classmethod
    def get_triggers(cls, key: str) -> List[str]:
        return cls._get(key, "triggers")

    @classmethod
    def get_actions(cls, key: str) -> List[str]:
        return cls._get(key, "actions")

    @classmethod
    def get_medications(cls, key: str) -> List[str]:
        return cls._get(key, "medications")
