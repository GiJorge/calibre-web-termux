#!/data/data/com.termux/files/usr/bin/bash
# Unofficial Calibre-Web installer for Termux (arm64)
set -e

CW_TAG="0.6.27"
REPO="GiJorge/calibre-web-termux"
WH_NAME="calibre-web-wheels-py3.14-arm64.tar.gz"
WH_SHA256="34fe96d18f85255b9e6ea3486333ab14dc203bbd23d733fdadde534a34cccc8c"
WH_URL="https://github.com/$REPO/releases/download/wheels-py3.14/$WH_NAME"
DIR="$HOME/calibre-web"
VENV="$HOME/calibre-web-venv"
DATA="$HOME/calibre-web-data"
INSTALLER_DIR="$(cd "$(dirname "$0")" && pwd)"

[ -d "$PREFIX/bin" ] || { echo "Run this inside Termux."; exit 1; }
[ "$(uname -m)" = "aarch64" ] || { echo "arm64 only. Detected: $(uname -m)"; exit 1; }
[ -d "$DIR" ] && { echo "$DIR already exists. Move it first (your data in $DATA is kept), then rerun."; exit 1; }
[ -d "$VENV" ] && { echo "$VENV already exists. Remove it first, then rerun."; exit 1; }

echo "==> Installing packages"
pkg update -y && pkg upgrade -y
pkg install -y git curl python python-pip libxml2 libxslt openssl libffi libc++ libandroid-support libmagic imagemagick

PYV="$(python -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")')"

echo "==> Cloning Calibre-Web $CW_TAG"
git clone --branch "$CW_TAG" --depth 1 https://github.com/janeczku/calibre-web.git "$DIR"

echo "==> Creating virtual environment"
python -m venv "$VENV"
. "$VENV/bin/activate"
pip install --upgrade pip

CHECK='import nh3, lxml.etree, cryptography, regex, tornado, netifaces, greenlet; assert "<b>ok</b>" in nh3.clean("<b>ok</b><script>x</script>")'
FAST_OK=0

if [ "$PYV" = "3.14" ] && [ -z "$CW_FORCE_COMPILE" ]; then
  echo "==> Installing prebuilt wheels"
  WH_DIR="$(mktemp -d)"
  if curl -fL -o "$WH_DIR/$WH_NAME" "$WH_URL" \
     && echo "$WH_SHA256  $WH_DIR/$WH_NAME" | sha256sum -c - \
     && tar -xzf "$WH_DIR/$WH_NAME" -C "$WH_DIR" \
     && pip install --find-links "$WH_DIR" \
          --only-binary=lxml,cryptography,nh3,regex,netifaces-plus,tornado,greenlet,markupsafe,cffi,charset-normalizer \
          -c "$INSTALLER_DIR/constraints.txt" -r "$DIR/requirements.txt" tzdata \
     && python -c "$CHECK"; then
    FAST_OK=1
  fi
  rm -rf "$WH_DIR"
fi

if [ "$FAST_OK" != 1 ]; then
  echo "==> Prebuilt wheels not usable here, compiling from source (30+ minutes, keep the screen on)"
  termux-wake-lock || true
  pkg install -y rust binutils clang make pkg-config
  export ANDROID_API_LEVEL="$(getprop ro.build.version.sdk)"
  RUSTFLAGS="-C link-arg=-L$PREFIX/lib -C link-arg=-lpython$PYV" \
    pip install --no-deps --no-binary nh3 --no-cache-dir "nh3==0.3.8"
  pip install -c "$INSTALLER_DIR/constraints.txt" -r "$DIR/requirements.txt" tzdata
  python -c "$CHECK" || { echo "Dependency check failed."; exit 1; }
fi

echo "==> Creating start script"
mkdir -p "$DATA"
cat > "$HOME/calibre-web-start.sh" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
mkdir -p "$DATA"
export CALIBRE_DBPATH="$DATA"
. "$VENV/bin/activate"
cd "$DIR"
exec python cps.py
EOF
chmod +x "$HOME/calibre-web-start.sh"

echo
echo "Done. Start with:  ~/calibre-web-start.sh"
echo "Then open http://localhost:8083  (first login: admin / admin123, change it right away)"
