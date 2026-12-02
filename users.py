from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, EmailStr
from typing import Optional
from datetime import datetime
from app.core.security import get_current_user, create_access_token
from app.core.database import get_db

router = APIRouter()


class UserProfile(BaseModel):
    uid: str
    name: str
    email: str
    age: Optional[int] = None
    gender: Optional[str] = None
    height: Optional[float] = None
    weight: Optional[float] = None
    skin_type: str = "Normal"
    allergies: Optional[str] = None
    existing_conditions: Optional[str] = None
    medications: Optional[str] = None
    outdoor_hours: float = 2.0
    water_intake: float = 2.0
    lifestyle: str = "Moderately Active"
    created_at: datetime = datetime.utcnow()


class UpdateProfileRequest(BaseModel):
    name: Optional[str] = None
    age: Optional[int] = None
    gender: Optional[str] = None
    height: Optional[float] = None
    weight: Optional[float] = None
    skin_type: Optional[str] = None
    allergies: Optional[str] = None
    existing_conditions: Optional[str] = None
    medications: Optional[str] = None
    outdoor_hours: Optional[float] = None
    water_intake: Optional[float] = None
    lifestyle: Optional[str] = None


@router.get("/users/me", response_model=UserProfile)
async def get_profile(current_user: dict = Depends(get_current_user)):
    db = get_db()
    doc = db.collection("users").document(current_user["uid"]).get()
    if not doc.exists:
        raise HTTPException(status_code=404, detail="User profile not found")
    return UserProfile(**doc.to_dict())


@router.put("/users/me", response_model=UserProfile)
async def update_profile(
    request: UpdateProfileRequest,
    current_user: dict = Depends(get_current_user),
):
    db = get_db()
    updates = {k: v for k, v in request.dict().items() if v is not None}
    updates["updated_at"] = datetime.utcnow()
    db.collection("users").document(current_user["uid"]).update(updates)
    doc = db.collection("users").document(current_user["uid"]).get()
    return UserProfile(**doc.to_dict())


@router.delete("/users/me")
async def delete_account(current_user: dict = Depends(get_current_user)):
    """Permanently delete user account and all associated data."""
    db = get_db()
    uid = current_user["uid"]
    # Delete subcollections
    for collection in ["predictions", "reports", "chat_history"]:
        docs = db.collection("users").document(uid).collection(collection).stream()
        for doc in docs:
            doc.reference.delete()
    db.collection("users").document(uid).delete()
    return {"message": "Account deleted successfully"}
