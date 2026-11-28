#!/usr/bin/env bash
set -euo pipefail # Better error handling

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------- OS & Path Detection ----------
PLATFORM="unknown"
case "$(uname -s)" in
    Darwin) PLATFORM="mac";   TEXMF_HOME="$HOME/Library/texmf" ;;
    Linux)  PLATFORM="linux"; TEXMF_HOME="$HOME/texmf" ;;
esac

# Dynamically find Pandoc's preferred data directory
if command -v pandoc >/dev/null 2>&1; then
    # Extracts the directory path from the 'User data directory' line
    PANDOC_DATA_DIR=$(pandoc --version | grep "User data directory" | awk -F': ' '{print $2}' | xargs)
else
    # Fallback to XDG standard if pandoc isn't installed yet
    PANDOC_DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/pandoc"
fi

# ---------- Helpers ----------
success() { echo -e "\033[32m[OK]\033[0m $1"; }
info() { echo -e "\033[34m[INFO]\033[0m $1"; }

link() {
    local src="$1"
    local dest="$2"
    mkdir -p "$(dirname "$dest")"

    if [ -L "$dest" ]; then
        if [ "$(readlink "$dest")" == "$src" ]; then
            return # Already linked correctly
        fi
        rm "$dest" # Replace old/broken symlink
    elif [ -e "$dest" ]; then
        info "Backing up existing $dest to ${dest}.bak"
        mv "$dest" "${dest}.bak"
    fi

    ln -s "$src" "$dest"
    success "Linked $dest → $src"
}

# ----------- Link Configs ----------
info "Installing standard configs..."
configs=(
    "root_config/zshrc:.zshrc"
    "root_config/bashrc:.bashrc"
    "root_config/shell_common:.shell_common"
    "root_config/vimrc:.vimrc"
    "root_config/tmuxconf:.tmux.conf"
    "root_config/gitconfig:.gitconfig"
    "root_config/gitignore:.gitignore"
    "root_config/latexmkrc:.latexmkrc"
)

for entry in "${configs[@]}"; do
    IFS=":" read -r src_rel dest_rel <<< "$entry"
    link "$DOTFILES_DIR/$src_rel" "$HOME/$dest_rel"
done

# ----------- Neovim Binary Setup ----------
info "Checking for Neovim..."

NVIM_BIN=""
for candidate in "$HOME"/opt/nvim-linux-*/bin/nvim /opt/nvim-linux-*/bin/nvim; do
    if [[ -x "$candidate" ]]; then
        NVIM_BIN="$candidate"
        break
    fi
done

if [[ -n "$NVIM_BIN" ]]; then
    info "Found Neovim: $NVIM_BIN"
    link "$NVIM_BIN" "$HOME/.local/bin/nvim"
else
    info "No nvim binary found in ~/opt or /opt. Skipping Neovim binary setup."
fi

# ----------- Tree-sitter CLI Setup ----------
info "Checking for tree-sitter CLI..."
if command -v tree-sitter >/dev/null 2>&1; then
    success "tree-sitter CLI already installed ($(tree-sitter --version 2>/dev/null || echo 'found'))"
else
    if [ "$PLATFORM" = "mac" ] && command -v brew >/dev/null 2>&1; then
        info "Installing tree-sitter via Homebrew..."
        brew install tree-sitter && success "Installed tree-sitter CLI"
    elif [ "$PLATFORM" = "linux" ]; then
        if command -v apt-get >/dev/null 2>&1; then
            info "Installing tree-sitter-cli via apt..."
            sudo apt-get update && sudo apt-get install -y tree-sitter-cli && success "Installed tree-sitter CLI"
        elif command -v pacman >/dev/null 2>&1; then
            info "Installing tree-sitter-cli via pacman..."
            sudo pacman -S --noconfirm tree-sitter-cli && success "Installed tree-sitter CLI"
        elif command -v dnf >/dev/null 2>&1; then
            info "Installing tree-sitter-cli via dnf..."
            sudo dnf install -y tree-sitter-cli && success "Installed tree-sitter CLI"
        elif command -v npm >/dev/null 2>&1; then
            info "Installing tree-sitter-cli via npm..."
            npm install -g tree-sitter-cli && success "Installed tree-sitter CLI"
        elif command -v cargo >/dev/null 2>&1; then
            info "Installing tree-sitter-cli via cargo..."
            cargo install tree-sitter-cli && success "Installed tree-sitter CLI"
        else
            info "No supported package manager found. Please install tree-sitter-cli manually."
        fi
    else
        info "Unsupported platform or missing package manager. Please install tree-sitter-cli manually."
    fi
fi

# ----------- Pandoc Setup ----------
info "Configuring Pandoc at $PANDOC_DATA_DIR"
# Link the whole directory to maintain /templates, /filters, and /defaults structure
link "$DOTFILES_DIR/pandoc" "$PANDOC_DATA_DIR"

# ----------- LaTeX Setup ----------
if [ "$PLATFORM" != "unknown" ]; then
    info "Configuring LaTeX ($PLATFORM)..."
    link "$DOTFILES_DIR/tex" "$TEXMF_HOME/tex"
fi

success "Installation complete ✅"
