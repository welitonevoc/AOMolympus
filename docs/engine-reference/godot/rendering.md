# Módulo: Rendering — Godot 4.8-beta4

## Herdado da 4.6 (fonte oficial)

- Glow: blend mode padrão em Screen; vários padrões de glow mudaram, ajustar `Environment` após upgrade.
- Windows: novos projetos usam D3D12 por padrão (configurável em `rendering/rendering_device/driver.windows`).
- Soft Light com HDR 2D: comportamento estável independente de `use_hdr_2d`.

## Relatado para a 4.8 (não verificado nas notas oficiais)

- Oclusão ambiental com múltiplos rebotes (multi-bounce AO).
- Sombras de contato em espaço de tela.
- Streaming de texturas por nível de mip.
- Trail3D e grupos de nós em VisualShader (dev snapshot 4, via agregador).

Essas informações vêm de cobertura secundária. Confirmar nas notas oficiais antes de usar.

## Renderers

- Forward+: padrão para desktop.
- Mobile: para dispositivos móveis.
- Compatibility: para web e hardware antigo, sem compute shaders.

## Não verificado

APIs de rendering citadas por outros agentes para versões posteriores à 4.6 precisam ser checadas contra a documentação da 4.8-beta4 antes de uso.
