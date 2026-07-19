#!/bin/sh
set -eu
# Secrets and Environment

ANTIDOTE_DIR="$HOME/.antidote"
if [ ! -d "$ANTIDOTE_DIR" ]; then
    echo "Installing Antidote (Zsh Plugin Manager)..."
    git clone --depth=1 https://github.com/mattmc3/antidote.git "$ANTIDOTE_DIR"
fi

TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
    echo "Installing TPM (Tmux Plugin Manager)..."
    git clone --depth=1 https://github.com/tmux-plugins/tpm.git "$TPM_DIR"
    "$TPM_DIR/bin/install_plugins"
fi

# Setup Secrets from Template
if [ -f "${ZDOTDIR:-$HOME}/.zshrc.d/secrets.zsh.dist" ] && [ ! -f "${ZDOTDIR:-$HOME}/.zshrc.d/secrets.zsh" ]; then
    cp "${ZDOTDIR:-$HOME}/.zshrc.d/secrets.zsh.dist" "${ZDOTDIR:-$HOME}/.zshrc.d/secrets.zsh"
fi

