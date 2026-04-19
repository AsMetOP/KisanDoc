#!/usr/bin/env bash
# ══════════════════════════════════════════════════════════════════════
# KisanDoc Complete Project Setup Script
# ══════════════════════════════════════════════════════════════════════
#
# WHY A BASH SCRIPT?
#   "Works on my machine" is the #1 developer frustration.
#   A setup script makes onboarding REPRODUCIBLE.
#   Anyone can run one command and get a working dev environment.
#   This is how professional open source projects work.
#
# WHY BASH (not Python or Makefile)?
#   Bash is available on macOS, Linux, and WSL (Windows Subsystem for Linux).
#   It can run shell commands natively (flutter, git, pip).
#   Python would need Python first. Make needs make.
#   Bash is the lowest common denominator.
#
# HOW TO RUN:
#   chmod +x setup.sh    # Make executable
#   ./setup.sh           # Run it
#
# PLATFORM: macOS / Ubuntu / Debian / WSL2

set -e  # WHY set -e? Exit immediately if any command fails.
        # Without this, a failed `flutter pub get` would silently continue.
        # Fail fast and loud is better than fail silently and confusingly.

# ── Color codes for pretty output
# WHY ANSI codes? Terminal color makes errors/success visually distinct.
# Farmers won't see this — this is for developers.
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color — reset to default

# ── Helper functions
log_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $1"; }
log_step()    { echo -e "\n${BOLD}${CYAN}══ $1 ══${NC}"; }

# ── Banner
echo -e "${GREEN}"
cat << 'EOF'
  _  ___                 ____
 | |/ (_)___  __ _ _ __ |  _ \  ___   ___
 | ' /| / __|/ _` | '_ \| | | |/ _ \ / __|
 | . \| \__ \ (_| | | | | |_| | (_) | (__
 |_|\_\_|___/\__,_|_| |_|____/ \___/ \___|

  Crop Disease Diagnosis App — Setup Script
  For farmers of Odisha, India
EOF
echo -e "${NC}"

# ── Check OS
log_step "Checking System"
OS="$(uname -s)"
case "${OS}" in
    Linux*)   MACHINE=Linux ;;
    Darwin*)  MACHINE=Mac ;;
    *)        log_error "Unsupported OS: ${OS}"; exit 1 ;;
esac
log_info "Detected OS: ${MACHINE}"

# ── Check Flutter installation
log_step "Checking Flutter"
if ! command -v flutter &> /dev/null; then
    log_error "Flutter not found!"
    echo ""
    echo "  Install Flutter from: https://flutter.dev/docs/get-started/install"
    echo ""
    echo "  Quick install (Linux/Mac):"
    echo "    snap install flutter --classic    # Linux (Ubuntu)"
    echo "    brew install --cask flutter        # Mac (Homebrew)"
    echo ""
    exit 1
fi

FLUTTER_VERSION=$(flutter --version 2>&1 | head -1)
log_success "Flutter found: ${FLUTTER_VERSION}"

# Check Flutter version is 3.16+
FLUTTER_MAJOR=$(flutter --version 2>&1 | grep -oP 'Flutter \K\d+')
if [[ "$FLUTTER_MAJOR" -lt 3 ]]; then
    log_warn "Flutter 3.x required. Found ${FLUTTER_VERSION}. Upgrade with: flutter upgrade"
fi

# ── Check Dart
if ! command -v dart &> /dev/null; then
    log_error "Dart not found (should come with Flutter)"
    exit 1
fi
DART_VERSION=$(dart --version 2>&1)
log_success "Dart found: ${DART_VERSION}"

# ── Check Python
log_step "Checking Python"
if ! command -v python3 &> /dev/null; then
    log_warn "Python 3 not found — needed for model training"
    log_warn "Install: sudo apt install python3 python3-pip  (Ubuntu)"
    log_warn "Install: brew install python3  (Mac)"
    PYTHON_AVAILABLE=false
else
    PYTHON_VERSION=$(python3 --version 2>&1)
    log_success "Python found: ${PYTHON_VERSION}"
    PYTHON_AVAILABLE=true
