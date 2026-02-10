set -e

# S.A.B.E. Android Rebuild Script
# Applies patches and rebuilds the APK via Docker

BASE_DIR="/opt/openclaw/source/apps/android/app"
SRC_MAIN="$BASE_DIR/src/main/java/ai/openclaw/android"

echo "🦞 Starting S.A.B.E. Android Build..."

# 1. Reset Permissions (Ensure we can write)
echo ">>> Fixing permissions..."
chmod -R a+rw /opt/openclaw/source/apps/android

# 2. Patch SecurePrefs.kt (Add Token/Pass Storage)
echo ">>> Patching SecurePrefs.kt..."
cat > /tmp/patch_secureprefs.py << 'PYEOF'
import re
path = "/opt/openclaw/source/apps/android/app/src/main/java/ai/openclaw/android/SecurePrefs.kt"
with open(path, "r") as f: content = f.read()

# Check if already patched
if "manualToken" in content:
    print("SecurePrefs already patched.")
else:
    old_block = '  val manualTls: StateFlow<Boolean> = _manualTls'
    new_block = '''  val manualTls: StateFlow<Boolean> = _manualTls

  private val _manualToken =
    MutableStateFlow(prefs.getString("gateway.token.${_instanceId.value}", null)?.trim() ?: "")\n  val manualToken: StateFlow<String> = _manualToken

  private val _manualPassword =
    MutableStateFlow(prefs.getString("gateway.password.${_instanceId.value}", null)?.trim() ?: "")\n  val manualPassword: StateFlow<String> = _manualPassword'''
    content = content.replace(old_block, new_block, 1)

    old_setter = '''  fun setManualTls(value: Boolean) {
    prefs.edit { putBoolean("gateway.manual.tls", value) }
    _manualTls.value = value
  }'''
    new_setter = '''  fun setManualTls(value: Boolean) {
    prefs.edit { putBoolean("gateway.manual.tls", value) }
    _manualTls.value = value
  }

  fun setManualToken(value: String) {
    val trimmed = value.trim()
    saveGatewayToken(trimmed)
    _manualToken.value = trimmed
  }

  fun setManualPassword(value: String) {
    val trimmed = value.trim()
    saveGatewayPassword(trimmed)
    _manualPassword.value = trimmed
  }'''
    content = content.replace(old_setter, new_setter, 1)
    with open(path, "w") as f: f.write(content)
    print("SecurePrefs patched.")
PYEOF
python3 /tmp/patch_secureprefs.py

# 3. Patch NodeRuntime.kt (Expose Fields)
echo ">>> Patching NodeRuntime.kt..."
cat > /tmp/patch_noderuntime.py << 'PYEOF'
path = "/opt/openclaw/source/apps/android/app/src/main/java/ai/openclaw/android/NodeRuntime.kt"
with open(path, "r") as f: content = f.read()

if "manualToken" in content:
    print("NodeRuntime already patched.")
else:
    old_val = '  val manualTls: StateFlow<Boolean> = prefs.manualTls'
    new_val = '''  val manualTls: StateFlow<Boolean> = prefs.manualTls
  val manualToken: StateFlow<String> = prefs.manualToken
  val manualPassword: StateFlow<String> = prefs.manualPassword'''
    content = content.replace(old_val, new_val, 1)

    old_fun = '''  fun setManualTls(value: Boolean) {
    prefs.setManualTls(value)
  }'''
    new_fun = '''  fun setManualTls(value: Boolean) {
    prefs.setManualTls(value)
  }

  fun setManualToken(value: String) {
    prefs.setManualToken(value)
  }

  fun setManualPassword(value: String) {
    prefs.setManualPassword(value)
  }'''
    content = content.replace(old_fun, new_fun, 1)
    with open(path, "w") as f: f.write(content)
    print("NodeRuntime patched.")
PYEOF
python3 /tmp/patch_noderuntime.py

# 4. Patch MainViewModel.kt (Expose to UI)
echo ">>> Patching MainViewModel.kt..."
cat > /tmp/patch_viewmodel.py << 'PYEOF'
path = "/opt/openclaw/source/apps/android/app/src/main/java/ai/openclaw/android/MainViewModel.kt"
with open(path, "r") as f: content = f.read()

if "manualToken" in content:
    print("MainViewModel already patched.")
else:
    old_val = '  val manualTls: StateFlow<Boolean> = runtime.manualTls'
    new_val = '''  val manualTls: StateFlow<Boolean> = runtime.manualTls
  val manualToken: StateFlow<String> = runtime.manualToken
  val manualPassword: StateFlow<String> = runtime.manualPassword'''
    content = content.replace(old_val, new_val, 1)

    old_fun = '''  fun setManualTls(value: Boolean) {
    runtime.setManualTls(value)
  }'''
    new_fun = '''  fun setManualTls(value: Boolean) {
    runtime.setManualTls(value)
  }

  fun setManualToken(value: String) {
    runtime.setManualToken(value)
  }

  fun setManualPassword(value: String) {
    runtime.setManualPassword(value)
  }'''
    content = content.replace(old_fun, new_fun, 1)
    with open(path, "w") as f: f.write(content)
    print("MainViewModel patched.")
PYEOF
python3 /tmp/patch_viewmodel.py

