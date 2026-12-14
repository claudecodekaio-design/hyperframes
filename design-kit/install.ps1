# Design kit para Claude Code — versão Windows (PowerShell 5+).
# Uso:  powershell -ExecutionPolicy Bypass -File install.ps1
#       powershell -ExecutionPolicy Bypass -File install.ps1 -ImpeccableHooks
# Seguro para rodar mais de uma vez. Faz backup de ~/.claude/CLAUDE.md antes de editar.
param([switch]$ImpeccableHooks)
$ErrorActionPreference = 'Stop'

$KitDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ClaudeDir = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $HOME '.claude' }

foreach ($c in 'node', 'npx') {
  if (-not (Get-Command $c -ErrorAction SilentlyContinue)) { throw "Falta '$c'. Instale Node.js 18+ (https://nodejs.org)." }
}
if (-not (Get-Command python -ErrorAction SilentlyContinue) -and -not (Get-Command python3 -ErrorAction SilentlyContinue)) {
  Write-Warning 'Python não encontrado: os scripts de busca da UI/UX Pro Max não vão rodar.'
}

$Work = Join-Path ([IO.Path]::GetTempPath()) ("design-kit-" + [guid]::NewGuid())
New-Item -ItemType Directory -Path $Work | Out-Null
Push-Location $Work
try {
  function Add-Skills([string]$Repo, [string[]]$Skills) {
    $cmd = @('-y', 'skills@latest', 'add', $Repo)
    foreach ($s in $Skills) { $cmd += @('--skill', $s) }
    $cmd += @('-g', '-a', 'claude-code', '-y')
    & npx @cmd
    if ($LASTEXITCODE -ne 0) { throw "Falha ao instalar $Repo" }
  }

  Write-Host '==> 1/5 Taste Skill'
  Add-Skills 'https://github.com/Leonxlnx/taste-skill' @('design-taste-frontend')

  Write-Host '==> 2/5 Emil Kowalski'
  Add-Skills 'emilkowalski/skills' @('emil-design-eng', 'animate', 'choreograph', 'apple-design',
    'review-animations', 'break-ui', 'fix-layout-shift', 'mobile-native', 'prototype',
    'learn-taste', 'animation-vocabulary')

  Write-Host '==> 3/5 Anthropic'
  Add-Skills 'anthropics/skills' @('frontend-design', 'canvas-design', 'theme-factory', 'pptx')

  Write-Host '==> 4/5 UI/UX Pro Max'
  & npx -y ui-ux-pro-max-cli@latest init --ai claude --global
  if ($LASTEXITCODE -ne 0) { throw 'Falha ao instalar UI/UX Pro Max' }

  Write-Host '==> 5/5 Impeccable'
  $imp = @('-y', 'impeccable@latest', 'install', '--providers=claude', '--scope=global', '-y')
  if (-not $ImpeccableHooks) { $imp += '--no-hooks' }
  & npx @imp
  if ($LASTEXITCODE -ne 0) {
    Write-Host '   instalador oficial falhou; usando o repositório do GitHub'
    Add-Skills 'pbakaus/impeccable' @('impeccable')
  }
} finally {
  Pop-Location
  Remove-Item -Recurse -Force $Work -ErrorAction SilentlyContinue
}

Write-Host "==> Instruções de design em $ClaudeDir\CLAUDE.md"
New-Item -ItemType Directory -Force -Path $ClaudeDir | Out-Null
$Target = Join-Path $ClaudeDir 'CLAUDE.md'
$Block = Get-Content -Raw -Encoding UTF8 (Join-Path $KitDir 'CLAUDE.design.md')
if ((Test-Path $Target) -and (Select-String -Path $Target -Pattern 'design-kit:start' -Quiet)) {
  Write-Host '   já existe — mantido como está'
} else {
  if (Test-Path $Target) {
    Copy-Item $Target ("$Target.bak-" + (Get-Date -Format 'yyyyMMddHHmmss'))
    Add-Content -Path $Target -Value "`r`n" -Encoding UTF8
  }
  Add-Content -Path $Target -Value $Block -Encoding UTF8
  Write-Host '   adicionado (suas instruções existentes foram preservadas)'
}

$expected = 'design-taste-frontend','emil-design-eng','animate','choreograph','apple-design','review-animations',
  'break-ui','fix-layout-shift','mobile-native','prototype','learn-taste','animation-vocabulary',
  'frontend-design','canvas-design','theme-factory','pptx','ui-ux-pro-max','banner-design','brand',
  'design','design-system','slides','ui-styling','impeccable'
$missing = $expected | Where-Object { -not (Test-Path (Join-Path $ClaudeDir "skills\$_\SKILL.md")) }
Write-Host ("   {0} skills instaladas, {1} ausentes {2}" -f ($expected.Count - $missing.Count), $missing.Count, ($missing -join ', '))
Write-Host 'Reinicie o Claude Code e digite /skills para conferir.'
