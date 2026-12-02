from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel
from typing import List, Optional
from datetime import datetime
from app.core.security import get_current_user
from app.core.database import get_db

router = APIRouter()


class ReportSummary(BaseModel):
    report_id: str
    disease_name: str
    confidence: float
    risk_score: float
    severity: str
    created_at: datetime
    image_url: str


class ReportsListResponse(BaseModel):
    reports: List[ReportSummary]
    total: int
    avg_risk_score: float


@router.get("/reports", response_model=ReportsListResponse)
async def get_reports(
    limit: int = Query(20, ge=1, le=100),
    current_user: dict = Depends(get_current_user),
):
    db = get_db()
    docs = (
        db.collection("predictions")
        .where("user_id", "==", current_user["uid"])
        .order_by("analyzed_at", direction="DESCENDING")
        .limit(limit)
        .stream()
    )
    reports = []
    for doc in docs:
        d = doc.to_dict()
        reports.append(ReportSummary(
            report_id=d.get("prediction_id", doc.id),
            disease_name=d.get("disease_name", ""),
            confidence=d.get("confidence", 0),
            risk_score=d.get("risk_score", 0),
            severity=d.get("severity", ""),
            created_at=d.get("analyzed_at", datetime.utcnow()),
            image_url=d.get("original_image_url", ""),
        ))
    avg = sum(r.risk_score for r in reports) / len(reports) if reports else 0
    return ReportsListResponse(reports=reports, total=len(reports), avg_risk_score=round(avg, 1))


@router.delete("/reports/{report_id}")
async def delete_report(
    report_id: str,
    current_user: dict = Depends(get_current_user),
):
    db = get_db()
    db.collection("predictions").document(report_id).delete()
    return {"message": "Report deleted"}