# 5. Patch SettingsSheet.kt (Add UI Fields)
echo ">>> Patching SettingsSheet.kt..."
cat > /tmp/patch_ui.py << 'PYEOF'
path = "/opt/openclaw/source/apps/android/app/src/main/java/ai/openclaw/android/ui/SettingsSheet.kt"
with open(path, "r") as f: content = f.read()

if "Gateway Token" in content:
    print("SettingsSheet already patched.")
else:
    # Imports
    old_import = 'import androidx.compose.material3.Text'
    new_import = '''import androidx.compose.material3.Text
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation'''
    content = content.replace(old_import, new_import, 1)

    # State
    old_state = '  val manualTls by viewModel.manualTls.collectAsState()'
    new_state = '''  val manualTls by viewModel.manualTls.collectAsState()
  val manualToken by viewModel.manualToken.collectAsState()
  val manualPassword by viewModel.manualPassword.collectAsState()'''
    content = content.replace(old_state, new_state, 1)

    # UI Fields
    old_ui = '''            modifier = Modifier.alpha(if (manualEnabled) 1f else 0.5f),
          )'''
    new_ui = '''            modifier = Modifier.alpha(if (manualEnabled) 1f else 0.5f),
          )

          OutlinedTextField(
            value = manualToken,
            onValueChange = viewModel::setManualToken,
            label = { Text("Gateway Token") },
            modifier = Modifier.fillMaxWidth(),
            enabled = manualEnabled,
          )

          OutlinedTextField(
            value = manualPassword,
            onValueChange = viewModel::setManualPassword,
            label = { Text("Password (optional)") },
            modifier = Modifier.fillMaxWidth(),
            enabled = manualEnabled,
            visualTransformation = PasswordVisualTransformation(),
            keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Password),
          )'''
    content = content.replace(old_ui, new_ui, 1)
    with open(path, "w") as f: f.write(content)
    print("SettingsSheet patched.")
PYEOF
python3 /tmp/patch_ui.py

# 6. Patch GatewaySession.kt (Origin Header)
echo ">>> Patching GatewaySession.kt (Origin Header)..."
cat > /tmp/patch_origin.py << 'PYEOF'
path = "/opt/openclaw/source/apps/android/app/src/main/java/ai/openclaw/android/gateway/GatewaySession.kt"
with open(path, "r") as f: content = f.read()

if 'header("Origin"' in content:
    print("GatewaySession already patched.")
else:
    old_code = '      val request = Request.Builder().url(url).build()'
    new_code = '      val request = Request.Builder().url(url).header("Origin", "https://${endpoint.host}").build()'
    content = content.replace(old_code, new_code, 1)
    with open(path, "w") as f: f.write(content)
    print("GatewaySession patched.")
PYEOF
python3 /tmp/patch_origin.py

# 7. Patch NodeApp.kt (Bouncy Castle Registration)
echo ">>> Patching NodeApp.kt (Crypto Provider)..."
cat > /tmp/patch_nodeapp.py << 'PYEOF'
path = "/opt/openclaw/source/apps/android/app/src/main/java/ai/openclaw/android/NodeApp.kt"
with open(path, "r") as f: content = f.read()

if "BouncyCastleProvider" in content:
    print("NodeApp already patched.")
else:
    old_import = 'import android.app.Application'
    new_import = '''import android.app.Application
import java.security.Security
import org.bouncycastle.jce.provider.BouncyCastleProvider'''
    content = content.replace(old_import, new_import, 1)

    old_create = '  override fun onCreate() {'
    new_create = '''  override fun onCreate() {
    super.onCreate()
    Security.removeProvider("BC")\n    Security.addProvider(BouncyCastleProvider())'''
    # Careful replacement to avoid double super.onCreate if already there
    content = content.replace('    super.onCreate()', '') # remove existing
    content = content.replace(old_create, new_create, 1)
    with open(path, "w") as f: f.write(content)
    print("NodeApp patched.")
PYEOF
python3 /tmp/patch_nodeapp.py

# 8. Patch build.gradle.kts (Bouncy Castle Dep)
echo ">>> Patching build.gradle.kts..."
sed -i '0,/implementation("org.bouncycastle:bcprov-jdk18on:1.77")/s///' /opt/openclaw/source/apps/android/app/build.gradle.kts || true
grep -q "org.bouncycastle:bcprov-jdk18on:1.77" /opt/openclaw/source/apps/android/app/build.gradle.kts || sed -i '/dependencies {/a \  implementation("org.bouncycastle:bcprov-jdk18on:1.77")' /opt/openclaw/source/apps/android/app/build.gradle.kts

# 9. Build via Docker
echo ">>> Building APK via Docker..."
docker run --rm -v /opt/openclaw/source:/project openclaw-android-builder bash -c "cd apps/android && ./gradlew :app:assembleDebug"

# 10. Copy Artifact
echo ">>> Publishing APK..."
mkdir -p /opt/openclaw/public
cp /opt/openclaw/source/apps/android/app/build/outputs/apk/debug/openclaw-*-debug.apk /opt/openclaw/public/openclaw-sabe-signed.apk
chown sabe:sabe /opt/openclaw/public/openclaw-sabe-signed.apk

echo "✅ BUILD COMPLETE! APK at /opt/openclaw/public/openclaw-sabe-signed.apk"
