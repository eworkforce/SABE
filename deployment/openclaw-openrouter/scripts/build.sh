#!/bin/bash
set -e

# ANSI Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

IMAGE_NAME="openclaw:openrouter-m2.5-latest"
OUTPUT_DIR="deployment_package"

echo -e "${GREEN}=== OpenClaw Build & Package Script ===${NC}"

# Check for Docker
if ! command -v docker &> /dev/null; then
    echo "Docker is required to build the image."
    exit 1
fi

# Step 1: Build Docker Image
echo -e "${YELLOW}[Step 1] Building Docker image: ${IMAGE_NAME}...${NC}"
# Assuming Dockerfile is in current directory
docker build -t "$IMAGE_NAME" .

# Step 2: Save Image
echo -e "${YELLOW}[Step 2] Saving image to openclaw-image.tar.gz...${NC}"
docker save "$IMAGE_NAME" | gzip > openclaw-image.tar.gz

# Step 3: Package Artifacts
echo -e "${YELLOW}[Step 3] Creating deployment package...${NC}"
mkdir -p "$OUTPUT_DIR"
mv openclaw-image.tar.gz "$OUTPUT_DIR/"

# Copy necessary files if they exist
[ -f docker-compose.yml ] && cp docker-compose.yml "$OUTPUT_DIR/"
[ -f install.sh ] && cp install.sh "$OUTPUT_DIR/"
[ -d config ] && cp -r config "$OUTPUT_DIR/"
[ -d workspace ] && cp -r workspace "$OUTPUT_DIR/"

# Copy specific JS files if they exist (based on current setup)
for f in *.js; do
    [ -f "$f" ] && cp "$f" "$OUTPUT_DIR/"
done

# Create final archive
tar -czf openclaw-deployment.tar.gz -C "$OUTPUT_DIR" .
rm -rf "$OUTPUT_DIR"

echo -e "${GREEN}[Success] Package created: openclaw-deployment.tar.gz${NC}"
echo "Transfer this file to the host server and run install.sh inside."
