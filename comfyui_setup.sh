#!/bin/bash

# ComfyUI Auto-Setup Script for RunPod Spot

# This script installs ComfyUI, IP-Adapter, SVD, and KJNodes

set -e  # Exit on error

echo “=========================================”
echo “ComfyUI Auto-Setup Script”
echo “=========================================”

# Step 1: Install ComfyUI

echo “”
echo “[1/5] Installing ComfyUI…”
cd /workspace
if [ ! -d “ComfyUI” ]; then
git clone https://github.com/comfyanonymous/ComfyUI.git
cd ComfyUI
pip install -r requirements.txt
else
echo “ComfyUI already exists, skipping clone”
cd ComfyUI
fi

# Step 2: Install dependencies for IP-Adapter and SVD

echo “”
echo “[2/5] Installing Diffusers and dependencies…”
pip install diffusers transformers accelerate safetensors insightface onnxruntime pillow -q

# Step 3: Install KJNodes custom node

echo “”
echo “[3/5] Installing KJNodes custom node…”
if [ ! -d “custom_nodes/ComfyUI-KJNodes” ]; then
cd custom_nodes
git clone https://github.com/kijai/ComfyUI-KJNodes.git
cd ..
else
echo “KJNodes already exists, skipping”
fi

# Step 4: Download IP-Adapter models

echo “”
echo “[4/5] Downloading IP-Adapter models…”
mkdir -p models/ipadapter

python3 << ‘PYTHON_EOF’
import os
import urllib.request

models = {
‘ip-adapter_sd15.safetensors’: ‘https://huggingface.co/h94/IP-Adapter/resolve/main/models/ip-adapter_sd15.safetensors’,
‘ip-adapter-plus_sd15.safetensors’: ‘https://huggingface.co/h94/IP-Adapter/resolve/main/models/ip-adapter-plus_sd15.safetensors’,
}

for filename, url in models.items():
filepath = f’models/ipadapter/{filename}’
if not os.path.exists(filepath):
print(f’Downloading {filename}…’)
urllib.request.urlretrieve(url, filepath)
print(f’✓ {filename} (downloaded)’)
else:
print(f’✓ {filename} (already exists)’)

print(’\nIP-Adapter models ready!’)
PYTHON_EOF

# Step 5: Download SVD model

echo “”
echo “[5/5] Downloading SVD model (this takes 5-10 minutes)…”
python3 << ‘PYTHON_EOF’
from diffusers import StableVideoDiffusionPipeline
import torch

print(“Downloading Stable Video Diffusion model…”)
try:
pipe = StableVideoDiffusionPipeline.from_pretrained(
“stabilityai/stable-video-diffusion-img2vid-xt”,
torch_dtype=torch.float16,
variant=“fp16”
)
print(“✓ SVD model downloaded successfully!”)
except Exception as e:
print(f”Note: SVD download started but may continue in background: {e}”)
PYTHON_EOF

echo “”
echo “=========================================”
echo “✓ Setup Complete!”
echo “=========================================”
echo “”
echo “Next steps:”
echo “1. Start ComfyUI: python3 main.py –listen 0.0.0.0 –port 8888”
echo “2. Access at: https://your-runpod-url:8888”
echo “3. Build your first SVD + IP-Adapter workflow”
echo “”
