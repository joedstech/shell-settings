#!/usr/bin/env sh
# Install zsh, oh-my-zsh (theme: gnzh), zsh-autosuggestions, and autojump. See README for curl command.
set -e

OMZ_URL="${OMZ_URL:-https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh}"
OMZ_DIR="${ZSH:-$HOME/.oh-my-zsh}"
AUTOSUGGESTIONS_DIR="$OMZ_DIR/custom/plugins/zsh-autosuggestions"

# --- Install zsh (use sudo if available) ---
install_zsh() {
  if command -v zsh >/dev/null 2>&1; then
    echo "zsh is already installed: $(zsh --version)"
    return 0
  fi
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update -qq
    sudo apt-get install -y zsh
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y zsh
  elif command -v yum >/dev/null 2>&1; then
    sudo yum install -y zsh
  elif command -v brew >/dev/null 2>&1; then
    brew install zsh
  else
    echo "Could not detect package manager (apt-get, dnf, yum, brew). Install zsh manually."
    exit 1
  fi
}

# --- Install oh-my-zsh (non-interactive) ---
install_ohmyzsh() {
  if [ -d "$OMZ_DIR" ]; then
    echo "oh-my-zsh already installed at $OMZ_DIR"
    return 0
  fi
  echo "Installing oh-my-zsh..."
  RUNZSH=no CHSH=no sh -c "$(curl -fsSL "$OMZ_URL")"
}

# --- Set theme to gnzh ---
set_theme() {
  local zshrc="$HOME/.zshrc"
  if [ ! -f "$zshrc" ]; then
    echo "No .zshrc found; oh-my-zsh may not have created it."
    return 1
  fi
  if grep -q '^ZSH_THEME=' "$zshrc"; then
    sed -i.bak 's/^ZSH_THEME=.*/ZSH_THEME="gnzh"/' "$zshrc" 2>/dev/null || \
      sed -i '' 's/^ZSH_THEME=.*/ZSH_THEME="gnzh"/' "$zshrc"
  else
    # Prepend ZSH_THEME after first line
    { echo 'ZSH_THEME="gnzh"'; cat "$zshrc"; } > "$zshrc.tmp" && mv "$zshrc.tmp" "$zshrc"
  fi
  echo "Theme set to gnzh."
}

# --- Install zsh-autosuggestions plugin ---
install_zsh_autosuggestions() {
  if [ -d "$AUTOSUGGESTIONS_DIR" ]; then
    echo "zsh-autosuggestions already installed."
    return 0
  fi
  mkdir -p "$OMZ_DIR/custom/plugins"
  git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$AUTOSUGGESTIONS_DIR"
  echo "zsh-autosuggestions installed."
}

# --- Install autojump (binary) and enable plugin ---
install_autojump() {
  if command -v autojump >/dev/null 2>&1 || command -v j >/dev/null 2>&1; then
    echo "autojump already available."
  else
    if command -v apt-get >/dev/null 2>&1; then
      sudo apt-get install -y autojump
    elif command -v dnf >/dev/null 2>&1; then
      sudo dnf install -y autojump
    elif command -v yum >/dev/null 2>&1; then
      sudo yum install -y autojump
    elif command -v brew >/dev/null 2>&1; then
      brew install autojump
    else
      echo "Could not install autojump via package manager. Add the plugin manually if you install autojump later."
    fi
  fi
}

# --- Add plugins to .zshrc (zsh-autosuggestions and autojump) ---
enable_plugins() {
  local zshrc="$HOME/.zshrc"
  if [ ! -f "$zshrc" ]; then return 1; fi

  if grep -q 'zsh-autosuggestions' "$zshrc" && grep -q 'autojump' "$zshrc"; then
    echo "Plugins already configured."
    return 0
  fi
  if grep -q '^plugins=' "$zshrc"; then
    # Replace plugins= line with our list (git is default, add the two we install)
    sed -i.bak 's/^plugins=(.*)/plugins=(git zsh-autosuggestions autojump)/' "$zshrc" 2>/dev/null || \
      sed -i '' 's/^plugins=(.*)/plugins=(git zsh-autosuggestions autojump)/' "$zshrc"
  else
    echo 'plugins=(git zsh-autosuggestions autojump)' >> "$zshrc"
  fi
  echo "Plugins enabled: zsh-autosuggestions, autojump."
}

# --- main ---
main() {
  echo "=== Installing zsh ==="
  install_zsh

  echo "=== Installing oh-my-zsh ==="
  install_ohmyzsh

  echo "=== Setting theme to gnzh ==="
  set_theme

  echo "=== Installing zsh-autosuggestions ==="
  install_zsh_autosuggestions

  echo "=== Installing autojump ==="
  install_autojump

  echo "=== Enabling plugins ==="
  enable_plugins

  echo ""
  echo "Done. Start zsh with: zsh"
  echo "To make zsh your default shell: chsh -s \$(which zsh)"
}

main "$@"
