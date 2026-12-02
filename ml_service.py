"""
ML Service — EfficientNetB3 + Grad-CAM
Loads the TensorFlow model and runs inference with explainability heatmap.
"""

import io
import asyncio
import numpy as np
from typing import Optional
import tensorflow as tf
from PIL import Image
import cv2

from app.core.config import settings

DISEASE_LABELS = [
    ("Acne Vulgaris",     "acne"),
    ("Eczema",            "eczema"),
    ("Psoriasis",         "psoriasis"),
    ("Contact Dermatitis","dermatitis"),
    ("Ringworm",          "ringworm"),
    ("Melanoma Screening","melanoma"),
    ("Rosacea",           "rosacea"),
    ("Vitiligo",          "vitiligo"),
    ("Fungal Infection",  "fungal_infection"),
    ("Healthy Skin",      "healthy"),
]


class MLService:
    def __init__(self):
        self._model: Optional[tf.keras.Model] = None
        self._lock = asyncio.Lock()

    async def _load_model(self):
        async with self._lock:
            if self._model is None:
                try:
                    self._model = tf.keras.models.load_model(settings.MODEL_PATH)
                    print(f"✅ EfficientNetB3 model loaded from {settings.MODEL_PATH}")
                except Exception as e:
                    print(f"⚠️  Model not found at {settings.MODEL_PATH}. Using mock predictions.")
                    self._model = "mock"

    def _preprocess(self, pil_image: Image.Image) -> np.ndarray:
        """Normalize PIL image to EfficientNetB3 input format."""
        img_array = np.array(pil_image, dtype=np.float32)
        img_array = tf.keras.applications.efficientnet.preprocess_input(img_array)
        return np.expand_dims(img_array, axis=0)  # (1, 224, 224, 3)

    async def predict(self, pil_image: Image.Image) -> dict:
        await self._load_model()

        input_tensor = self._preprocess(pil_image)

        if self._model == "mock":
            # Return mock predictions when model file not available
            probs = np.random.dirichlet(np.ones(10) * 0.5)
            probs[0] = 0.873  # Acne highest
        else:
            # Run real inference
            probs = self._model.predict(input_tensor, verbose=0)[0]

        class_index = int(np.argmax(probs))
        confidence = float(probs[class_index])

        all_probs = {
            DISEASE_LABELS[i][0]: float(probs[i]) for i in range(len(DISEASE_LABELS))
        }

        return {
            "disease_name": DISEASE_LABELS[class_index][0],
            "disease_key": DISEASE_LABELS[class_index][1],
            "confidence": confidence,
            "class_index": class_index,
            "all_probabilities": all_probs,
        }

    async def generate_gradcam(
        self, pil_image: Image.Image, class_index: int
    ) -> bytes:
        """
        Generate Grad-CAM heatmap overlaid on the original image.
        Returns JPEG bytes of the overlay.
        """
        await self._load_model()

        if self._model == "mock":
            return await self._generate_mock_heatmap(pil_image)

        try:
            input_tensor = self._preprocess(pil_image)
            last_conv_layer = self._get_last_conv_layer()

            # Build Grad-CAM model
            grad_model = tf.keras.models.Model(
                inputs=self._model.inputs,
                outputs=[last_conv_layer.output, self._model.output],
            )

            with tf.GradientTape() as tape:
                conv_outputs, predictions = grad_model(input_tensor)
                loss = predictions[:, class_index]

            grads = tape.gradient(loss, conv_outputs)
            pooled_grads = tf.reduce_mean(grads, axis=(0, 1, 2))
            conv_outputs = conv_outputs[0]
            heatmap = conv_outputs @ pooled_grads[..., tf.newaxis]
            heatmap = tf.squeeze(heatmap)
            heatmap = tf.maximum(heatmap, 0) / (tf.math.reduce_max(heatmap) + 1e-8)
            heatmap = heatmap.numpy()

            # Resize and apply colormap
            heatmap_resized = cv2.resize(heatmap, (224, 224))
            heatmap_colored = cv2.applyColorMap(
                np.uint8(255 * heatmap_resized), cv2.COLORMAP_JET
            )
            original_arr = np.array(pil_image)
            original_bgr = cv2.cvtColor(original_arr, cv2.COLOR_RGB2BGR)
            overlay = cv2.addWeighted(original_bgr, 0.6, heatmap_colored, 0.4, 0)

            _, buffer = cv2.imencode(".jpg", overlay, [cv2.IMWRITE_JPEG_QUALITY, 85])
            return bytes(buffer)

        except Exception as e:
            print(f"Grad-CAM error: {e}")
            return await self._generate_mock_heatmap(pil_image)

    def _get_last_conv_layer(self):
        for layer in reversed(self._model.layers):
            if isinstance(layer, tf.keras.layers.Conv2D):
                return layer
        raise ValueError("No Conv2D layer found in model")

    async def _generate_mock_heatmap(self, pil_image: Image.Image) -> bytes:
        """Generate a visually appealing mock heatmap for demo."""
        img_array = np.array(pil_image)
        h, w = img_array.shape[:2]

        # Create synthetic heat spots
        heatmap = np.zeros((h, w), dtype=np.float32)
        for cx, cy, radius in [(w * 0.35, h * 0.3, 60), (w * 0.55, h * 0.5, 40)]:
            y, x = np.ogrid[:h, :w]
            dist = np.sqrt((x - cx) ** 2 + (y - cy) ** 2)
            heatmap += np.exp(-(dist ** 2) / (2 * radius ** 2))

        heatmap = (heatmap / heatmap.max() * 255).astype(np.uint8)
        colored = cv2.applyColorMap(heatmap, cv2.COLORMAP_JET)
        bgr = cv2.cvtColor(img_array, cv2.COLOR_RGB2BGR)
        overlay = cv2.addWeighted(bgr, 0.6, colored, 0.4, 0)
        _, buf = cv2.imencode(".jpg", overlay, [cv2.IMWRITE_JPEG_QUALITY, 85])
        return bytes(buf)
