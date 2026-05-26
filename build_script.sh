#!/usr/bin/env bash

echo "Installing Depot Tools" 

echo "Cloning Repo"
git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git

export PATH="$PWD/depot_tools:$PATH"

mkdir chromium && cd chromium

pwd

fetch --nohooks --no-history chromium

echo "Updating config file"

cat > .gclient << 'EOF'
solutions = [
  {
    "name": "src",
    "url": "https://chromium.googlesource.com/chromium/src.git",
    "managed": False,
    "custom_deps": {},
    "custom_vars": {
      "checkout_pgo_profiles": True,
    },
  },
]
target_os = ["android"]
EOF

cd src

pwd

./build/install-build-deps.sh --android

gclient runhooks

gclient sync

echo "Adding wolvic-chromium as new git-remote" 

git remote add wolvic-chromium https://github.com/Igalia/wolvic-chromium
git fetch --depth=1 wolvic-chromium

git switch wolvic

echo "Building Chromium"

echo "Running Kwinject with the build command"

gclient sync --force --noprehooks
gclient sync -D
gn gen out/Default
gn gen out/Default --args='target_os="android" target_cpu="arm64" is_debug=false'
python3 tools/grit/grit.py -i content/shell/shell_resources.grd build -o out/Default/gen/content/shell -D _chromium -E "root_gen_dir=out/Default/gen"

kwinject autoninja -C out/Default content_aar ui_aar