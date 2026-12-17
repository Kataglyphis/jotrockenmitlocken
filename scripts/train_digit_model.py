#!/usr/bin/env python3
"""train_digit_model.py [--epochs N] [--out PATH]: trains the home page's digit net on MNIST and writes its int8 weights.

A 784-64-10 multilayer perceptron with ReLU, trained with plain minibatch SGD and momentum on MNIST shifted by up
to two pixels, so a digit drawn off-centre is still read. Run it in the CI image (numpy); the data is cached under
build/mnist. The output format is the one lib/Pages/DigitPage/digit_net.dart reads:
"DGT1", then per layer uint16 inputs, uint16 outputs, float32 weight scale, int8 weights (row-major, outputs x
inputs), float32 biases; all little-endian.
"""

from __future__ import annotations

import argparse
import gzip
import json
import struct
import sys
import urllib.request
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "build" / "mnist"
DEFAULT_OUT = ROOT / "assets" / "models" / "digit_mlp.bin"
MIRROR = "https://ossci-datasets.s3.amazonaws.com/mnist/"
FILES = {
    "train_x": "train-images-idx3-ubyte.gz",
    "train_y": "train-labels-idx1-ubyte.gz",
    "test_x": "t10k-images-idx3-ubyte.gz",
    "test_y": "t10k-labels-idx1-ubyte.gz",
}
HIDDEN = 64


def _load(name: str) -> np.ndarray:
    CACHE.mkdir(parents=True, exist_ok=True)
    path = CACHE / FILES[name]
    if not path.exists():
        urllib.request.urlretrieve(MIRROR + FILES[name], path)
    with gzip.open(path, "rb") as f:
        data = f.read()
    if name.endswith("_x"):
        count, rows, cols = struct.unpack(">III", data[4:16])
        return np.frombuffer(data, np.uint8, offset=16).reshape(count, rows * cols).astype(np.float32) / 255
    return np.frombuffer(data, np.uint8, offset=8).astype(np.int64)


def shift(images: np.ndarray, rng: np.random.Generator, max_shift: int = 2) -> np.ndarray:
    """Moves each 28x28 image by up to max_shift pixels in x and y, filling with background."""
    out = np.zeros_like(images)
    grid = images.reshape(-1, 28, 28)
    dx = rng.integers(-max_shift, max_shift + 1, len(images))
    dy = rng.integers(-max_shift, max_shift + 1, len(images))
    target = out.reshape(-1, 28, 28)
    for i in range(len(images)):
        target[i] = np.roll(np.roll(grid[i], dy[i], axis=0), dx[i], axis=1)
    return out


def train(epochs: int, seed: int = 7) -> tuple[list[tuple[np.ndarray, np.ndarray]], float]:
    rng = np.random.default_rng(seed)
    x, y = _load("train_x"), _load("train_y")
    tx, ty = _load("test_x"), _load("test_y")
    w1 = rng.normal(0, np.sqrt(2 / 784), (HIDDEN, 784)).astype(np.float32)
    b1 = np.zeros(HIDDEN, np.float32)
    w2 = rng.normal(0, np.sqrt(2 / HIDDEN), (10, HIDDEN)).astype(np.float32)
    b2 = np.zeros(10, np.float32)
    params = [w1, b1, w2, b2]
    velocity = [np.zeros_like(p) for p in params]
    rate, momentum, batch = 0.05, 0.9, 128
    for epoch in range(epochs):
        xs = shift(x, rng)
        order = rng.permutation(len(xs))
        for start in range(0, len(xs), batch):
            idx = order[start : start + batch]
            a0, labels = xs[idx], y[idx]
            z1 = a0 @ w1.T + b1
            a1 = np.maximum(z1, 0)
            z2 = a1 @ w2.T + b2
            p = np.exp(z2 - z2.max(axis=1, keepdims=True))
            p /= p.sum(axis=1, keepdims=True)
            p[np.arange(len(idx)), labels] -= 1
            d2 = p / len(idx)
            d1 = (d2 @ w2) * (z1 > 0)
            grads = [d1.T @ a0, d1.sum(0), d2.T @ a1, d2.sum(0)]
            for param, vel, grad in zip(params, velocity, grads, strict=True):
                vel *= momentum
                vel -= rate * grad
                param += vel
        rate *= 0.8
        accuracy = float((predict(params, tx) == ty).mean())
        print(f"epoch {epoch + 1}: test accuracy {accuracy:.4f}", flush=True)
    return [(w1, b1), (w2, b2)], accuracy


def predict(params: list[np.ndarray], images: np.ndarray) -> np.ndarray:
    w1, b1, w2, b2 = params
    return (np.maximum(images @ w1.T + b1, 0) @ w2.T + b2).argmax(axis=1)


def quantize(weights: np.ndarray) -> tuple[float, np.ndarray]:
    """Symmetric int8 per layer: the largest weight maps to 127."""
    scale = float(np.abs(weights).max()) / 127
    return scale, np.clip(np.round(weights / scale), -127, 127).astype(np.int8)


def write(layers: list[tuple[np.ndarray, np.ndarray]], out: Path) -> None:
    blob = bytearray(b"DGT1")
    for weights, bias in layers:
        outputs, inputs = weights.shape
        scale, q = quantize(weights)
        blob += struct.pack("<HHf", inputs, outputs, scale)
        blob += q.tobytes()
        blob += bias.astype("<f4").tobytes()
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(bytes(blob))


def quantized_accuracy(layers: list[tuple[np.ndarray, np.ndarray]]) -> float:
    params: list[np.ndarray] = []
    for weights, bias in layers:
        scale, q = quantize(weights)
        params += [q.astype(np.float32) * scale, bias]
    return float((predict(params, _load("test_x")) == _load("test_y")).mean())


def write_fixture(layers: list[tuple[np.ndarray, np.ndarray]], path: Path) -> None:
    """One MNIST test image per digit with the int8 net's logits, so the Dart port is checked against numpy."""
    tx, ty = _load("test_x"), _load("test_y")
    params: list[np.ndarray] = []
    for weights, bias in layers:
        scale, q = quantize(weights)
        params += [q.astype(np.float32) * scale, bias]
    w1, b1, w2, b2 = params
    samples = []
    for digit in range(10):
        i = int(np.flatnonzero(ty == digit)[0])
        logits = np.maximum(tx[i] @ w1.T + b1, 0) @ w2.T + b2
        pixels = np.round(tx[i] * 255).astype(int).tolist()
        samples.append({"label": digit, "pixels": pixels, "logits": [round(float(v), 5) for v in logits]})
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(samples, separators=(",", ":")) + "\n", encoding="utf-8")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("--epochs", type=int, default=12)
    parser.add_argument("--out", type=Path, default=DEFAULT_OUT)
    args = parser.parse_args(argv)
    layers, accuracy = train(args.epochs)
    write(layers, args.out)
    write_fixture(layers, ROOT / "test" / "fixtures" / "digit_samples.json")
    q_accuracy = quantized_accuracy(layers)
    meta = {"float32TestAccuracy": round(accuracy, 4), "int8TestAccuracy": round(q_accuracy, 4), "hidden": HIDDEN}
    args.out.with_suffix(".json").write_text(json.dumps(meta, indent=1) + "\n", encoding="utf-8")
    print(f"{args.out}: {args.out.stat().st_size} bytes, int8 test accuracy {q_accuracy:.4f}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
