from fastapi import APIRouter, Depends
from pydantic import BaseModel
from datetime import datetime
from app.core.security import get_current_user
from app.core.database import get_db

router = APIRouter()

SKIN_KNOWLEDGE_BASE = {
    "acne": "Acne vulgaris is caused by clogged follicles, hormonal changes, and bacteria. Treatment includes benzoyl peroxide, salicylic acid, and retinoids. Always consult a dermatologist for severe cases.",
    "eczema": "Eczema (atopic dermatitis) causes inflamed, itchy skin. Avoid triggers, moisturize regularly, and use topical corticosteroids during flare-ups.",
    "psoriasis": "Psoriasis is a chronic autoimmune condition. Treatments include topical steroids, vitamin D analogues, light therapy, and biologics.",
    "sunscreen": "Use broad-spectrum SPF 30+ daily. For high UV (>6), use SPF 50+ and reapply every 2 hours.",
    "dry skin": "Moisturize with ceramide-based creams, avoid hot showers, drink 2-3L water daily, and use a humidifier.",
    "melanoma": "⚠️ URGENT: Use the ABCDE rule — Asymmetry, Border, Color, Diameter, Evolution. See a dermatologist IMMEDIATELY if concerned.",
    "uv": "UV radiation damages DNA in skin cells. Always use SPF 30+, wear protective clothing, and avoid peak hours 10AM-4PM.",
    "pollution": "Air pollution accelerates aging and worsens skin conditions. Use antioxidant vitamin C serum and barrier creams on high AQI days.",
    "rosacea": "Rosacea causes facial redness and visible blood vessels. Avoid triggers like alcohol, spicy food, and UV. Use gentle skincare.",
    "vitiligo": "Vitiligo causes skin pigment loss. It's not contagious. Treatments include topical steroids, light therapy, and camouflage makeup.",
}


def get_bot_response(message: str) -> str:
    lower = message.lower()

    for keyword, response in SKIN_KNOWLEDGE_BASE.items():
        if keyword in lower:
            return response

    if any(w in lower for w in ["hello", "hi", "hey", "help"]):
        return "Hello! I'm your EcoDerm AI assistant. I can answer questions about skin conditions, prevention, treatment, and interpreting your scan results. What would you like to know?"

    if any(w in lower for w in ["thank", "thanks"]):
        return "You're welcome! Remember to maintain your skincare routine and consult a dermatologist for medical concerns. 😊"

    if any(w in lower for w in ["dermatologist", "doctor", "specialist"]):
        return "You should see a dermatologist if: your condition doesn't improve with OTC treatment, you have suspicious moles, severe or spreading rashes, or chronic conditions like psoriasis. Use the 'Find Doctor' feature in EcoDerm AI to locate nearby specialists."

    return (
        "That's a great skin health question. Based on current dermatological research, I recommend "
        "maintaining a consistent skincare routine: gentle cleansing, regular moisturizing, daily SPF "
        "protection, and adequate hydration. For specific medical concerns, please consult a qualified "
        "dermatologist. Is there a specific condition I can help you learn about?"
    )


class ChatRequest(BaseModel):
    message: str
    session_id: str = ""


class ChatResponse(BaseModel):
    response: str
    timestamp: datetime
    session_id: str


@router.post("/chat", response_model=ChatResponse)
async def chat(
    request: ChatRequest,
    current_user: dict = Depends(get_current_user),
):
    if not request.message.strip():
        raise ValueError("Message cannot be empty")

    response_text = get_bot_response(request.message)

    # Save chat history to Firestore
    try:
        db = get_db()
        db.collection("chat_history").document(current_user["uid"]).collection(
            "messages"
        ).add({
            "user_message": request.message,
            "bot_response": response_text,
            "timestamp": datetime.utcnow(),
            "session_id": request.session_id,
        })
    except Exception:
        pass  # Non-critical

    return ChatResponse(
        response=response_text,
        timestamp=datetime.utcnow(),
        session_id=request.session_id,
    )
