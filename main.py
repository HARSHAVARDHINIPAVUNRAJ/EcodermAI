"""
EcoDerm AI – FastAPI Backend
Intelligent Environmental-Aware Skin Disease Prediction and Risk Assessment System
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.gzip import GZipMiddleware
import uvicorn

from app.api.v1 import predict, risk_score, recommendations, chat, reports, users, environment, admin
from app.core.config import settings
from app.core.database import init_firebase

# ── App Factory ───────────────────────────────────────────────────────────────
app = FastAPI(
    title="EcoDerm AI API",
    description="AI-powered skin disease prediction with environmental risk assessment",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# ── Middleware ────────────────────────────────────────────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.add_middleware(GZipMiddleware, minimum_size=1000)

# ── Startup ───────────────────────────────────────────────────────────────────
@app.on_event("startup")
async def startup_event():
    await init_firebase()
    print("✅ EcoDerm AI Backend started successfully")

# ── Health check ─────────────────────────────────────────────────────────────
@app.get("/health", tags=["Health"])
async def health_check():
    return {"status": "healthy", "version": "1.0.0", "service": "EcoDerm AI"}

# ── Routers ───────────────────────────────────────────────────────────────────
app.include_router(predict.router,         prefix="/api/v1", tags=["Prediction"])
app.include_router(risk_score.router,      prefix="/api/v1", tags=["Risk Assessment"])
app.include_router(recommendations.router, prefix="/api/v1", tags=["Recommendations"])
app.include_router(chat.router,            prefix="/api/v1", tags=["Chatbot"])
app.include_router(reports.router,         prefix="/api/v1", tags=["Reports"])
app.include_router(users.router,           prefix="/api/v1", tags=["Users"])
app.include_router(environment.router,     prefix="/api/v1", tags=["Environment"])
app.include_router(admin.router,           prefix="/api/v1", tags=["Admin"])

if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
