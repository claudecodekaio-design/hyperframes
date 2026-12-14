#!/usr/bin/env bash
# Design kit para Claude Code — instala skills de design no nível do usuário
# (~/.claude/skills) usando os instaladores oficiais de cada autor.
#
# Uso:  bash install.sh                 # instala tudo (sem hooks)
#       bash install.sh --impeccable-hooks   # também ativa os hooks da Impeccable
#
# Seguro para rodar mais de uma vez. Não apaga nada. Antes de editar
# ~/.claude/CLAUDE.md faz backup em ~/.claude/CLAUDE.md.bak-<data>.
set -euo pipefail

HOOKS=0
[[ "${1:-}" == "--impeccable-hooks" ]] && HOOKS=1

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

need() { command -v "$1" >/dev/null 2>&1 || { echo "✗ Falta '$1'. $2"; exit 1; }; }
need node "Instale Node.js 18+ (https://nodejs.org)."
need npx  "Vem junto com o Node.js."
command -v python3 >/dev/null 2>&1 || echo "! python3 não encontrado: os scripts de busca da UI/UX Pro Max não vão rodar (instale Python 3)."

# Roda os instaladores numa pasta vazia: nunca dentro de um repositório
# (o `skills` CLI pode tratar a pasta atual como projeto).
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
cd "$WORK"

SK="npx -y skills@latest add"
FLAGS=(-g -a claude-code -y)

echo "==> 1/5 Taste Skill (leonxlnx/taste-skill)"
$SK https://github.com/Leonxlnx/taste-skill --skill design-taste-frontend "${FLAGS[@]}"

echo "==> 2/5 Emil Kowalski — design engineering (emilkowalski/skills)"
$SK emilkowalski/skills \
  --skill emil-design-eng --skill animate --skill choreograph --skill apple-design \
  --skill review-animations --skill break-ui --skill fix-layout-shift \
  --skill mobile-native --skill prototype --skill learn-taste --skill animation-vocabulary \
  "${FLAGS[@]}"

echo "==> 3/5 Anthropic — skills oficiais de design (anthropics/skills)"
$SK anthropics/skills --skill frontend-design --skill canvas-design \
  --skill theme-factory --skill pptx "${FLAGS[@]}"

echo "==> 4/5 UI/UX Pro Max (nextlevelbuilder/ui-ux-pro-max-skill)"
npx -y ui-ux-pro-max-cli@latest init --ai claude --global

echo "==> 5/5 Impeccable (pbakaus/impeccable)"
IMP_FLAGS=(--providers=claude --scope=global -y)
[[ $HOOKS -eq 0 ]] && IMP_FLAGS+=(--no-hooks)
if ! npx -y impeccable@latest install "${IMP_FLAGS[@]}"; then
  echo "   instalador oficial falhou; usando o repositório do GitHub"
  $SK pbakaus/impeccable --skill impeccable "${FLAGS[@]}"
fi

echo "==> Instruções de design em $CLAUDE_DIR/CLAUDE.md"
mkdir -p "$CLAUDE_DIR"
if [[ -f "$CLAUDE_DIR/CLAUDE.md" ]] && grep -q 'design-kit:start' "$CLAUDE_DIR/CLAUDE.md"; then
  echo "   já existe — mantido como está"
else
  if [[ -f "$CLAUDE_DIR/CLAUDE.md" ]]; then
    cp "$CLAUDE_DIR/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md.bak-$(date +%Y%m%d%H%M%S)"
    printf '\n\n' >> "$CLAUDE_DIR/CLAUDE.md"
  fi
  cat "$KIT_DIR/CLAUDE.design.md" >> "$CLAUDE_DIR/CLAUDE.md"
  echo "   adicionado (suas instruções existentes foram preservadas)"
fi

echo
echo "==> Verificação"
ok=0; miss=0
for s in design-taste-frontend emil-design-eng animate choreograph apple-design review-animations \
         break-ui fix-layout-shift mobile-native prototype learn-taste animation-vocabulary \
         frontend-design canvas-design theme-factory pptx \
         ui-ux-pro-max banner-design brand design design-system slides ui-styling impeccable; do
  if [[ -f "$CLAUDE_DIR/skills/$s/SKILL.md" ]]; then ok=$((ok+1)); else echo "   ✗ $s ausente"; miss=$((miss+1)); fi
done
echo "   $ok skills instaladas, $miss ausentes"
echo "Reinicie o Claude Code (ou abra uma nova sessão) e digite /skills para conferir."
