"""
EcoDerm AI – EfficientNetB3 Training Script
Trains a skin disease classifier on a dermoscopy dataset.

Usage:
    python ml/train_model.py --data_dir /path/to/dataset --epochs 30 --batch_size 32

Dataset structure expected:
    data_dir/
        train/
            acne/
            eczema/
            psoriasis/
            dermatitis/
            ringworm/
            melanoma/
            rosacea/
            vitiligo/
            fungal_infection/
            healthy/
        val/
            <same classes>/
        test/
            <same classes>/

You can use the HAM10000 + DermNet datasets.
"""

import argparse
import os
import numpy as np
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers
from tensorflow.keras.applications import EfficientNetB3
from tensorflow.keras.preprocessing.image import ImageDataGenerator
from tensorflow.keras.callbacks import (
    ModelCheckpoint, EarlyStopping, ReduceLROnPlateau, TensorBoard
)
import matplotlib.pyplot as plt

# ── Config ────────────────────────────────────────────────────────────────────
IMG_SIZE = 224
NUM_CLASSES = 10
CLASS_NAMES = [
    "acne", "eczema", "psoriasis", "dermatitis", "ringworm",
    "melanoma", "rosacea", "vitiligo", "fungal_infection", "healthy"
]


def build_model(num_classes: int = NUM_CLASSES) -> keras.Model:
    """Build EfficientNetB3-based transfer learning model."""
    base = EfficientNetB3(
        include_top=False,
        weights="imagenet",
        input_shape=(IMG_SIZE, IMG_SIZE, 3),
    )
    # Freeze base initially
    base.trainable = False

    inputs = keras.Input(shape=(IMG_SIZE, IMG_SIZE, 3))
    x = tf.keras.applications.efficientnet.preprocess_input(inputs)
    x = base(x, training=False)
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.BatchNormalization()(x)
    x = layers.Dropout(0.4)(x)
    x = layers.Dense(512, activation="relu")(x)
    x = layers.BatchNormalization()(x)
    x = layers.Dropout(0.3)(x)
    outputs = layers.Dense(num_classes, activation="softmax")(x)

    model = keras.Model(inputs, outputs, name="ecoderm_efficientnetb3")
    return model, base


def get_data_generators(data_dir: str, batch_size: int):
    """Create augmented train and validation data generators."""
    train_gen = ImageDataGenerator(
        rotation_range=20,
        width_shift_range=0.15,
        height_shift_range=0.15,
        horizontal_flip=True,
        vertical_flip=True,
        zoom_range=0.15,
        brightness_range=[0.8, 1.2],
        shear_range=0.1,
        fill_mode="nearest",
    )
    val_gen = ImageDataGenerator()  # No augmentation for validation

    train_ds = train_gen.flow_from_directory(
        os.path.join(data_dir, "train"),
        target_size=(IMG_SIZE, IMG_SIZE),
        batch_size=batch_size,
        class_mode="categorical",
        shuffle=True,
        seed=42,
    )
    val_ds = val_gen.flow_from_directory(
        os.path.join(data_dir, "val"),
        target_size=(IMG_SIZE, IMG_SIZE),
        batch_size=batch_size,
        class_mode="categorical",
        shuffle=False,
    )
    return train_ds, val_ds


