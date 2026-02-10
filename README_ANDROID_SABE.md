# S.A.B.E. Android Node - Build Guide
**(Secure Agent Backend Environment)**

This document details how to build the custom OpenClaw Android Node required for the S.A.B.E. architecture.

## Why a Custom Build?
The stock OpenClaw Android app does not support our "Dark Architecture" (Tailscale VPN + HTTPS Sidecar) out of the box. We applied critical patches to enable:

1.  **Manual Token Entry:** Added UI fields for "Gateway Token" and "Password" (missing in stock app).
2.  **Tailscale Compatibility:** Fixed "Origin mismatch" errors by forcing the app to send an `Origin` header matching the Host.
3.  **Legacy Device Support:** Fixed `Ed25519` crypto crashes on Android 12 (Hammer devices) by injecting the BouncyCastle security provider.

## Prerequisites
*   Ubuntu Server with Docker installed.
*   The `openclaw-android-builder` Docker image (built via `Dockerfile.android-build`).
*   Source code in `/opt/openclaw/source`.

## How to Rebuild
We have automated the entire patching and building process into a single script.

### 1. Run the Build Script
```bash
cd /opt/openclaw
sudo ./rebuild_android_sabe.sh
```

### 2. Download the APK
The script will output the APK to `/opt/openclaw/public/openclaw-sabe-signed.apk`.
You can serve it via Tailscale:
```bash
# Serve /opt/openclaw/public on port 8000
python3 -m http.server 8000 --directory /opt/openclaw/public
# Point Tailscale to it
tailscale serve --bg http://127.0.0.1:8000
```
Download link: `https://your-tailscale-domain/openclaw-sabe-signed.apk`

## Technical Details of Patches

### 1. UI & Auth Flow
*   **File:** `ui/SettingsSheet.kt`
*   **Change:** Added `OutlinedTextField` for Token and Password.
*   **Logic:** `MainViewModel` -> `NodeRuntime` -> `SecurePrefs` stores these credentials.

### 2. Security & Networking
*   **File:** `gateway/GatewaySession.kt`
*   **Change:** Modified `OkHttpClient` request builder to add `.header("Origin", "https://${endpoint.host}")`.
*   **Reason:** The Gateway server rejects WebSocket connections from "UI" clients if the Origin is missing or doesn't match the Host.

### 3. Cryptography
*   **File:** `NodeApp.kt` & `build.gradle.kts`
*   **Change:** Added `org.bouncycastle:bcprov-jdk18on` dependency and registered it in `onCreate`.
*   **Reason:** Fixes `Ed25519 KeyPairGenerator not available` crash on some Android devices.

## Troubleshooting
*   **"Origin not allowed":** Ensure the patch in `GatewaySession.kt` is applied correctly.
*   **"Token missing":** Ensure you entered the token in the new UI field.
*   **"Ed25519 error":** Verify BouncyCastle is in `build.gradle.kts`.

**S.A.B.E. Certified Build** 🦞🛡️
