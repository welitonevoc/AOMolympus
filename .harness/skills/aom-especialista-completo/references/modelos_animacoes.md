# Modelos & Animações (.bar, .gr2, .grn, .lng) — Age of Mythology

**Arquivos fonte:**
- `/sdcard/aom/models/` / `models2/` — Modelos .bar + animações .lng
- `/sdcard/aom/anim/` — Animações adicionais
- `/sdcard/aom/god powers/` — Efeitos de god powers (partículas)

**Formato:** `.bar` (archive) contendo `.gr2`/`.grn` (modelos Granny 3D) + `.lng` (animações Granny)

---

## Estrutura .bar (Archive)

```
models.bar
├── unit_villager.gr2        # Modelo 3D (mesh + skeleton)
├── unit_villager_lng/       # Pasta de animações
│   ├── walk.lng
│   ├── attack.lng
│   ├── gather_wood.lng
│   ├── gather_gold.lng
│   ├── death.lng
│   └── idle.lng
├── building_tc.grn          # Edifício (static, sem skeleton)
├── prop_sword.gr2           # Prop (arma)
└── ...
```

- **.gr2** = Granny 2 (modelo com skeleton/rig)
- **.grn** = Granny 1 (modelo estático, sem rig)
- **.lng** = Granny Animation (animação esquelética)

---

## Esqueleto (Rig) Padrão: Mixamo Humanoid

Todas as unidades humanoides usam rig **Mixamo** (compatível com Blender/Unity/Godot):

```
Root
├── Hips
│   ├── Spine
│   │   ├── Spine1
│   │   │   ├── Spine2
│   │   │   │   ├── Neck
│   │   │   │   │   ├── Head
│   │   │   │   │   │   ├── LeftEye
│   │   │   │   │   │   └── RightEye
│   │   │   │   ├── LeftShoulder
│   │   │   │   │   ├── LeftArm
│   │   │   │   │   │   ├── LeftForeArm
│   │   │   │   │   │   │   ├── LeftHand
│   │   │   │   │   │   │   │   ├── LeftHandThumb1...
│   │   │   │   │   │   │   │   ├── LeftHandIndex1...
│   │   │   │   │   │   │   │   ├── LeftHandMiddle1...
│   │   │   │   │   │   │   │   ├── LeftHandRing1...
│   │   │   │   │   │   │   │   └── LeftHandPinky1...
│   │   │   │   ├── RightShoulder
│   │   │   │   │   ├── RightArm
│   │   │   │   │   │   ├── RightForeArm
│   │   │   │   │   │   │   ├── RightHand
│   │   │   │   │   │   │   │   ├── RightHandThumb1...
│   │   │   │   │   │   │   │   ├── RightHandIndex1...
│   │   │   │   │   │   │   │   ├── RightHandMiddle1...
│   │   │   │   │   │   │   │   ├── RightHandRing1...
│   │   │   │   │   │   │   │   └── RightHandPinky1...
│   ├── LeftUpLeg
│   │   ├── LeftLeg
│   │   │   ├── LeftFoot
│   │   │   │   ├── LeftToeBase
│   ├── RightUpLeg
│   │   ├── RightLeg
│   │   │   ├── RightFoot
│   │   │   │   ├── RightToeBase
```

**Nomes dos ossos no jogo:** `mixamorig:Hips`, `mixamorig:Spine`, `mixamorig:LeftArm`, etc.
**Normalizados (common.js):** `Hips`, `Spine`, `LeftArm`, etc. (remove `mixamorig:` e `_###`)

---

## Sockets (Attachment Points)

Pontos de anexação para props/armas/escudos:

| Socket | Bone | Uso | Origem Local |
|--------|------|-----|--------------|
| `hand_r` | `RightHand` | Arma principal (espada, lança) | Centro da empunhadura, +Y = ponta |
| `hand_l` | `LeftHand` | Escudo, arma secundária | Centro da empunhadura, +Z = face |
| `head` | `Head` | Capacete, coroa | Topo do crânio |
| `back` | `Spine2` | Mochila, capa, arco nas costas | Centro das costas |
| `mount` | `Hips` | Cavalo, carroça | Centro do quadril |
| `projectile` | `RightHand` | Projétil (flecha, lança) | Ponta da mão |
| `banner` | `Spine2` | Bandeira, estandarte | Acima do ombro |

**Convenção do projeto (common.js/props.js):**
- Grupo: `Tool_<Nome>` (ex: `Tool_Dory`, `Tool_Aspis`)
- Origem na empunhadura (cabo atravessa a mão)
- Cabeça/ponta em **+Y** local
- Medidas em **centímetros**

---

## Animações Padrão (Aldeão Base)

