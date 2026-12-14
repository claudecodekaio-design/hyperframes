# Design kit para Claude Code

Transforma o Claude Code em um assistente de design gráfico, branding, UI/UX e peças
para redes sociais, com 24 skills de 5 repositórios avaliados, instruções de qualidade
e um processo fixo de trabalho (briefing → direção → sistema → composição → execução →
revisão visual → correção → entrega).

> Montado e testado em 14/12/2026 numa sessão do Claude Code na nuvem (Ubuntu 24.04,
> Node 22, Python 3.13, Chromium/Playwright). O notebook não estava conectado à sessão,
> então a instalação lá é feita com `install.sh` / `install.ps1` deste diretório.

## Instalar no notebook

Pré-requisitos: **Node.js 18+** (obrigatório) e **Python 3** (para os scripts de busca da
UI/UX Pro Max). Feche o Claude Code antes de instalar.

```bash
# macOS / Linux
bash design-kit/install.sh

# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File design-kit\install.ps1
```

O instalador:

- usa só os comandos oficiais de cada autor (`npx skills add`, `uipro init`, `impeccable install`);
- instala no nível do usuário (`~/.claude/skills`), valendo para todos os projetos;
- roda numa pasta temporária vazia (nunca dentro de um repositório);
- adiciona o bloco de `CLAUDE.design.md` ao seu `~/.claude/CLAUDE.md` **sem apagar nada**:
  faz backup (`CLAUDE.md.bak-<data>`) e não duplica se rodar de novo;
- **não** ativa hooks. Para ativar os hooks da Impeccable (revisão automática a cada
  edição de UI), rode `bash install.sh --impeccable-hooks` (ou `-ImpeccableHooks`).

Depois: abra o Claude Code e digite `/skills` para conferir. Recomendado também:
`npx impeccable telemetry off` (desliga a telemetria anônima da Impeccable).

Testado aqui: `install.sh` executado duas vezes num HOME temporário: 24/24 skills,
`CLAUDE.md` existente preservado com backup, segunda execução sem duplicar.
`install.ps1` **não** foi executado (não há PowerShell neste ambiente); foi revisado à mão.

## 1. Skills instaladas (24, verificadas)

