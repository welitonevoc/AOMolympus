# Ficha Completa de Unidade — Ciclope (`cyclops`)

> **Civilização:** Gregos — **Ares** (`greek` / `hades_major`) | **Classe:** Unidade Mítica (`myth`) | **Edifício:** Templo (`Temple`) | **Era mínima:** Era 2 (Clássica)

---

## 1. Como é Montado (Esqueleto + Malha + Acessórios)

- **Pacote:** `models/civilizations/greek/cyclops/`
- **Malha base (`cyclops_base.glb`):**
  - Gigante de um olho só com clava de madeira/pedra; animação por **morph targets** (`.glb` separado por ação)
- **Sockets disponíveis:** `ATTACHPOINT_Socket`, `LEFTHAND_Socket`, `RIGHTHAND_Socket`, `TOPOFHEAD_Socket`
- **Acessórios (`accessories/`):** Clava gigante na mão direita

---

## 2. Animações

- **No pacote (`animations/`):** `attack.glb`, `death.glb`, `idle.glb`, `walk.glb`
- **No catálogo AoM original:** `Idle`, `Bored`, `Attack`, `Death`, `Walk`, `Throw` (arremesso de inimigo)

---

## 3. Poderes e Sinergias Divinas

- **Habilidade Especial:** **Arremesso (`Throw`)** — agarra uma unidade humana inimiga e a arremessa contra outras unidades, causando dano em área.
- **Dano de Cerco:** Alto dano `Crush` contra construções.
- **Tecnologias:** `Will of Kronos` (Ares — `+HP` para Ciclope).

---

## 4. Stats Base

- **Custo:** `200 Comida` + `18 Favor` | **População:** `3`
- **HP:** `450` | **Dano:** `20 Hack` / `20 Crush` | **Vel:** `3.6` | **Armadura:** `50% Hack` / `45% Pierce` / `80% Crush`
