# Segundo cérebro by NASCO: instala o que falta e atualiza o que já existe (Mac)
# Roda com: curl -fsSL <endereço>/instalar-tudo-mac.sh | bash

echo ">> Digite a senha do Mac (ela não aparece enquanto digita) e aperte Enter"
sudo -v

# 1. Homebrew (o instalador de programas do Mac)
if ! command -v brew >/dev/null 2>&1; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
fi
if ! command -v brew >/dev/null 2>&1; then
  echo ">> Instalando o Homebrew..."
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$("$b" shellenv)"; done
  grep -q 'brew shellenv' ~/.zprofile 2>/dev/null || echo "eval \"\$($(command -v brew) shellenv)\"" >> ~/.zprofile
fi
brew update

# 2. Git e Python: instala ou atualiza
for f in git python; do
  if brew list "$f" >/dev/null 2>&1; then echo ">> Atualizando $f"; brew upgrade "$f"
  else echo ">> Instalando $f"; brew install "$f"; fi
done

# 3. VSCode e Obsidian: instala se não tiver (os dois se atualizam sozinhos depois)
instalar_app() {
  if brew list --cask "$1" >/dev/null 2>&1; then echo ">> Atualizando $2"; brew upgrade --cask "$1"
  elif [ -d "/Applications/$2.app" ]; then echo ">> $2 já instalado (ele se atualiza sozinho)"
  else echo ">> Instalando $2"; brew install --cask "$1"; fi
}
instalar_app visual-studio-code "Visual Studio Code"
instalar_app obsidian "Obsidian"

# 4. Extensão do Claude Code no VSCode: instala ou atualiza
CODE="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
"$CODE" --install-extension anthropic.claude-code --force

# 5. Conferência final
echo ""; echo "===== CONFERÊNCIA ====="
command -v git >/dev/null && echo "✅ Git $(git --version | awk '{print $3}')" || echo "❌ Git"
command -v python3 >/dev/null && echo "✅ $(python3 --version)" || echo "❌ Python"
[ -d "/Applications/Visual Studio Code.app" ] && echo "✅ VSCode $("$CODE" --version | head -1)" || echo "❌ VSCode"
[ -d "/Applications/Obsidian.app" ] && echo "✅ Obsidian" || echo "❌ Obsidian"
"$CODE" --list-extensions 2>/dev/null | grep -qi anthropic.claude-code && echo "✅ Extensão Claude Code" || echo "❌ Extensão Claude Code"
echo "Tudo ✅? Feche o Terminal e siga para o próximo passo do manual."
