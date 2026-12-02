"""
Admin Dashboard API
Role-based access control — only users with admin role can access.
"""

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime, timedelta
from app.core.security import get_current_user
from app.core.database import get_db

router = APIRouter(prefix="/admin", tags=["Admin"])


def require_admin(current_user: dict = Depends(get_current_user)) -> dict:
    """Dependency that enforces admin role."""
    db = get_db()
    doc = db.collection("users").document(current_user["uid"]).get()
    if not doc.exists or doc.to_dict().get("role") != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin access required",
        )
    return current_user


class DashboardStats(BaseModel):
    total_users: int
    total_predictions: int
    predictions_today: int
    avg_risk_score: float
    most_common_disease: str
    active_users_7days: int


class UserSummary(BaseModel):
    uid: str
    name: str
    email: str
    skin_type: str
    total_scans: int
    last_active: Optional[datetime]
    avg_risk_score: float


@router.get("/stats", response_model=DashboardStats)
async def get_dashboard_stats(admin: dict = Depends(require_admin)):
    db = get_db()

    users = list(db.collection("users").stream())
    total_users = len(users)

    predictions = list(db.collection("predictions").stream())
    total_predictions = len(predictions)

    today = datetime.utcnow().replace(hour=0, minute=0, second=0)
    preds_today = sum(
        1 for p in predictions
        if p.to_dict().get("analyzed_at", datetime.min) >= today
    )

    risk_scores = [
        p.to_dict().get("risk_score", 0)
        for p in predictions
        if p.to_dict().get("risk_score") is not None
    ]
    avg_risk = sum(risk_scores) / len(risk_scores) if risk_scores else 0

    disease_counts: dict = {}
    for p in predictions:
        d = p.to_dict().get("disease_key", "unknown")
        disease_counts[d] = disease_counts.get(d, 0) + 1
    most_common = max(disease_counts, key=disease_counts.get) if disease_counts else "N/A"

    week_ago = datetime.utcnow() - timedelta(days=7)
    active_users = sum(
        1 for u in users
        if u.to_dict().get("last_active", datetime.min) >= week_ago
    )

    return DashboardStats(
        total_users=total_users,
        total_predictions=total_predictions,
        predictions_today=preds_today,
        avg_risk_score=round(avg_risk, 1),
        most_common_disease=most_common.replace("_", " ").title(),
        active_users_7days=active_users,
    )


@router.get("/users", response_model=List[UserSummary])
async def list_users(
    limit: int = 50,
    admin: dict = Depends(require_admin),
):
    db = get_db()
    users = db.collection("users").limit(limit).stream()

    result = []
    for u in users:
        data = u.to_dict()
        preds = list(
            db.collection("predictions")
            .where("userId", "==", u.id)
            .stream()
        )
        risk_scores = [p.to_dict().get("risk_score", 0) for p in preds]
        avg_risk = sum(risk_scores) / len(risk_scores) if risk_scores else 0

        result.append(UserSummary(
            uid=u.id,
            name=data.get("name", ""),
            email=data.get("email", ""),
            skin_type=data.get("skinType", "Normal"),
            total_scans=len(preds),
            last_active=data.get("last_active"),
            avg_risk_score=round(avg_risk, 1),
        ))
    return result


@router.delete("/users/{uid}")
async def delete_user(uid: str, admin: dict = Depends(require_admin)):
    db = get_db()
    db.collection("users").document(uid).delete()
    return {"message": f"User {uid} deleted"}


@router.get("/predictions/export")
async def export_predictions(
    limit: int = 1000,
    admin: dict = Depends(require_admin),
):
    """Export all predictions as JSON for analytics."""
    db = get_db()
    docs = db.collection("predictions").limit(limit).stream()
    return [d.to_dict() for d in docs]
