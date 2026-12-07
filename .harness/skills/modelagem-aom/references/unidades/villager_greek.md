# Ficha Completa de Unidade — Aldeão Grego (`villager_greek`)

> **Civilização:** Gregos (`greek`) | **Classe:** Trabalhador / Coletor (`worker`) | **Edifício:** Centro Urbano (`Town Center`) | **Era mínima:** Era 1 (Arcaica)
> **Variações por Deus Maior:** `villager_greek_zeus` (azul + raio), `villager_greek_hades` (preto/violeta + necromancia), `villager_greek_poseidon` (azul-verde + tridente)

---

## 1. Como é Montado (Esqueleto + Malha + Acessórios)

- **Pacote:** `models/civilizations/greek/villager_greek/`
- **Malha base (`villager_greek_base.glb`):**
  - Tamanho: `17.23 KB` | **158 triângulos** (`594` vértices) | Dimensões: `0.86 x 2.11 x 0.44`
  - Texturas: `Villager G Male Head` (cabeça) + `Villager G Male Standard` (corpo/túnica)
  - Animação por **morph targets** (`.glb` separado por ação; 0 ossos de skinning)
- **Sockets disponíveis:** `LEFTHAND_Socket`, `RIGHTHAND_Socket`, `TOPOFHEAD_Socket`
- **Acessórios (`accessories/`):**
  - `RightHand` → `attachments_a_axe_hatchet.glb` (Machadinha de madeira/construção)
  - `LeftHand` → `attachments_a_bow.glb` (Arco para caça)
  - `ATTACHPOINT` → `attachments_a_resource_grain.glb` (Grãos) / `attachments_a_basket.glb` (Cesta de coleta)

---

## 2. Animações

- **No pacote (`animations/` — 14 clipes):**
  - Ocioso / Movimento: `idle.glb`, `walk.glb`, `carry.glb` (carregando recurso)
  - Combate / Morte: `attack.glb`, `ranged_attack.glb` (caça com arco), `death.glb`
  - Coleta / Trabalho / Adoração: `gather.glb`, `gather_bush.glb`, `gather_wood.glb`, `gather_gold.glb`, `gather_farm.glb`, `gather_hunt.glb`, `build.glb`, `pray.glb`
- **No catálogo AoM original (`/sdcard/Extraido/anim2/villager greek_anim.txt`):** inclui todas as acima + `Bored`, `Flail`, `Garrison`. *(Não possui `Run` separado; usa `Walk`.)*

---

## 3. Poderes e Sinergias Divinas

- **Habilidade principal:** Coleta de recursos (Alimento, Madeira, Ouro), Construção, Reparo e **Adoração no Templo** (`pray.glb` gera Favor Divino para Gregos).
- **Tecnologias que o afetam:**
  - Melhorias econômicas do Centro Urbano/Armazém (*Hand Axe*, *Bow Saw*, *Pickaxe*, *Shaft Mine*, *Husbandry*, *Plow*).

---

## 4. Stats Base e Evolução

- **Custo:** `50 Comida` | **População:** `1`
- **HP Base:** `65` (no jogo atual: `85`) | **Velocidade:** `3.8`
- **Dano Base:** `6 Hack` (ou `4 Pierce` na caça)
- **Armadura Base:** `15% Hack` / `15% Pierce` / `99% Crush`
- **Evolução:** Não possui evolução de linha (Medium/Heavy/Champion); recebe melhorias de coleta e HP via tecnologias econômicas.

---

## 5. Cutscenes de Campanha & Áudio (`sounds/`)

- **Cutscenes (`anim Cinematic`):** presente em `/sdcard/Extraido/anim2/villager greek_anim.txt`.
- **Áudio oficial:** `sounds/villager greek_snds.xml` (`villager greek_snds.xmb`) — falas de seleção/coleta/construção e efeitos de machado/picareta.