| Nome | Duração | Ossos Principais | Loop | Uso |
|------|---------|------------------|------|-----|
| `Postura Base (Repouso)` | 2.4s | Spine1, Head, Arms | Sim | Idle |
| `Andar (Mocap Espartano)` | 1.05s | Legs, Arms, Spine1 | Sim | Move |
| `Correr (Fuga RTS)` | 0.65s | Legs, Arms, Spine1 | Sim | Move fast |
| `Atacar (Punhalada Espartana)` | 0.95s | RightArm, RightForeArm, Spine1 | Não | Attack |
| `Cortar Madeira (Machadinha)` | 1.6s | RightArm, RightForeArm, Spine1 | Não | Gather Wood |
| `Minerar Ouro (Picareta)` | 1.8s | RightArm, RightForeArm, Spine1 | Não | Gather Gold |
| `Pescar (Arpão/Vara)` | 2.2s | RightArm, RightForeArm, Spine1, LeftArm | Não | Gather Food (fish) |
| `Build` | 2.0s | Arms, Spine1 | Não | Build/Repair |
| `Death` | 1.5s | Full body | Não | Die |

---

## Formato de Animação (Delta de Euler)

**Padrão do projeto:** Delta de Euler sobre pose de repouso (T-pose ou A-pose).

```javascript
// common.js - createClipFromPoses
// 6 keyframes típicos
// Ossos animados: RightArm, RightForeArm, LeftArm, LeftForeArm, Spine1, Head
// Cada keyframe = delta de rotação (Euler XYZ) em graus
```

### Exemplo: Ataque (Punhalada)
```
Frame 0 (0.00s):   Repouso (delta 0,0,0)
Frame 1 (0.19s):   RightArm: -45°, 0°, 0° (prepara)
Frame 2 (0.38s):   RightArm: -90°, 30°, 0° (estende)
Frame 3 (0.57s):   RightArm: -120°, 45°, 15° (impacto)
Frame 4 (0.76s):   RightArm: -90°, 20°, 0° (retrai)
Frame 5 (0.95s):   Repouso
```

---

## Props Procedurais (common.js + props.js)

### Materiais PBR (Paleta Aldeão)
```javascript
const mat = {
  bronze:     std(0xd4af37, 0.85, 0.3),
  steel:      std(0xe2e8f0, 0.9, 0.2),
  iron:       std(0x475569, 0.85, 0.35),
  wood:       std(0x78350f, 0, 0.75),
  darkWood:   std(0x451a03, 0, 0.8),
  leather:    std(0x3e2723, 0, 0.7),
  stone:      std(0x9ca3af, 0, 0.95),
  marble:     std(0xf1f5f9, 0.05, 0.5),
  plaster:    std(0xe7dcc3, 0, 0.9),
  terracotta: std(0xb45309, 0, 0.85),
  gold:       std(0xfacc15, 0.9, 0.25),
  cloth: (color) => std(color, 0, 0.9),
  glow: (color) => std(color, 0, 0.3, { emissive: color, emissiveIntensity: 1.2 }),
};
```

### Props Disponíveis (props.js)
| Função | Descrição | Medidas |
|--------|-----------|---------|
| `createDory()` | Lança hoplita (~2.4m) | Haste 210cm, ponta 26cm |
| `createAspis(faceColor)` | Escudo redondo (~90cm) | Disco 45cm, boss 8cm |
| `createCorinthianHelmet(crestColor)` | Capacete coríntio | Crânio 11.5cm, penacho 7cm |
| `createXiphos()` | Espada curta (~60cm) | Lâmina 46cm, cabo 11cm |
| `createKeraunos()` | Raio de Zeus (~90cm) | Cabo 16cm, lâmina zigzag 62cm |

### Criação de Nova Prop
```javascript
function createMinhaProp() {
  const g = new THREE.Group(); g.name = 'Tool_MinhaProp';
  // Geometria simples (Box, Cylinder, Cone, Sphere, Extrude)
  g.add(mesh(new THREE.CylinderGeometry(rTop, rBot, h, seg), mat.wood, 0, y, 0));
  g.add(mesh(new THREE.ConeGeometry(r, h, seg), mat.steel, 0, y, 0));
  // Origem = empunhadura (centro do cabo)
  // +Y = direção da ponta/lâmina
  return g;
}
```

---

## Orçamento Mobile (Triângulos & Materiais)

| Tipo | Triângulos | Materiais | Notas |
|------|------------|-----------|-------|
| Aldeão/Unidade Comum | 6k–15k | ≤ 5 | Rig Mixamo intacto |
| Herói | 15k–25k | ≤ 6 | Detalhes extras (capa, ornamentos) |
| Titã/Colosso | 25k–40k | ≤ 8 | Multiple meshes, LODs |
| Edifício (Casa) | 3k–6k | ≤ 3 | Static (.grn), sem rig |
| Edifício (Templo/Fortaleza) | 15k–40k | ≤ 5 | Static, detalhes arquitetônicos |
| Prop/Arma | 500–3k | ≤ 2 | Single mesh, um socket |

