#!/usr/bin/env bash
set -euo pipefail

# Local Android APK export using standard Godot 4.8 (no Mono).
# Requirements: JDK 17+, Android SDK and standard Godot export templates.
#
# Modos:
#   ./build_apk.sh                 -> debug (por defecto)
#   ./build_apk.sh --production    -> release firmado
#   ./build_apk.sh --install       -> instala y lanza en el dispositivo conectado
#   ./build_apk.sh --dry-run       -> valida y muestra comandos sin exportar
#
# Códigos de salida: 0 OK, 1 error de build, 2 uso incorrecto,
#                    3 firma de producción insegura (keystore de debug).

GODOT_BIN="${GODOT_BIN:-/home/helier/projects/Godot_v4.8-stable_linux.x86_64}"
PROJECT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRESET="${PRESET:-Android}"
PRESET_FILE="$PROJECT_PATH/export_presets.cfg"
OUTPUT_DIR="$PROJECT_PATH/builds"
KEYSTORE_DIR="$PROJECT_PATH/android"
KEYSTORE="$KEYSTORE_DIR/debug.keystore"
EDITOR_SETTINGS="$HOME/.config/godot/editor_settings-4.8.tres"
ALLOW_DEBUG_KEYSTORE="${ALLOW_DEBUG_KEYSTORE:-0}"

MODE="debug"      # debug | production
DO_INSTALL=0
DRY_RUN=0

usage() {
    cat <<'EOF'
Uso: build_apk.sh [opciones]

  (sin opciones)     Exporta APK debug (por defecto).
  --production       Exporta APK release (firmado).
  --debug            Fuerza modo debug.
  --install          Instala el APK con adb y lanza la app.
  --no-install       No instalar (por defecto).
  --dry-run, -n      Valida entorno y muestra comandos sin exportar.
  --help, -h         Muestra esta ayuda.

Variables de entorno:
  GODOT_BIN              Ruta al binario de Godot 4.8.
  PRESET                 Nombre del preset (default: Android).
  JAVA_SDK_PATH          Ruta al JDK 17+ (si no se autodetecta).
  ALLOW_DEBUG_KEYSTORE=1 Permite --production firmado con debug.keystore.
EOF
}

die() { echo "¡Error! $*" >&2; exit "${2:-1}"; }

while [ $# -gt 0 ]; do
    case "$1" in
        --production|--release) MODE="production" ;;
        --debug)                MODE="debug" ;;
        --install)              DO_INSTALL=1 ;;
        --no-install)           DO_INSTALL=0 ;;
        --dry-run|-n)           DRY_RUN=1 ;;
        --help|-h)              usage; exit 0 ;;
        true|false|1|0)
            echo "¡Error! El argumento posicional '$1' ya no se admite." >&2
            echo "Usa --production para release o ninguna opción para debug." >&2
            exit 2
            ;;
        *) echo "¡Error! Opción desconocida: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

[ -f "$PROJECT_PATH/project.godot" ] || die "No se encontró project.godot en $PROJECT_PATH"
[ -f "$PRESET_FILE" ] || die "No se encontró export_presets.cfg"

# --- Preset Android -------------------------------------------------------
grep -qE "^name=\"${PRESET}\"$" "$PRESET_FILE" || die "Preset '$PRESET' no existe en export_presets.cfg"
grep -q '^platform="Android"$' "$PRESET_FILE" || die "El preset '$PRESET' no es de plataforma Android"

preset_value() {
    grep -m1 "^$1=" "$PRESET_FILE" | cut -d= -f2- | tr -d '"' || true
}

PACKAGE_NAME="$(preset_value 'package/unique_name')"
[ -n "$PACKAGE_NAME" ] || die "package/unique_name vacío en el preset '$PRESET'"

# --- Versión y nombre del APK --------------------------------------------
PROJECT_VERSION="$(sed -n 's/^config\/version="\(.*\)"$/\1/p' "$PROJECT_PATH/project.godot" | head -1)"
[ -n "$PROJECT_VERSION" ] || die "config/version no definida en project.godot"

if [ "$MODE" = "production" ]; then
    APK_NAME="ClasicosMenteActiva2D-v${PROJECT_VERSION}.apk"
    EXPORT_FLAG="--export-release"
