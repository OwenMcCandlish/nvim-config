#!/usr/bin/bash

# Install nvim
mkdir -p ~/.local/bin
# curl -sLo ~/.local/bin/nvim https://github.com/neovim/neovim-releases/releases/latest/download/nvim-linux-x86_64.appimage
curl -sLo ~/.local/bin/nvim https://github.com/neovim/neovim-releases/releases/download/v0.11.7/nvim-linux-x86_64.appimage
chmod u+x ~/.local/bin/nvim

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

# Configure PATH
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
fi
source ~/.bashrc
