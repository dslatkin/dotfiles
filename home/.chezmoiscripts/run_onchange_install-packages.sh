#!/bin/bash

set -euo pipefail

readonly global_formulae=(
    mise
    shellcheck
    starship
)

readonly mac_only_formulae=(
    ffmpeg
    restic
    yt-dlp
)

readonly mac_only_casks=(
    docker/tap/sbx
)

echo "💬 Updating Homebrew package index"
brew update

formulae=("${global_formulae[@]}")
if [[ "${DOTFILES_IS_MAC:-}" == "true" ]]; then
    formulae+=("${mac_only_formulae[@]}")
fi
readonly formulae
for formula in "${formulae[@]}"; do
    echo "💬 Installing Homebrew formula $formula"
    brew install --quiet --yes --formula "$formula"
done

if [[ "${DOTFILES_IS_MAC:-}" == "true" ]]; then
    for cask in "${mac_only_casks[@]}"; do
        echo "💬 Installing Homebrew cask $cask"
        brew install --quiet --yes --cask "$cask"
    done
fi

list_unmanaged() {
    local installed=$1
    shift

    local unmanaged
    # `grep` exits 1 when everything is managed
    unmanaged=$(grep --invert-match --line-regexp --fixed-strings \
        --file=<(printf '%s\n' "$@") <<<"$installed" || true)
    echo "${unmanaged:-(none)}"
}

echo "💬 Listing non-dotfile-managed Homebrew formulae"
installed_formulae=$(brew list -1 --formula --full-name --installed-on-request)
list_unmanaged "$installed_formulae" "${formulae[@]}"

echo "💬 Listing non-dotfile-managed Homebrew casks"
installed_casks=$(brew list -1 --cask --full-name)
list_unmanaged "$installed_casks" "${mac_only_casks[@]}"

echo "✅ Packages installed"