else
    APK_NAME="ClasicosMenteActiva2D-v${PROJECT_VERSION}-debug.apk"
    EXPORT_FLAG="--export-debug"
fi
APK_PATH="$OUTPUT_DIR/$APK_NAME"

echo "=========================================="
echo " Compilando APK v${PROJECT_VERSION} - Sopa de Letras"
echo " Modo: $MODE | Preset: $PRESET"
echo "=========================================="

# --- JDK 17+ --------------------------------------------------------------
find_jdk() {
    local candidate
    for candidate in "${JAVA_SDK_PATH:-}" \
                     /usr/lib/jvm/java-21-openjdk-amd64 \
                     /usr/lib/jvm/java-17-openjdk-amd64; do
        if [ -n "$candidate" ] && [ -x "$candidate/bin/java" ]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}
JDK_PATH="$(find_jdk || true)"
[ -n "$JDK_PATH" ] || echo "-> Aviso: no se encontró JDK 17+; Godot usará el de sus editor settings."

KEYTOOL="${KEYTOOL:-}"
if [ -z "$KEYTOOL" ]; then
    if [ -n "$JDK_PATH" ] && [ -x "$JDK_PATH/bin/keytool" ]; then
        KEYTOOL="$JDK_PATH/bin/keytool"
    else
        KEYTOOL="$(command -v keytool || true)"
    fi
fi

# Godot (Gradle) lee la ruta del JDK de los editor settings.
configure_editor_settings() {
    local current
    if [ ! -f "$EDITOR_SETTINGS" ]; then
        echo "-> Aviso: $EDITOR_SETTINGS no existe; configura el JDK en el editor."
        return 0
    fi

    if [ -n "$JDK_PATH" ]; then
        if grep -q '^export/android/java_sdk_path' "$EDITOR_SETTINGS"; then
            current="$(grep -m1 '^export/android/java_sdk_path' "$EDITOR_SETTINGS" | cut -d= -f2- | tr -d ' "')"
            if [ "$current" != "$JDK_PATH" ]; then
                [ "$DRY_RUN" = 1 ] && echo "   [dry-run] actualizar java_sdk_path -> $JDK_PATH"
                if [ "$DRY_RUN" = 0 ]; then
                    sed -i "s|^export/android/java_sdk_path = .*|export/android/java_sdk_path = \"$JDK_PATH\"|" "$EDITOR_SETTINGS"
                fi
            fi
        elif grep -q '^\[resource\]' "$EDITOR_SETTINGS"; then
            [ "$DRY_RUN" = 1 ] && echo "   [dry-run] añadir java_sdk_path -> $JDK_PATH"
            if [ "$DRY_RUN" = 0 ]; then
                sed -i "/^\[resource\]/a export/android/java_sdk_path = \"$JDK_PATH\"" "$EDITOR_SETTINGS"
            fi
        else
            echo "-> Aviso: no se pudo escribir java_sdk_path en los editor settings."
        fi
    fi

    if ! grep -q '^export/android/android_sdk_path' "$EDITOR_SETTINGS"; then
        echo "-> Aviso: export/android/android_sdk_path no está configurado."
    fi
}

