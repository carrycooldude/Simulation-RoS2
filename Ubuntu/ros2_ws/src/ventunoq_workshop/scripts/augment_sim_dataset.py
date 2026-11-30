#!/usr/bin/env python3
"""Create mild image augmentations from distinct Gazebo camera frames."""
import hashlib
import os
from pathlib import Path
import random
import cv2
import numpy as np

ROOT = Path.home() / "ros2_ws" / "datasets" / "edgeimpulse"
random.seed(2206)
np.random.seed(2206)
for label in ("clear", "obstacle"):
    folder = ROOT / label
    originals = []
    hashes = set()
    for path in sorted(folder.glob("*.jpg")):
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if digest not in hashes and not path.name.startswith("aug_"):
            originals.append(path)
            hashes.add(digest)
    written = 0
    for source_index, path in enumerate(originals, 1):
        base = cv2.imread(str(path), cv2.IMREAD_COLOR)
        if base is None:
            continue
        height, width = base.shape[:2]
        for variant in range(8):
            alpha = random.uniform(0.88, 1.12)
            beta = random.randint(-12, 12)
            image = cv2.convertScaleAbs(base, alpha=alpha, beta=beta)
            hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
            hsv[:, :, 0] = (hsv[:, :, 0].astype(np.int16) + random.randint(-2, 2)) % 180
            hsv[:, :, 1] = np.clip(
                hsv[:, :, 1].astype(np.int16) + random.randint(-8, 8), 0, 255
            ).astype(np.uint8)
            image = cv2.cvtColor(hsv, cv2.COLOR_HSV2BGR)
            angle = random.uniform(-2.0, 2.0)
            dx, dy = random.randint(-5, 5), random.randint(-4, 4)
            matrix = cv2.getRotationMatrix2D((width / 2, height / 2), angle, 1.0)
            matrix[0, 2] += dx
            matrix[1, 2] += dy
            image = cv2.warpAffine(
                image, matrix, (width, height), borderMode=cv2.BORDER_REFLECT_101
            )
            out = folder / f"aug_{label}_{source_index:02d}_{variant + 1:02d}.jpg"
            cv2.imwrite(str(out), image, [cv2.IMWRITE_JPEG_QUALITY, 92])
            written += 1
    print(f"{label}: {len(originals)} distinct source frames; wrote {written} augmentations")
