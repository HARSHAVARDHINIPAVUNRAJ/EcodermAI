from pydantic_settings import BaseSettings
from typing import List


class Settings(BaseSettings):
    # App
    APP_NAME: str = "EcoDerm AI"
    APP_VERSION: str = "1.0.0"
    DEBUG: bool = False

    # Security
    SECRET_KEY: str = "your-secret-key-change-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7  # 7 days

    # CORS
    ALLOWED_ORIGINS: List[str] = [
        "http://localhost:3000",
        "http://localhost:8080",
        "https://ecoderm.ai",
    ]

    # Firebase
    FIREBASE_CREDENTIALS_PATH: str = "firebase-credentials.json"
    FIREBASE_STORAGE_BUCKET: str = "ecoderm-ai.appspot.com"

    # ML Model
    MODEL_PATH: str = "ml/models/ecoderm_efficientnetb3.h5"
    MODEL_IMAGE_SIZE: int = 224
    CONFIDENCE_THRESHOLD: float = 0.6

    # External APIs
    OPENWEATHER_API_KEY: str = ""
    OPENAQ_API_KEY: str = ""
    GOOGLE_PLACES_API_KEY: str = ""

    # Redis (optional caching)
    REDIS_URL: str = "redis://localhost:6379"
    CACHE_TTL_SECONDS: int = 1800  # 30 min

    class Config:
        env_file = ".env"
        case_sensitive = True


settings = Settings()
