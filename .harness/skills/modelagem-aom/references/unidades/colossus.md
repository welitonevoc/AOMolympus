# Ficha Completa de Unidade — Colosso (`colossus`)

> **Civilização:** Gregos (`greek`) | **Papel:** Era 4 (Hefesto) — Gigante de Cerco/Mítico | **Edifício:** Templo (`Temple`)

---

## 1. Como é Montado (Esqueleto + Malha + Acessórios)

- **Pacote:** `models/civilizations/greek/colossus/`
- **Malha base (`colossus_base.glb`):**
  - Tamanho: `38.12 KB` | **235 triângulos** (`654` vértices) | Dimensões: `[3.1836, 5.2656, 1.6328]`
  - Texturas: `special g colossus sword, Special G Colossus map`
  - Animação por **morph targets** (`.glb` separado por ação)
- **Sockets disponíveis:** `LEFTHAND_Socket, RIGHTHAND_Socket, TOPOFHEAD_Socket`
- **Acessórios (`accessories/`):** `colossus_sword.glb`

---

## 2. Animações

- **No pacote (`animations/`):** `attack.glb, death.glb, idle.glb, walk.glb`
- **No catálogo AoM original (`/sdcard/Extraido/anim2/colossus_anim.txt`):** `Birth, Idle, Bored, Eat, Death, Walk, Attack, Flail`

---

## 3. Poderes e Sinergias Divinas

- **Poder Especial:** Devorar Árvore/Ouro (`anim Eat`): regenera HP rapidamente comendo árvores ou minas.
- **Tecnologias / Melhorias:** Hand of Talos / Shoulder of Talos (Hefesto)

---

## 4. Stats Base

- HP: 1100 | Dano: 50 Hack / 30 Crush | Vel: 3.3 | Armadura: 55% Hack / 70% Pierce / 80% Crush

---

## 5. Cutscenes de Campanha & Áudio (`sounds/`)

- **Cutscenes (`anim Cinematic`):** Nenhuma cutscene exclusiva em `colossus_anim.txt`
- **Áudio oficial:** `sounds/colossus_snds.xml` (`colossus_snds.xmb`)