fi

# ── Create project structure
log_step "Creating Project Structure"

PROJECT_ROOT="$(pwd)/kisandoc"

# WHY check if directory exists?
# Running setup.sh twice shouldn't break things.
# Idempotent scripts are professional practice.
if [[ -d "$PROJECT_ROOT" ]]; then
    log_warn "Project directory already exists: ${PROJECT_ROOT}"
    read -p "Overwrite? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log_info "Keeping existing directory. Running flutter pub get..."
        cd "$PROJECT_ROOT"
        flutter pub get
        log_success "Dependencies updated!"
        exit 0
    fi
    rm -rf "$PROJECT_ROOT"
fi

# Create Flutter project
log_info "Creating Flutter project..."
flutter create \
    --org com.kisandoc \
    --project-name kisandoc \
    --platforms android \
    kisandoc

cd "$PROJECT_ROOT"

log_success "Flutter project created at: ${PROJECT_ROOT}"

# Create full directory structure
log_info "Creating app directory structure..."
mkdir -p lib/{core/{constants,theme,utils,providers},data/models,services,screens/{onboarding,home,diagnosis,history,shop_locator,settings},widgets}
mkdir -p assets/{model,labels,images}
mkdir -p scripts
log_success "Directory structure created"

# ── Copy source files (from script directory)
log_step "Installing Source Files"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if source files exist (when running from the repo)
if [[ -d "$SCRIPT_DIR/lib" ]]; then
    log_info "Copying source files from repository..."
    cp -r "$SCRIPT_DIR/lib/"* lib/
    cp -r "$SCRIPT_DIR/assets/"* assets/
    cp -r "$SCRIPT_DIR/scripts/"* scripts/
    cp "$SCRIPT_DIR/pubspec.yaml" pubspec.yaml
    cp "$SCRIPT_DIR/android/app/src/main/AndroidManifest.xml" android/app/src/main/AndroidManifest.xml
    log_success "Source files copied"
else
    log_warn "Source files not found in ${SCRIPT_DIR}/lib"
    log_warn "Please manually copy lib/, assets/, scripts/, pubspec.yaml"
fi

# ── Install Flutter dependencies
log_step "Installing Flutter Dependencies"
log_info "Running: flutter pub get"
flutter pub get
log_success "Flutter dependencies installed"

# ── Install Python ML dependencies
log_step "Setting Up ML Environment"

if [[ "$PYTHON_AVAILABLE" == true ]]; then
    log_info "Installing Python ML dependencies..."

    # WHY --break-system-packages?
    # Modern Linux distros (Ubuntu 23.04+) protect system Python.
    # This flag allows installing into the system environment.
    # Alternative: create a virtual environment (see below).

    python3 -m pip install \
        tensorflow \
        pillow \
        numpy \
        requests \
        beautifulsoup4 \
        --break-system-packages \
        --quiet \
        2>&1 | tail -5

    log_success "Python ML dependencies installed"

    # ── Generate disease database
    log_info "Generating disease database from ICAR data..."
    cd scripts
    python3 scraper.py
    cd ..

    # Copy generated database to lib/data
    if [[ -f "scripts/disease_database.dart" ]]; then
        cp scripts/disease_database.dart lib/data/disease_database.dart
        log_success "Disease database generated and copied to lib/data/"
    fi

    # ── Train and convert model
    log_info "Training ML model (synthetic demo data)..."
    log_warn "This creates a demo model. For production, use PlantVillage dataset."
    cd scripts
    python3 model_conversion.py
    cd ..

    if [[ -f "assets/model/kisandoc.tflite" ]]; then
        MODEL_SIZE=$(du -sh assets/model/kisandoc.tflite | cut -f1)
        log_success "TFLite model created: ${MODEL_SIZE}"
    else
        log_warn "Model file not created. You may need to run scripts/model_conversion.py manually."
        log_warn "Creating placeholder model file..."
        # Create a minimal placeholder so the app compiles
        python3 -c "
import tensorflow as tf
import numpy as np

