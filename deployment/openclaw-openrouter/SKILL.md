---
name: openclaw-deploy
description: Systematic and flawless deployment of OpenClaw Gateway. Use this skill when the user wants to deploy OpenClaw to a host server, ensuring the Docker image is built on the source machine first. Includes scripts for building, packaging, and installing.
---

# OpenClaw Deployment Guide

This skill provides a systematic workflow for deploying OpenClaw Gateway. It enforces a "Build on Source, Deploy on Host" pattern to ensure consistency and avoid building on production servers.

## Workflow Overview

1.  **Source Machine**: Build Docker image and package artifacts.
2.  **Transfer**: Copy the package to the Host Server.
3.  **Host Server**: Install and run.

## Prerequisites

-   **Source Machine**: Docker installed, access to OpenClaw source code.
-   **Host Machine**: Docker and Docker Compose installed.

## Step 1: Build on Source Machine

1.  Navigate to the root of the OpenClaw source code.
2.  Ensure the following files from this skill are present in the source root:
    -   `scripts/build.sh` (as `build.sh`)
    -   `scripts/install.sh` (as `install.sh`)
    -   `assets/docker-compose.yml` (as `docker-compose.yml`)
3.  Run the build script:

```bash
chmod +x build.sh
./build.sh
```

This will:
-   Build the Docker image `openclaw:openrouter-m2.5-latest`.
-   Save it to `openclaw-image.tar.gz`.
-   Package it with `docker-compose.yml`, `install.sh`, config, and JS artifacts into `openclaw-deployment.tar.gz`.

## Step 2: Transfer to Host

Transfer the generated `openclaw-deployment.tar.gz` to the target server.

```bash
scp openclaw-deployment.tar.gz user@host:/path/to/deployment/
```

## Step 3: Deploy on Host Machine

On the host server, extract the package and run the installation script.

```bash
# Create directory
mkdir -p openclaw
# Extract
tar -xzf openclaw-deployment.tar.gz -C openclaw
cd openclaw
# Make executable
chmod +x install.sh
# Run Installation
./install.sh
```

The `install.sh` script handles:
-   Loading the Docker image from the tarball.
-   Setting up `.env` configuration (Gateway Token, API Key).
-   Starting services with `docker compose`.
-   Verifying the deployment.

## Troubleshooting

-   **Image Load Failed**: Ensure `openclaw-image.tar.gz` is present inside the package.
-   **Docker Socket**: Ensure the user has permission to access `/var/run/docker.sock` (add to `docker` group).