**Verificação:** `AOM.triCount(object)` e `AOM.materialCount(object)` antes de exportar GLB.

---

## Pipeline de Exportação (GLB para Godot)

```javascript
// common.js - exportGLB
AOM.exportGLB(aldeaoGroup, animationClips, 'aldeao_refinado.glb');
// animationClips = array de THREE.AnimationClip (criados com createClipFromPoses)
```

**Requisitos Godot 4.x:**
- Skeleton: Mixamo (compatível nativo)
- Animações: Nomes em minúsculo, sem espaços (`walk`, `attack`, `gather_wood`)
- Materiais: PBR Metal/Roughness (StandardMaterial3D)
- Texturas: Embedded no GLB ou externas (PNG/WEBP)

---

## Dados Reais — Inspeção de `/sdcard/aom/models/` e subdiretórios

Os dados abaixo foram extraídos automaticamente dos arquivos reais de models, usando `scripts/inspecionar_tudo.py`. Relatório detalhado: `tudo_inspecao_dados_reais.json/.md`.

### Estatísticas Reais

| Métrica | Valor |
|---------|-------|
| Total de arquivos em `models/` | 13 |

### Estrutura de `models/`

| Entrada | Tipo | Tamanho |
|---------|------|---------|
| (arquivos .bar e subdiretórios) | Veja relatório JSON | Veja relatório JSON |

### Pipeline de Extração .bar

```bash
# Extrair modelos
python scripts/extrair_bar.py /sdcard/aom/models/models.bar /sdcard/aom/extracted/models/

# Extrair texturas
python scripts/extrair_bar.py /sdcard/aom/models/textures.bar /sdcard/aom/extracted/textures/

# Extrair acessórios
python scripts/extrair_bar.py /sdcard/aom/models/accessories.bar /sdcard/aom/extracted/accessories/
```

### Formato .bar (Engine Ensemble)

- Header: `BAR\0` + version + file count
- Cada entry: name (null-term) + offset + size + compressed flag
- Compressão: zlib (opcional por file)
- Texturas: DDS ou PNG embedded

### Formatos de Modelo

| Extensão | Descrição | Uso |
|----------|-----------|-----|
| `.gr2` | Granny 2 (modelo com skeleton/rig) | Unidades, heróis, titãs |
| `.grn` | Granny 1 (modelo estático, sem rig) | Edifícios, props estáticos |
| `.lng` | Granny Animation (animação esquelética) | Animações de unidade |

### Sockets Padrão (validador encontra nos modelos reais)

| Socket | Uso Comum |
|--------|-----------|
| `hand_r` | Arma principal (espada, lança, arco) |
| `hand_l` | Escudo, arma secundária |
| `head` | Capacete, coroa |
| `back` | Mochila, capa |
| `mount` | Cavalo, carroça |
| `projectile` | Projétil (flecha, lança) |
| `banner` | Bandeira, estandarte |

### Pipeline para Godot 4.x

```bash
# 1. Extrair .bar
python scripts/extrair_bar.py /sdcard/aom/models/models.bar /sdcard/aom/extracted/

# 2. Converter .gr2/.grn → GLB (via Blender ou Granny Viewer)

# 3. Importar no Godot (GLTF)
# Godot 4.x suporta GLTF nativamente

# 4. Aplicar material PBR (StandardMaterial3D)
# 5. Configurar AnimationTree para animações .lng convertidas
```

---

## Honestidade Técnica

1. **Não gero malha orgânica do zero** — rosto/corpo esculpido requer Blender/ZBrush
2. **Fluxo correto:**
   - Base: `aldeao.glb` (Mixamo) ou variant
   - Adicionar: cabelo faceteado, fíbula, tiras sandália, folds vestido, olhos brilho (procural)
   - Mudança profunda de silhueta → esculpe externo → reimporta GLB (mesmo skeleton)
3. **Animações** — delta Euler sobre repouso; 6 keyframes; ossos limitados
4. **Sockets** — sempre no osso, nunca prop solto na cena
5. **Crossfade** — 0.25s entre animações; `timeScale` por velocidade

---

## Ferramentas Externas

| Ferramenta | Função |
|------------|--------|
| **Granny Viewer** | Inspecionar .gr2/.grn/.lng (RAD Game Tools, legacy) |
| **Blender + Granny Importer** | Import/export .gr2 (community addon) |
| **AOMEd** | Visualizar modelos in-game |
| **bar_extractor.py** | Community script para .bar |
| **inspecionar_glb.py** | Valida orçamento triângulos/materiais |

---

## Referências Externas

- **Granny 3D SDK Docs** — Formato .gr2/.grn/.lng (RAD)
- **Mixamo Rig Spec** — Nomes de ossos padrão
- **Godot GLTF Spec** — Requisitos de importação
- **AoM Heaven Modeling Wiki** — Tutoriais community