# Minimal model for compilation verification
inputs = tf.keras.Input(shape=(224, 224, 3))
x = tf.keras.layers.GlobalAveragePooling2D()(inputs)
outputs = tf.keras.layers.Dense(15, activation='softmax')(x)
model = tf.keras.Model(inputs, outputs)

converter = tf.lite.TFLiteConverter.from_keras_model(model)
tflite = converter.convert()
with open('assets/model/kisandoc.tflite', 'wb') as f:
    f.write(tflite)
print('Placeholder model created')
" 2>&1
    fi
else
    log_warn "Python not available — skipping model training"
    log_warn "You'll need to:"
    log_warn "  1. Install Python: sudo apt install python3 python3-pip"
    log_warn "  2. Run: pip install tensorflow"
    log_warn "  3. Run: python3 scripts/model_conversion.py"
    log_warn "  4. Run: python3 scripts/scraper.py"

    # Create minimal placeholder files so Flutter can compile
    log_info "Creating placeholder model file..."
    touch assets/model/kisandoc.tflite
fi

# ── Verify asset files
log_step "Verifying Assets"

check_file() {
    if [[ -f "$1" ]]; then
        SIZE=$(du -sh "$1" 2>/dev/null | cut -f1)
        log_success "$1 (${SIZE})"
    else
        log_error "MISSING: $1"
    fi
}

check_file "assets/model/kisandoc.tflite"
check_file "assets/labels/labels.txt"
check_file "lib/main.dart"
check_file "lib/app.dart"
check_file "lib/data/disease_database.dart"
check_file "lib/data/kvk_data.dart"
check_file "lib/services/ml_service.dart"
check_file "lib/services/severity_service.dart"
check_file "lib/services/tts_service.dart"
check_file "lib/services/storage_service.dart"
check_file "pubspec.yaml"

# ── Flutter doctor
log_step "Running Flutter Doctor"
flutter doctor 2>&1 | head -20
echo ""

# ── Connect device check
log_step "Checking Connected Devices"
flutter devices

# ── Build verification (compile check without running)
log_step "Build Verification"
log_info "Checking if project compiles..."

if flutter build apk --debug 2>&1 | tail -10 | grep -q "Built build"; then
    APK_PATH=$(flutter build apk --debug 2>&1 | grep "Built" | grep -oP '(?<=Built ).*\.apk')
    APK_SIZE=$(du -sh "build/app/outputs/flutter-apk/app-debug.apk" 2>/dev/null | cut -f1)
    log_success "Debug APK built successfully! (${APK_SIZE})"
else
    log_warn "Build had issues — check output above"
    log_warn "Common fix: flutter clean && flutter pub get"
fi

# ── Success summary
echo ""
echo -e "${GREEN}${BOLD}"
echo "════════════════════════════════════════════════"
echo "  ✅ KisanDoc Setup Complete!"
echo "════════════════════════════════════════════════"
echo -e "${NC}"
echo ""
echo -e "${BOLD}Next steps:${NC}"
echo ""
echo "  1. Connect Android device (USB debugging ON)"
echo "     OR start Android emulator"
echo ""
echo "  2. Run the app:"
echo "     ${CYAN}cd ${PROJECT_ROOT}${NC}"
echo "     ${CYAN}flutter run${NC}"
echo ""
echo "  3. For production model (real disease detection):"
echo "     Download PlantVillage from:"
echo "     https://www.kaggle.com/datasets/vipoooool/new-plant-diseases-dataset"
echo "     Then: ${CYAN}python3 scripts/model_conversion.py --use-real-data${NC}"
echo ""
echo "  4. Build release APK:"
echo "     ${CYAN}flutter build apk --release${NC}"
echo "     APK: build/app/outputs/flutter-apk/app-release.apk"
echo ""
echo -e "${BOLD}Useful commands:${NC}"
echo "  flutter clean            # Clean build cache"
echo "  flutter pub get          # Reinstall dependencies"
echo "  flutter analyze          # Check for code issues"
echo "  flutter test             # Run tests"
echo ""
echo "  Questions? Check README.md"
echo ""
echo -e "${GREEN}Built for the farmers of Odisha 🌾${NC}"
echo ""
