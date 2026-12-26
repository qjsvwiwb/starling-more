#!/usr/bin/env bash
set -eu

git init source
cd source
git remote add origin https://github.com/starling-client/starling.git
git fetch --depth 1 origin 1541394ca139a7309c1532af067bee869622fb90
git checkout FETCH_HEAD
git apply ../starling-more.patch
sed -i 's/let nav_step = 44.0;/let nav_step: f32 = 44.0;/' crates/horizon-client/src/ha_launcher/launcher_pages.rs

yes | "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --install \
  "build-tools;35.0.0" "platforms;android-36" "ndk;28.2.13676358" > /dev/null

bash tools/ci/rustup_install.sh --profile minimal --component rust-src --target aarch64-linux-android
cargo install cargo-ndk --version 3.5.4 --locked

export RUSTFLAGS='-C prefer-dynamic'
export ABI=arm64-v8a
export PROFILE=quick
export VARIANT=--preview
export HORIZON_ANDROID_KEY_ALIAS=horizon-debug

python3 tools/android_native_sdk.py prepare
python packaging/android/build_apk.py --abi "$ABI" --profile "$PROFILE" $VARIANT
