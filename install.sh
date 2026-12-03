#!/usr/bin/bash

# The maintained nvim-treesitter branch requires tree-sitter-cli 0.26.1+.
TREE_SITTER_MIN_VERSION="0.26.1"
TREE_SITTER_VERSION="$(tree-sitter --version 2>/dev/null | awk '{ print $2 }')"
if [[ -z "$TREE_SITTER_VERSION" ]] \
    || [[ "$(printf '%s\n' "$TREE_SITTER_MIN_VERSION" "$TREE_SITTER_VERSION" | sort -V | head -n 1)" != "$TREE_SITTER_MIN_VERSION" ]]; then
    echo "tree-sitter-cli ${TREE_SITTER_MIN_VERSION} or newer is required." >&2
    echo "On CachyOS/Arch, install it with: sudo pacman -S tree-sitter-cli" >&2
    exit 1
fi

# Install nvim from the tarball so the executable does not depend on FUSE.
NVIM_VERSION="0.12.5"
NVIM_ARCHIVE="/tmp/nvim-linux-x86_64-${NVIM_VERSION}.tar.gz"
NVIM_INSTALL_DIR="$HOME/.local/lib/nvim-${NVIM_VERSION}"

mkdir -p "$HOME/.local/bin" "$NVIM_INSTALL_DIR"
curl -fsSLo "$NVIM_ARCHIVE" \
    "https://github.com/neovim/neovim-releases/releases/download/v${NVIM_VERSION}/nvim-linux-x86_64.tar.gz"
tar -xzf "$NVIM_ARCHIVE" -C "$NVIM_INSTALL_DIR" --strip-components=1
ln -sfn "$NVIM_INSTALL_DIR/bin/nvim" "$HOME/.local/bin/nvim"
rm -f "$NVIM_ARCHIVE"

# Check internet connectivity
_has_internet() {
    curl -s --max-time 5 https://github.com > /dev/null 2>&1
}

# Install lazygit
if _has_internet; then
    echo "Downloading latest lazygit from GitHub..."
    LAZYGIT_VERSION=$(curl -sI "https://github.com/jesseduffield/lazygit/releases/latest" \
        | grep -i '^location:' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
    if [[ -n "$LAZYGIT_VERSION" ]] \
        && curl -fsSLo /tmp/lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz" \
        && tar xf /tmp/lazygit.tar.gz -C /tmp lazygit; then
        mv /tmp/lazygit ~/.local/bin/
        rm -f /tmp/lazygit.tar.gz
    else
        echo "Download failed, installing lazygit from archive..."
        rm -f /tmp/lazygit.tar.gz
        tar xf archive/lazygit_0.60.0_linux_x86_64.tar.gz lazygit
        mv lazygit ~/.local/bin/
    fi
else
    echo "No internet, installing lazygit from archive..."
    tar xf archive/lazygit_0.60.0_linux_x86_64.tar.gz lazygit
    mv lazygit ~/.local/bin/
fi

# Install tuicr into the same user-local bin directory as nvim and lazygit.
if _has_internet; then
    TUICR_INSTALL_SCRIPT="$(mktemp)"
    if curl -fsSL https://tuicr.dev/install.sh -o "$TUICR_INSTALL_SCRIPT" \
        && TUICR_INSTALL_DIR="$HOME/.local/bin" TUICR_INSTALL_YES=1 sh "$TUICR_INSTALL_SCRIPT"; then
        rm -f "$TUICR_INSTALL_SCRIPT"
    else
        rm -f "$TUICR_INSTALL_SCRIPT"
        echo "Failed to install tuicr." >&2
        exit 1
    fi
else
    echo "No internet, skipping tuicr installation."
fi

# Install ripgrep
if _has_internet; then
    echo "Downloading latest ripgrep from GitHub..."
    RG_VERSION=$(curl -sI "https://github.com/BurntSushi/ripgrep/releases/latest" \
        | grep -i '^location:' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
    if [[ -n "$RG_VERSION" ]] \
        && curl -fsSLo /tmp/ripgrep.tar.gz "https://github.com/BurntSushi/ripgrep/releases/latest/download/ripgrep-${RG_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
        && tar xf /tmp/ripgrep.tar.gz -C /tmp "ripgrep-${RG_VERSION}-x86_64-unknown-linux-musl/rg" --strip-components=1; then
        mv /tmp/rg ~/.local/bin/
        rm -f /tmp/ripgrep.tar.gz
    else
        echo "Download failed, installing ripgrep from archive..."
        rm -f /tmp/ripgrep.tar.gz
        tar xf ./archive/ripgrep-15.1.0-x86_64-unknown-linux-musl.tar.gz
        mv ripgrep-15.1.0-x86_64-unknown-linux-musl/rg ~/.local/bin/
        rm -rf ripgrep-15.1.0-x86_64-unknown-linux-musl
    fi
else
    echo "No internet, installing ripgrep from archive..."
    tar xf ./archive/ripgrep-15.1.0-x86_64-unknown-linux-musl.tar.gz
    mv ripgrep-15.1.0-x86_64-unknown-linux-musl/rg ~/.local/bin/
    rm -rf ripgrep-15.1.0-x86_64-unknown-linux-musl
fi

# Install fd from the official static Linux release.
if _has_internet; then
    echo "Downloading latest fd from GitHub..."
    FD_VERSION=$(curl -fsSI "https://github.com/sharkdp/fd/releases/latest" \
        | grep -i '^location:' | grep -oE '[0-9]+\.[0-9]+\.[0-9]+')
    FD_TEMP="$(mktemp -d)"
    if [[ -n "$FD_VERSION" ]] \
        && curl -fsSLo "$FD_TEMP/fd.tar.gz" \
            "https://github.com/sharkdp/fd/releases/download/v${FD_VERSION}/fd-v${FD_VERSION}-x86_64-unknown-linux-musl.tar.gz" \
        && tar -xzf "$FD_TEMP/fd.tar.gz" -C "$FD_TEMP" --strip-components=1 \
            "fd-v${FD_VERSION}-x86_64-unknown-linux-musl/fd" \
        && install -m 755 "$FD_TEMP/fd" "$HOME/.local/bin/fd"; then
        rm -rf "$FD_TEMP"
    else
        rm -rf "$FD_TEMP"
        echo "Failed to install fd." >&2
        exit 1
    fi
else
    echo "No internet, skipping fd installation."
fi

# Configure PATH
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
fi
source ~/.bashrc