| Repositório                                                                                     | Skills                                                                                                                                                                                | Para quê                                                                                                            |
| ----------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | `ui-ux-pro-max`, `design-system`, `brand`, `design`, `banner-design`, `slides`, `ui-styling`                                                                                          | Base de dados de estilos, 192 paletas, 74 pares de fontes, guidelines de UX; branding, banners, slides HTML, tokens |
| [leonxlnx/taste-skill](https://github.com/leonxlnx/taste-skill)                                 | `design-taste-frontend`                                                                                                                                                               | Landing pages e sites "anti-cara-de-IA", com linter de texto e gate de qualidade em navegador real                  |
| [pbakaus/impeccable](https://github.com/pbakaus/impeccable)                                     | `impeccable` (+ motor CLI 0.1.42)                                                                                                                                                     | Criar, criticar, auditar e polir interfaces; detector automático de anti-padrões                                    |
| [emilkowalski/skills](https://github.com/emilkowalski/skills)                                   | `emil-design-eng`, `animate`, `choreograph`, `apple-design`, `review-animations`, `break-ui`, `fix-layout-shift`, `mobile-native`, `prototype`, `learn-taste`, `animation-vocabulary` | Acabamento de interface, animação e micro-interação, testes de estresse de UI                                       |
| [anthropics/skills](https://github.com/anthropics/skills)                                       | `frontend-design`, `canvas-design`, `theme-factory`, `pptx`                                                                                                                           | Direção estética, arte estática PNG/PDF, temas, apresentações PowerPoint                                            |

Verificação feita: cada `SKILL.md` existe e tem `name` válido, o Claude Code carregou
as 24 sem reiniciar (apareceram na lista de skills da sessão), os scripts das skills foram
executados nos testes (busca da UI/UX Pro Max, `copy-lint`/`gate`/`shoot` da Taste,
`detect` da Impeccable) e o motor da Impeccable foi baixado do GitHub Releases com
verificação de checksum.

## 2. O que não foi instalado e por quê

| Item                                                                                                | Motivo                                                                                                                              | Alternativa                                                                        |
| --------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Emil: `write-swift`, `animate-expo`, `ask-sonner`                                                   | Fora do foco (Swift, React Native, uma biblioteca de toast)                                                                         | `npx skills add emilkowalski/skills --skill <nome> -g -a claude-code -y`           |
| Anthropic: `brand-guidelines`                                                                       | Aplica a marca da própria Anthropic, não serve para clientes                                                                        | `brand` (UI/UX Pro Max)                                                            |
| Anthropic: `algorithmic-art`, `slack-gif-creator`, `docx`, `xlsx`, `pdf` etc.                       | Não são de design gráfico                                                                                                           | instalar sob demanda                                                               |
| [zhuyansen/awesome-claude-design-skills](https://github.com/zhuyansen/awesome-claude-design-skills) | É um catálogo (227 repositórios), não uma skill instalável                                                                          | Usado como referência: o teste comparativo dele coloca a `taste-skill` em 1º lugar |
| Hooks da Impeccable                                                                                 | Mudam o comportamento automático do Claude Code; precisam da sua aprovação                                                          | `install.sh --impeccable-hooks`                                                    |
| Geração de imagem por IA (`design` logo/ícone, `banner-design` visuais)                             | Precisa de chave paga própria (`GEMINI_API_KEY` ou similar) e das skills `ai-artist`/`ai-multimodal`, que não fazem parte do pacote | Logos em SVG vetorial à mão (como no teste) ou fotos reais                         |

Neste ambiente de nuvem, o instalador oficial da Impeccable (`impeccable.style`) e a busca de
fotos da Taste (Wikimedia Commons) estavam bloqueados pela rede; a Impeccable foi instalada
pela via documentada do GitHub (`npx skills add pbakaus/impeccable`). No notebook, com
internet normal, os dois funcionam.

## 3. Dependências

Nenhuma dependência global nova além dos CLIs que o `npx` baixa sob demanda
(`skills`, `ui-ux-pro-max-cli`, `impeccable`). As skills precisam de:

- Node.js 18+ (Taste pede 22+ para os scripts de verificação) e Chrome/Chromium ou Edge
  (o gate da Taste e o detector da Impeccable abrem um navegador headless);
- Python 3 (scripts de busca da UI/UX Pro Max);
- opcional: `ffmpeg` (vídeos de verificação da Taste), chave Gemini (geração de imagem).

Nos testes desta sessão foi instalado `fonttools` (Python) para converter o texto do
logo em curvas vetoriais. No notebook: `pip install fonttools` se quiser repetir isso.

## 4. Configuração

- `~/.claude/skills/<skill>/`: as 24 skills (escopo do usuário).
- `~/.claude/CLAUDE.md`: recebe o bloco de [`CLAUDE.design.md`](CLAUDE.design.md), que define
  o processo obrigatório, o padrão de qualidade (anti "cara de IA"), os tamanhos de cada
  formato e **a tabela de roteamento**: qual skill usar para cada tarefa, para evitar que
  várias skills sobrepostas (Taste, Impeccable, UI/UX Pro Max, Frontend Design) briguem pela
  mesma landing page.
- Nada em `settings.json` foi alterado (sem hooks, sem permissões novas).

## 5. Como usar cada skill

Basta pedir em linguagem natural; o Claude escolhe a skill pela tabela do `CLAUDE.md`.
Para forçar uma, digite `/nome-da-skill`.

| Quero…                               | Peça assim                                                               | Skill                    |
| ------------------------------------ | ------------------------------------------------------------------------ | ------------------------ |
| Logo e identidade                    | "Crie a identidade visual da marca X: logo, paleta, tipografia e manual" | `brand` + `design`       |
| Landing page                         | "Landing page para X, objetivo Y, público Z"                             | `design-taste-frontend`  |
| App / dashboard                      | "Tela de onboarding do app X"                                            | `impeccable`             |
| Revisar um design                    | "/impeccable critique" ou "audite esta página"                           | `impeccable`             |
| Post / story / carrossel / thumbnail | "Post 1080×1350 para o lançamento X, 3 opções"                           | `banner-design`          |
| Cartaz / arte                        | "Cartaz A3 para o evento X"                                              | `canvas-design`          |
| Apresentação                         | "Deck de 10 slides em HTML" ou "…em .pptx"                               | `slides` / `pptx`        |
| Paleta e fontes                      | "Sugira paleta e par de fontes para uma clínica"                         | `ui-ux-pro-max`          |
| Animação                             | "Anime a entrada deste hero"                                             | `animate`, `choreograph` |
| Várias versões                       | "Faça 3 versões deste card para eu escolher"                             | `prototype`              |
| Estressar a UI                       | "Quebre esta tabela com dados extremos"                                  | `break-ui`               |
| Ensinar seu gosto                    | "Transforme minhas correções em regras"                                  | `learn-taste`            |

## 6. Testes executados

Os três testes usam a mesma marca fictícia, **Torra** (torrefação de microlotes do Sul de
Minas), para provar coerência entre peças. Todos foram renderizados em navegador real,
revisados visualmente, corrigidos e renderizados de novo.

### Teste 1: identidade visual (`brand`) → [`testes/01-identidade`](testes/01-identidade)

![Manual da marca](testes/previews/01-manual-da-marca.jpg)

- Logo vetorial (wordmark Gloock convertido em curvas + símbolo de curvas de nível com o
  fruto maduro), 6 versões em SVG, incluindo favicon simplificado.
- Manual: conceito, logo, área de proteção, paleta com contraste WCAG medido, tipografia,
  tom de voz, aplicações (embalagem e cartão).
- Correções feitas na revisão: o símbolo parecia "ondas do mar", foi redesenhado como morro;
  o favicon perdia as linhas a 24 px, ganhou versão de 2 curvas; quebras de linha órfãs e
  títulos em 4 linhas foram ajustados; o rótulo "Não dizemos" herdava o tachado.
- **Avaliação: 9/10.** Aparência de estúdio, sistema coerente. A Impeccable critica os rótulos
  numerados e o fundo creme; mantidos de propósito (navegação de manual; o "papel" é a cor da marca).

### Teste 2: landing page (`design-taste-frontend`) → [`testes/02-landing-page`](testes/02-landing-page)

![Landing page](testes/previews/02-landing-desktop.jpg)

- Seguiu o processo da skill: gate armado, hero/partes/momento sorteados, paleta da marca
  via `start.mjs brand`, texto aprovado pelo `copy-lint` (0 FAIL, 0 WARN), 3 rodadas do gate.
- **Resultado do gate: `GATE: OPEN 6`** (12 → 8 → 6 falhas). As 6 que ficaram:
  `no-visual`, `empty-area`, `section-air` e `sparse` na seção do formulário (sem foto e
  com pouco conteúdo), `card-layout` (mesmo layout de foto em 3 seções) e `section-gaps`
  (espaço entre hero e 1ª seção). Causa raiz: só havia **4 fotos** disponíveis offline
  (a busca de fotos estava bloqueada). No notebook, com fotos, isso se resolve.
- Funciona sem erros de console em 1440, 1024 e 390 px; formulário com validação.
- Decisões fora do sorteio: fonte de display Gloock (identidade) no lugar da Newsreader
  sorteada; momento `photo-chapters` trocado por `word-highlight` por falta de fotos.
- Fotos provisórias (Wikimedia Commons, créditos em `credits.html`), a trocar por fotos da marca.
- **Avaliação: 8/10.** Visual profissional e original; perde pontos pela seção do formulário rala.

### Teste 3: post de Instagram (`banner-design`) → [`testes/03-instagram`](testes/03-instagram)

![Posts](testes/previews/03-instagram-posts.jpg)

- 3 direções de arte em 1080×1350: **A** ficha editorial, **B** foto + painel, **C** tipografia
  sobre cereja. PNGs exportados, HTML editável, fontes locais, legenda pronta em `legenda.md`.
- Correções: o logo negativo trazia uma caixa escura sobre a foto (SVG com fundo) e foi criada
  uma versão sem fundo; títulos com palavra órfã foram balanceados; rótulos foram aumentados para
  ler no feed. Checado na escala real do feed (~375 px).
- Impeccable `detect`: **0 anti-padrões** nos três posts.
- Passos da skill não executados: pesquisa no Pinterest (rede bloqueada) e geração de
  imagem por IA (sem chave).
- **Avaliação: 9/10.**

## 7. Melhorias possíveis

1. Rodar `install.sh` no notebook e conferir com `/skills`.
2. Decidir sobre os hooks da Impeccable (revisão automática a cada edição de UI).
3. Configurar uma chave de geração de imagem (Gemini) se quiser logos/ilustrações por IA
   nas skills `design` e `banner-design`.
4. Instalar sob demanda: `figma` (se usar Figma), `animate-expo` (React Native),
   [hallmark](https://github.com/Nutlope/hallmark) (2º lugar no teste do catálogo awesome).
5. Usar `learn-taste` depois de alguns projetos para registrar suas preferências como regras.
6. Atualizar periodicamente: `npx skills update -g` e `npx impeccable update`.
