#!/usr/bin/env bash

set -e

echo "🚀 Iniciando post-install (WSL-safe)..."

# -------------------------------
# 🔹 Detectar WSL
# -------------------------------
IS_WSL=false
if grep -qi microsoft /proc/version; then
  IS_WSL=true
  echo "🪟 Ambiente WSL detectado"
fi

# -------------------------------
# 🔹 Atualização
# -------------------------------
echo "🔄 Atualizando sistema..."
sudo apt update && sudo apt upgrade -y

# -------------------------------
# 🔹 Base + dependências críticas
# -------------------------------
echo "📦 Instalando base..."
sudo apt install -y \
  build-essential \
  software-properties-common \
  apt-transport-https \
  ca-certificates \
  gnupg \
  lsb-release \
  unzip \
  zip \
  tar \
  wget \
  curl \
  git \
  make \
  gcc \
  pkg-config \
  libssl-dev \
  zsh \
  jq \
  fzf \
  ripgrep \
  htop \
  tree \
  ncdu \
  tmux \
  neovim \
  xclip \
  python3 \
  python3-pip

# -------------------------------
# 🔹 Zsh + Oh My Zsh
# -------------------------------
echo "💻 Instalando Oh My Zsh..."
RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

echo "📄 Copiando .zshrc..."
cp .zshrc ~/.zshrc

echo "🔁 Definindo Zsh como padrão..."
chsh -s $(which zsh)

# -------------------------------
# 🔹 mise (gerenciador principal)
# -------------------------------
echo "🛠 Instalando mise..."
curl https://mise.run | sh

# Persistir PATH
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
export PATH="$HOME/.local/bin:$PATH"

# -------------------------------
# 🔹 Linguagens via mise
# -------------------------------
echo "🟢 Node.js 22.15.0..."
mise use -g node@22.15.0

echo "🧶 Yarn 4.9.1..."
corepack enable
corepack prepare yarn@4.9.1 --activate

echo "🐹 Go..."
mise use -g go@latest

# -------------------------------
# 🔹 Java
# -------------------------------
echo "☕ Instalando Java..."
sudo apt install -y openjdk-21-jdk

# -------------------------------
# 🔹 SDK Managers adicionais
# -------------------------------
echo "📦 rbenv..."
git clone https://github.com/rbenv/rbenv.git ~/.rbenv || true
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build || true

echo "📦 jenv..."
git clone https://github.com/jenv/jenv.git ~/.jenv || true

echo "📦 nodeenv (user install)..."
pip3 install --user nodeenv || true

echo "📦 GVM..."
bash < <(curl -sSL https://raw.githubusercontent.com/moovweb/gvm/master/binscripts/gvm-installer) || true

# -------------------------------
# 🔹 Docker (WSL-safe)
# -------------------------------
if [ "$IS_WSL" = true ]; then
  echo "⚠️ Docker pulado (use Docker Desktop com integração WSL)"
else
  echo "🐳 Instalando Docker..."
  sudo install -m 0755 -d /etc/apt/keyrings

  curl -fsSL https://download.docker.com/linux/debian/gpg | \
    sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

  echo \
    "deb [arch=$(dpkg --print-architecture) \
    signed-by=/etc/apt/keyrings/docker.gpg] \
    https://download.docker.com/linux/debian \
    $(lsb_release -cs) stable" | \
    sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

  sudo apt update
  sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

  sudo usermod -aG docker $USER
fi

# -------------------------------
# 🔹 VSCode
# -------------------------------
echo "🧠 Instalando VSCode..."
wget -qO- https://packages.microsoft.com/keys/microsoft.asc | gpg --dearmor > microsoft.gpg

sudo install -o root -g root -m 644 microsoft.gpg /etc/apt/keyrings/
rm microsoft.gpg

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/microsoft.gpg] \
https://packages.microsoft.com/repos/code stable main" | \
sudo tee /etc/apt/sources.list.d/vscode.list

sudo apt update
sudo apt install -y code

# -------------------------------
# 🔹 Cursor (opcional no WSL)
# -------------------------------
if [ "$IS_WSL" = true ]; then
  echo "⚠️ Cursor pode não funcionar sem WSLg"
fi

echo "🤖 Instalando Cursor..."
curl -L https://cursor.sh/install | bash || true

# -------------------------------
# 🔹 Finalização
# -------------------------------
echo "✅ Finalizado!"

echo ""
echo "📌 Próximos passos:"
echo "- Reinicie o terminal OU rode: source ~/.zshrc"
echo "- No WSL: instale Docker Desktop no Windows"
echo "- Rode: docker context use default (se necessário)"
echo ""
