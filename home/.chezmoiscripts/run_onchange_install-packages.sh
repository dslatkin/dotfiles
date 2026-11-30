#!/bin/bash

set -euo pipefail


readonly global_formulas=(
    mise
    shellcheck
    starship
)

readonly mac_only_formulas=(
    ffmpeg
    yt-dlp
)


echo "💬 Listing currently installed Homebrew packages"
brew list --installed-on-request

echo "💬 Updating Homebrew package index"
brew update

formulas=("${global_formulas[@]}")
if [[ "${DOTFILES_IS_MAC:-}" == "true" ]]; then
    formulas+=("${mac_only_formulas[@]}")
fi
readonly formulas
for formula in "${formulas[@]}"; do
    echo "💬 Installing Homebrew package $formula"
    brew install --quiet --formula "$formula"
done

echo "💬 Listing installed Homebrew packages"
brew list --installed-on-request

echo "✅ Packages installed"
