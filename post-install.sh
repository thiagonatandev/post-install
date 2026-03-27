#!/usr/bin/env bash

set -e

echo "🚀 Iniciando post-install..."

# -------------------------------
# 🔹 Atualização do sistema
# -------------------------------
echo "🔄 Atualizando sistema..."
sudo apt update && sudo apt upgrade -y

# -------------------------------
# 🔹 Pacotes essenciais (base)
# -------------------------------
echo "📦 Instalando pacotes base..."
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
  ripgrep

# -------------------------------
# 🔹 Oh My Zsh
# -------------------------------
echo "💻 Instalando Oh My Zsh..."
RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# Copiar .zshrc do repo
echo "📄 Copiando .zshrc..."
cp .zshrc ~/.zshrc

# -------------------------------
# 🔹 Docker
# -------------------------------
echo "🐳 Instalando Docker..."
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo usermod -aG docker $USER

# -------------------------------
# 🔹 mise (gerenciador universal)
# -------------------------------
echo "🛠 Instalando mise..."
curl https://mise.run | sh

export PATH="$HOME/.local/bin:$PATH"

# -------------------------------
# 🔹 Node.js (via mise)
# -------------------------------
echo "🟢 Instalando Node.js 22.15.0..."
mise use -g node@22.15.0

# -------------------------------
# 🔹 Yarn
# -------------------------------
echo "🧶 Instalando Yarn 4.9.1..."
corepack enable
corepack prepare yarn@4.9.1 --activate

# -------------------------------
# 🔹 Golang
# -------------------------------
echo "🐹 Instalando Go..."
mise use -g go@latest

# -------------------------------
# 🔹 Java
# -------------------------------
echo "☕ Instalando Java..."
sudo apt install -y openjdk-21-jdk

# -------------------------------
# 🔹 SDK Managers
# -------------------------------
echo "📦 Instalando rbenv..."
git clone https://github.com/rbenv/rbenv.git ~/.rbenv
git clone https://github.com/rbenv/ruby-build.git ~/.rbenv/plugins/ruby-build

echo "📦 Instalando jenv..."
git clone https://github.com/jenv/jenv.git ~/.jenv

echo "📦 Instalando nodeenv..."
pip3 install nodeenv || true

echo "📦 Instalando GVM (Go Version Manager)..."
bash < <(curl -sSL https://raw.githubusercontent.com/moovweb/gvm/master/binscripts/gvm-installer)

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
# 🔹 Cursor
# -------------------------------
echo "🤖 Instalando Cursor..."
curl -L https://cursor.sh/install | bash

# -------------------------------
# 🔹 Extras importantes
# -------------------------------
echo "🧩 Instalando extras úteis..."
sudo apt install -y \
  htop \
  tree \
  ncdu \
  tmux \
  neovim \
  xclip \
  python3 \
  python3-pip

# -------------------------------
# 🔹 Finalização
# -------------------------------
echo "✅ Finalizado!"

echo "⚠️ IMPORTANTE:"
echo "- Reinicie o terminal ou rode: source ~/.zshrc"
echo "- Faça logout/login para aplicar grupo docker"
echo "- Configure manualmente jenv, rbenv e gvm no .zshrc"
