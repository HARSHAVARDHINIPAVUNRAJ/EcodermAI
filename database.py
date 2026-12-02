import firebase_admin
from firebase_admin import credentials, firestore, storage, auth
from .config import settings


_db = None
_bucket = None


async def init_firebase():
    global _db, _bucket
    if not firebase_admin._apps:
        cred = credentials.Certificate(settings.FIREBASE_CREDENTIALS_PATH)
        firebase_admin.initialize_app(cred, {
            "storageBucket": settings.FIREBASE_STORAGE_BUCKET
        })
    _db = firestore.client()
    _bucket = storage.bucket()
    print("✅ Firebase initialized")


def get_db() -> firestore.Client:
    if _db is None:
        raise RuntimeError("Firebase not initialized. Call init_firebase() first.")
    return _db


def get_bucket():
    if _bucket is None:
        raise RuntimeError("Firebase Storage not initialized.")
    return _bucket
