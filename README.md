# danny's dotfiles

To install, follow the instructions below for your platform.

> [!TIP]
> It's always a good practice to inspect any script you download before running.

## macOS

These steps are optimized for a local user running without admin privileges.

First download the following packages:

- [Brew, using the `.pkg` file](https://github.com/Homebrew/brew/releases/latest)
- [Ghostty, using the `.dmg` file](https://ghostty.org/download)

Then run the following:

```sh
curl \
    --fail \
    --silent \
    --show-error \
    --location \
    https://github.com/dslatkin/dotfiles/raw/refs/heads/main/install-mac.sh \
    | bash
```

## Linux

Run the following:

```sh
curl \
    --fail \
    --silent \
    --show-error \
    --location \
    https://github.com/dslatkin/dotfiles/raw/refs/heads/main/install-linux.sh \
    | bash
```

## Dev containers

For dev containers, add the following to your user settings:

```jsonc
{
    "dotfiles.repository": "dslatkin/dotfiles",
    "dotfiles.targetPath": "~/.dotfiles/vscode",
    "dotfiles.installCommand": "install-linux.sh",

    // Sync dotfiles settings across machines (by default, they don't)
    "settingsSync.ignoredSettings": [
        "-dotfiles.repository",
        "-dotfiles.targetPath",
        "-dotfiles.installCommand",
    ],
}
```

## Nerd fonts

To get Fira Code with Nerd Font glyphs working with VS Code:

```jsonc
{
    "editor.fontFamily": "'FiraCode Nerd Font', Consolas, 'Courier New', monospace",
    "editor.fontLigatures": "'ss02'", // use variants <= and >=
    "terminal.integrated.fontFamily": "'FiraCode Nerd Font', Consolas, 'Courier New', monospace",
}
```
