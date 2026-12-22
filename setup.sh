#!/bin/bash
# One-time setup. Create the Sikarugir wrapper named CARLA first (see README.md). Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"; here="$PWD"
C="${WRAPPER:-$HOME/Applications/Sikarugir/CARLA.app}/Contents"; D="$C/SharedSupport/prefix/drive_c"
URL="https://carla-releases.s3.us-east-005.backblazeb2.com/Windows/CARLA_0.9.16.zip"; SIZE=7812252810
die() { echo "ERROR: $*" >&2; exit 1; }

[ "$(uname -sm)" = "Darwin arm64" ] || die "this is for Apple Silicon Macs"
[ -d "$D" ] || die "no wrapper at ${C%/Contents}. Create it in Sikarugir Creator first (see README.md)."
python3 -m pip --version >/dev/null 2>&1 || die "python3 with pip is needed (brew install python)"
pgrep -f '^C:.carla.*CarlaUE4-Win64-Shipping' >/dev/null && die "CARLA is running. Run ./stop-carla.sh first."

echo "1/4 CARLA 0.9.16"
if [ ! -f carla/CarlaUE4.exe ]; then
  command -v aria2c >/dev/null || die "aria2 is needed (brew install aria2)"
  mkdir -p download
  aria2c -x16 -s16 -k4M -c -d download -o CARLA_0.9.16.zip "$URL"
  [ "$(stat -f%z download/CARLA_0.9.16.zip)" = "$SIZE" ] || die "download is incomplete, run setup.sh again"
  rm -rf carla.partial; unzip -q download/CARLA_0.9.16.zip -d carla.partial; mv carla.partial carla
fi

echo "2/4 Default map: Town02 (the stock Town10HD needs over 10 GB of memory)"
ini=carla/CarlaUE4/Config/DefaultEngine.ini
[ -f "$ini.orig" ] || cp "$ini" "$ini.orig"
sed -i '' -E 's#^(GameDefaultMap|ServerDefaultMap|TransitionMap|EditorStartupMap)=.*#\1=/Game/Carla/Maps/Town02_Opt.Town02_Opt#' "$ini"

echo "3/4 Windows Python 3.12 + carla"
if [ ! -f "$D/Python312/python.exe" ]; then
  mkdir -p download; py=download/python-3.12.10.nupkg
  sha=0eb85c2dfccccf1b17352de4c397f69194035b7d37149eacc16f1147d93de3b8
  good() { [ -f "$py" ] && [ "$(shasum -a 256 "$py" | cut -d' ' -f1)" = "$sha" ]; }
  for u in https://api.nuget.org/v3-flatcontainer/python/3.12.10/python.3.12.10.nupkg \
           https://globalcdn.nuget.org/packages/python.3.12.10.nupkg https://www.nuget.org/api/v2/package/python/3.12.10; do
    good && break
    curl -fsSL --connect-timeout 15 --speed-limit 5000 --speed-time 20 -o "$py" "$u" || echo "  download failed, trying another source"
  done
  good || die "could not download Python, run setup.sh again"
  t="$(mktemp -d)"; unzip -q "$py" -d "$t"; cp -R "$t/tools" "$D/Python312"; rm -rf "$t"
fi
SP="$D/Python312/Lib/site-packages"
if [ ! -d "$SP/carla" ] || [ ! -d "$SP/shapely" ]; then
  python3 -m pip install -q --disable-pip-version-check --upgrade --platform win_amd64 --python-version 3.12 \
    --implementation cp --only-binary=:all: --target "$SP" \
    carla/PythonAPI/carla/dist/carla-0.9.16-cp312-cp312-win_amd64.whl numpy pygame shapely networkx
fi

echo "4/4 Wrapper settings"
ln -sfn "$here/carla" "$D/carla"
p="$C/Info.plist"
plutil -replace "Program Name and Path" -string "/carla/CarlaUE4/Binaries/Win64/CarlaUE4-Win64-Shipping.exe" "$p"
plutil -replace "Program Flags" -string "CarlaUE4 -noraytracing -quality-level=Low -windowed -ResX=640 -ResY=480 -nosound" "$p"
plutil -replace D3DMETAL -integer 1 "$p"   # DXMT has no DirectX 12, and cameras hang on its DirectX 11
plutil -replace DXVK -integer 0 "$p"
plutil -replace WINEDEBUG -string "-all" "$p"
e="$D/users/Sikarugir/AppData/Local/CarlaUE4/Saved/Config/WindowsNoEditor/Engine.ini"; mkdir -p "$(dirname "$e")"
grep -qs "r.Streaming.PoolSize" "$e" || printf '\n[SystemSettings]\nt.MaxFPS=30\nr.Streaming.PoolSize=600\nr.Streaming.LimitPoolSizeToVRAM=1\nr.Streaming.MaxTempMemoryAllowed=50\n' >> "$e"
echo "Done. Try ./play.sh or ./autodrive.sh"
