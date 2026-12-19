#!/usr/bin/env bash
set -e

# Local Android APK export using standard Godot 4.8 (no Mono).
# Requirements: JDK 17+, Android SDK and standard Godot export templates.

GODOT_BIN="${GODOT_BIN:-/home/helier/projects/Godot_v4.8-stable_linux.x86_64}"
PROJECT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="$PROJECT_PATH/builds"
APK_NAME="ClasicosMenteActiva2D-v0.4.0.apk"
APK_PATH="$OUTPUT_DIR/$APK_NAME"
KEYSTORE="$PROJECT_PATH/android/debug.keystore"

echo "=========================================="
echo " Compilando APK v0.4.0 - Sopa de Letras"
echo "=========================================="

# 1. Debug keystore (APK v2 signing; not versioned)
if [ ! -f "$KEYSTORE" ]; then
    echo "-> Generando keystore de depuración..."
    mkdir -p "$PROJECT_PATH/android"
    keytool -genkey -v -keystore "$KEYSTORE" -alias debugkey -keyalg RSA \
        -keysize 2048 -validity 10000 -storepass android -keypass android \
        -dname "CN=Debug,O=Debug,C=ES" >/dev/null 2>&1
fi

# 2. Ensure a JDK 17+ for Gradle (Godot reads it from editor settings)
EDITOR_SETTINGS="$HOME/.config/godot/editor_settings-4.8.tres"
JDK_PATH="$(ls -d /usr/lib/jvm/java-21-openjdk-amd64 /usr/lib/jvm/java-17-openjdk-amd64 2>/dev/null | head -1)"
if [ -n "$JDK_PATH" ] && [ -f "$EDITOR_SETTINGS" ]; then
    if grep -q '^export/android/java_sdk_path' "$EDITOR_SETTINGS"; then
        sed -i "s|^export/android/java_sdk_path = .*|export/android/java_sdk_path = \"$JDK_PATH\"|" "$EDITOR_SETTINGS"
    else
        printf 'export/android/java_sdk_path = "%s"\n' "$JDK_PATH" >> "$EDITOR_SETTINGS"
    fi
    echo "-> JDK para Gradle: $JDK_PATH"
fi

# 3. Export APK with headless standard Godot (Gradle release + signing)
echo "-> Exportando APK con Godot estándar..."
if [ ! -f "$GODOT_BIN" ]; then
    echo "¡Error! No se encuentra el binario de Godot en: $GODOT_BIN"
    echo "Exporta la variable GODOT_BIN con la ruta correcta."
    exit 1
fi

mkdir -p "$OUTPUT_DIR"
rm -f "$APK_PATH"

# Godot may return a non-zero code on ADB warnings even when the APK exists.
"$GODOT_BIN" --path "$PROJECT_PATH" --headless --export-release "Android" "$APK_PATH" || true

if [ ! -f "$APK_PATH" ]; then
    echo "¡Error! No se generó el APK. Revisa la salida de Godot."
    exit 1
fi

echo "=========================================="
echo " ¡Build completada con éxito!"
echo " APK generado en: $APK_PATH"
echo " Tamaño: $(du -h "$APK_PATH" | cut -f1)"
echo "=========================================="
