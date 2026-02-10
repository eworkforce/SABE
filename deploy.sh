#!/bin/bash
set -e
BASE_DIR="/opt/openclaw"
ENV_FILE="$BASE_DIR/.env"

echo ">>> Starting OpenClaw Deployment..."

# Validate .env
if [ ! -f "$ENV_FILE" ]; then
    echo "ERROR: .env file missing at $ENV_FILE"
    exit 1
fi

# Generate config from template
echo ">>> Generating configuration..."
export $(cat $ENV_FILE | xargs)
envsubst < "$BASE_DIR/config_template.json" > "$BASE_DIR/config/openclaw.json"

# Launch containers
echo ">>> Starting containers..."
cd "$BASE_DIR"
docker compose up -d --remove-orphans

# Verify
sleep 10
if docker ps | grep -q "openclaw-core"; then
    echo ">>> SUCCESS: Gateway running on Tailscale hostname: openclaw-gateway-01"
    echo ">>> Access: ws://openclaw-gateway-01:18789"
else
    echo ">>> ERROR: Container failed. Check: docker compose logs"
    exit 1
fi