def train(data_dir: str, epochs: int, batch_size: int, output_dir: str):
    os.makedirs(output_dir, exist_ok=True)
    model, base = build_model()

    # ── Phase 1: Train head only ──────────────────────────────────────────────
    model.compile(
        optimizer=keras.optimizers.Adam(1e-3),
        loss="categorical_crossentropy",
        metrics=["accuracy", keras.metrics.AUC(name="auc")],
    )
    model.summary()

    train_ds, val_ds = get_data_generators(data_dir, batch_size)

    callbacks = [
        ModelCheckpoint(
            os.path.join(output_dir, "ecoderm_best.h5"),
            save_best_only=True,
            monitor="val_accuracy",
            verbose=1,
        ),
        EarlyStopping(patience=8, restore_best_weights=True, verbose=1),
        ReduceLROnPlateau(patience=4, factor=0.5, min_lr=1e-7, verbose=1),
        TensorBoard(log_dir=os.path.join(output_dir, "logs")),
    ]

    print("\n── Phase 1: Training head (base frozen) ──")
    history1 = model.fit(
        train_ds,
        epochs=min(epochs, 15),
        validation_data=val_ds,
        callbacks=callbacks,
    )

    # ── Phase 2: Fine-tune top layers of base ─────────────────────────────────
    base.trainable = True
    # Freeze all but last 30 layers
    for layer in base.layers[:-30]:
        layer.trainable = False

    model.compile(
        optimizer=keras.optimizers.Adam(1e-5),
        loss="categorical_crossentropy",
        metrics=["accuracy", keras.metrics.AUC(name="auc")],
    )

    print("\n── Phase 2: Fine-tuning (top 30 base layers) ──")
    history2 = model.fit(
        train_ds,
        epochs=epochs,
        initial_epoch=len(history1.history["loss"]),
        validation_data=val_ds,
        callbacks=callbacks,
    )

    # ── Save final model ──────────────────────────────────────────────────────
    final_path = os.path.join(output_dir, "ecoderm_efficientnetb3.h5")
    model.save(final_path)
    print(f"\n✅ Model saved to: {final_path}")

    # ── Plot training curves ──────────────────────────────────────────────────
    _plot_history(history1, history2, output_dir)
    return model


def _plot_history(h1, h2, output_dir: str):
    acc = h1.history["accuracy"] + h2.history["accuracy"]
    val_acc = h1.history["val_accuracy"] + h2.history["val_accuracy"]
    loss = h1.history["loss"] + h2.history["loss"]
    val_loss = h1.history["val_loss"] + h2.history["val_loss"]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(14, 5))
    ax1.plot(acc, label="Train Accuracy")
    ax1.plot(val_acc, label="Val Accuracy")
    ax1.set_title("EcoDerm AI – Training Accuracy")
    ax1.legend()
    ax1.grid(True)

    ax2.plot(loss, label="Train Loss")
    ax2.plot(val_loss, label="Val Loss")
    ax2.set_title("EcoDerm AI – Training Loss")
    ax2.legend()
    ax2.grid(True)

    plt.tight_layout()
    plt.savefig(os.path.join(output_dir, "training_curves.png"), dpi=150)
    plt.close()
    print("📊 Training curves saved")


def evaluate(model_path: str, data_dir: str, batch_size: int):
    """Evaluate saved model on the test set."""
    model = keras.models.load_model(model_path)
    test_gen = ImageDataGenerator()
    test_ds = test_gen.flow_from_directory(
        os.path.join(data_dir, "test"),
        target_size=(IMG_SIZE, IMG_SIZE),
        batch_size=batch_size,
        class_mode="categorical",
        shuffle=False,
    )
    results = model.evaluate(test_ds, verbose=1)
    print(f"\n📊 Test Accuracy: {results[1]*100:.2f}%")
    print(f"📊 Test AUC:      {results[2]*100:.2f}%")
    return results


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Train EcoDerm AI model")
    parser.add_argument("--data_dir", type=str, required=True,
                        help="Path to dataset directory")
    parser.add_argument("--epochs", type=int, default=30)
    parser.add_argument("--batch_size", type=int, default=32)
    parser.add_argument("--output_dir", type=str, default="ml/models")
    parser.add_argument("--evaluate", action="store_true",
                        help="Run evaluation on test set after training")
    args = parser.parse_args()

    model = train(
        data_dir=args.data_dir,
        epochs=args.epochs,
        batch_size=args.batch_size,
        output_dir=args.output_dir,
    )

    if args.evaluate:
        evaluate(
            os.path.join(args.output_dir, "ecoderm_efficientnetb3.h5"),
            args.data_dir,
            args.batch_size,
        )