# --- Keystore / firma -----------------------------------------------------
resolve_path() {
    case "$1" in
        /*) echo "$1" ;;
        *)  echo "$PROJECT_PATH/$1" ;;
    esac
}

DEBUG_KS_CFG="$(preset_value 'keystore/debug')"
RELEASE_KS_CFG="$(preset_value 'keystore/release')"
DEBUG_KS_ABS="$(resolve_path "${DEBUG_KS_CFG:-android/debug.keystore}")"
RELEASE_KS_ABS="$(resolve_path "${RELEASE_KS_CFG:-android/debug.keystore}")"

if [ "$MODE" = "production" ] && { [ "$RELEASE_KS_ABS" = "$DEBUG_KS_ABS" ] || [ "$RELEASE_KS_ABS" = "$KEYSTORE" ]; }; then
    if [ "$ALLOW_DEBUG_KEYSTORE" != "1" ]; then
        echo "¡Error! El preset '$PRESET' firma release con debug.keystore (keystore/release)." >&2
        echo "Configura un keystore de release real antes de --production." >&2
        echo "Para forzar (NO recomendado): ALLOW_DEBUG_KEYSTORE=1 $0 --production" >&2
        exit 3
    fi
    echo "-> Aviso: --production firmado con debug.keystore (ALLOW_DEBUG_KEYSTORE=1)."
fi

if [ "$MODE" = "debug" ] && [ ! -f "$DEBUG_KS_ABS" ]; then
    [ -n "$KEYTOOL" ] || die "keytool no disponible; instala un JDK 17+ o define JAVA_SDK_PATH."
    if [ "$DRY_RUN" = 1 ]; then
        echo "   [dry-run] generar keystore: $DEBUG_KS_ABS"
    else
        echo "-> Generando keystore de depuración..."
        mkdir -p "$(dirname "$DEBUG_KS_ABS")"
        "$KEYTOOL" -genkeypair -v -keystore "$DEBUG_KS_ABS" -alias debugkey \
            -keyalg RSA -keysize 2048 -validity 10000 \
            -storepass android -keypass android \
            -dname "CN=Debug,O=Debug,C=ES" >/dev/null 2>&1
    fi
fi

configure_editor_settings

# --- Export ---------------------------------------------------------------
[ -x "$GODOT_BIN" ] || die "No se encuentra el binario de Godot en: $GODOT_BIN (define GODOT_BIN)."

if [ "$DRY_RUN" = 1 ]; then
    echo "   [dry-run] mkdir -p $OUTPUT_DIR"
    echo "   [dry-run] rm -f $APK_PATH"
    echo "   [dry-run] $GODOT_BIN --path \"$PROJECT_PATH\" --headless $EXPORT_FLAG \"$PRESET\" \"$APK_PATH\""
    if [ "$DO_INSTALL" = 1 ]; then
        echo "   [dry-run] adb install -r \"$APK_PATH\""
        echo "   [dry-run] adb shell am start -n $PACKAGE_NAME/.GodotApp"
    fi
    echo "-> Dry-run OK. Verifica la salida de Godot antes de exportar de verdad."
    exit 0
fi

mkdir -p "$OUTPUT_DIR"
rm -f "$APK_PATH"

echo "-> Exportando APK ($MODE)..."
if ! "$GODOT_BIN" --path "$PROJECT_PATH" --headless "$EXPORT_FLAG" "$PRESET" "$APK_PATH"; then
    die "Godot devolvió un código de error durante la exportación."
fi

[ -f "$APK_PATH" ] || die "No se generó el APK. Revisa la salida de Godot."
APK_BYTES="$(stat -c%s "$APK_PATH" 2>/dev/null || echo 0)"
[ "$APK_BYTES" -gt 0 ] || die "El APK generado está vacío: $APK_PATH"

echo "=========================================="
echo " ¡Build completada con éxito!"
echo " Modo: $MODE"
echo " APK: $APK_PATH"
echo " Tamaño: $(du -h "$APK_PATH" | cut -f1)"
echo "=========================================="

# --- adb install + launch -------------------------------------------------
if [ "$DO_INSTALL" = 1 ]; then
    command -v adb >/dev/null 2>&1 || die "adb no está en PATH."

    DEVICE_COUNT="$(adb devices | awk 'NR>1 && $2=="device" {n++} END {print n+0}')"
    [ "$DEVICE_COUNT" -gt 0 ] || die "No hay dispositivos adb conectados/autorizados."

    echo "-> Instalando en dispositivo ($DEVICE_COUNT conectado/s)..."
    if ! adb install -r "$APK_PATH"; then
        echo "-> Falló la instalación. Si cambió la firma, desinstala antes:" >&2
        echo "   adb uninstall $PACKAGE_NAME" >&2
        exit 1
    fi

    echo "-> Lanzando $PACKAGE_NAME..."
    if ! adb shell am start -n "$PACKAGE_NAME/.GodotApp" >/dev/null 2>&1; then
        adb shell monkey -p "$PACKAGE_NAME" -c android.intent.category.LAUNCHER 1 >/dev/null \
            || die "No se pudo lanzar la app."
    fi
    echo "-> App lanzada."
fi
