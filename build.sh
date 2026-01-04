#!/bin/sh

./destroy.sh

echo "⬇️  Pull image terbaru..."
docker compose pull

# Build (jika pakai Dockerfile)
echo "🔨 Build container..."
docker compose build

# Jalankan container
echo "▶️  Menjalankan container..."
docker compose up -d

# Status container
echo "📦 Status container:"
docker compose ps
