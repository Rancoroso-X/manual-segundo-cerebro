# Segundo cerebro by NASCO: instala o que falta e atualiza o que ja existe (Windows 10 e 11)
# Cole no PowerShell e aperte Enter. Se o Windows perguntar "Deseja permitir...", clique em Sim.
# Arquivo so com letras sem acento de proposito: o PowerShell antigo embaralha acento baixado da internet.

if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
  Write-Host "[FALTA] Instalador de Aplicativo da Microsoft Store. Instale, feche e cole de novo." -ForegroundColor Red
  Start-Process "ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1"
  return
}
$acordos = @('--accept-package-agreements','--accept-source-agreements','--silent','-e')

function Instalar-Ou-Atualizar($id, $nome, $extra) {
  $tem = winget list --id $id -e --accept-source-agreements 2>$null | Select-String -SimpleMatch $id
  if ($tem) { Write-Host ">> Atualizando $nome" -ForegroundColor Cyan; winget upgrade --id $id @acordos }
  else      { Write-Host ">> Instalando $nome"  -ForegroundColor Cyan; winget install --id $id @acordos @extra }
}

Instalar-Ou-Atualizar 'Git.Git' 'Git' @()
Instalar-Ou-Atualizar 'Python.Python.3.13' 'Python 3' @('--override','/quiet InstallAllUsers=0 PrependPath=1 Include_launcher=1')
Instalar-Ou-Atualizar 'Microsoft.VisualStudioCode' 'VSCode' @()
Instalar-Ou-Atualizar 'Obsidian.Obsidian' 'Obsidian' @()

# Recarrega o PATH nesta janela para enxergar o que acabou de instalar
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')

# Extensao do Claude Code no VSCode: instala ou atualiza
code --install-extension anthropic.claude-code --force

# Conferencia final
Write-Host ""
Write-Host "===== CONFERENCIA =====" -ForegroundColor Yellow
function Conferir($ok, $texto) {
  if ($ok) { Write-Host "[OK]    $texto" -ForegroundColor Green } else { Write-Host "[FALTA] $texto" -ForegroundColor Red }
}
Conferir (Get-Command git -ErrorAction SilentlyContinue) "Git $(git --version 2>$null)"
$py = ((python --version 2>&1) | Out-String).Trim()
Conferir ($py -match 'Python 3') "Python ($py)"
if ($py -notmatch 'Python 3') {
  Write-Host "   Se abriu a Microsoft Store: Configuracoes > Aplicativos > Configuracoes avancadas de aplicativos >" -ForegroundColor Red
  Write-Host "   Aliases de execucao do aplicativo > desligue python.exe e python3.exe. Feche e abra o PowerShell." -ForegroundColor Red
}
Conferir (Get-Command code -ErrorAction SilentlyContinue) "VSCode $((code --version 2>$null) | Select-Object -First 1)"
Conferir ((Test-Path "$env:LOCALAPPDATA\Programs\Obsidian") -or (Test-Path "$env:ProgramFiles\Obsidian")) "Obsidian"
Conferir ((code --list-extensions 2>$null) -match 'anthropic.claude-code') "Extensao Claude Code"
Write-Host "Tudo [OK]? Feche o PowerShell e o VSCode (se estiver aberto) e siga o manual."
