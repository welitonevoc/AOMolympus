// ============================================================
// Template de Random Map Script (RMS) — Age of Mythology
// Copie este arquivo e personalize conforme necessário.
// 1 tile = 4 metros. Mapa padrão: 256x256 tiles = 1024x1024m
// ============================================================

void main(void)
{
  // ---- 1. Status de carregamento ----
  rmSetStatusText("", 0.01);

  // ---- 2. Tamanho do mapa ----
  int playerTiles = 8500;          // tiles² por jogador (pequeno)
  if (cMapSize == 1)
  {
    playerTiles = 11050;           // Large
  }
  int size = 2.0 * sqrt(cNumberNonGaiaPlayers * playerTiles / 0.9);
  rmEchoInfo("Map size=" + size + "m x " + size + "m");
  rmSetMapSize(size, size);

  // ---- 3. Nível do mar ----
  // -8 = terra padrão; -2 a 0 = naval/hibrido; positivo = inundado
  rmSetSeaLevel(-8);

  // ---- 4. Terreno base ----
  rmTerrainInitialize("GrassA");

  // ---- 5. Definir classes ----
  int classPlayer   = rmDefineClass("player");
  int classCorner   = rmDefineClass("corner");
  int classForest   = rmDefineClass("forest");
  int classGold     = rmDefineClass("gold");
  int classWood     = rmDefineClass("wood");
  int classRelic    = rmDefineClass("relic");
  int classWater    = rmDefineClass("water");

  // ---- 6. Constraints ----
  // Borda do mapa (evita objetos muito perto da borda)
  int edgeConstraint = rmCreateBoxConstraint("edge_of_map",
    rmXTilesToFraction(2), rmZTilesToFraction(2),
    1.0 - rmXTilesToFraction(2), 1.0 - rmZTilesToFraction(2));

  // Distância entre players
  int playerConstraint = rmCreateClassDistanceConstraint("stay_away_from_players",
    classPlayer, 25.0);

  // Distância de cantos
  int cornerConstraint = rmCreateClassDistanceConstraint("stay_away_from_corner",
    rmClassID("corner"), 15.0);

  // ---- 7. Colocação de players (exemplo 2 players em cantos opostos) ----
  // Player 1: canto inferior esquerdo
  int p1Box = rmCreateBoxConstraint("p1_area",
    rmXTilesToFraction(5), rmZTilesToFraction(5),
    rmXTilesToFraction(20), rmZTilesToFraction(20));

  // Player 2: canto superior direito
  int p2Box = rmCreateBoxConstraint("p2_area",
    1.0 - rmXTilesToFraction(20), 1.0 - rmZTilesToFraction(20),
    1.0 - rmXTilesToFraction(5), 1.0 - rmZTilesToFraction(5));

  // ---- 8. Object Definitions ----
  // Árvores (madeira)
  int woodID = rmCreateObjectDef("wood");
  rmAddObjectDefItem(woodID, "Tree Oak", 1, 0.0);
  rmSetObjectDefMinDistance(woodID, 3.0);
  rmAddObjectDefConstraint(woodID, playerConstraint);
  rmAddObjectDefConstraint(woodID, edgeConstraint);
  rmPlaceObjectDefAtLoc(woodID, classPlayer, 0.5, 0.5, 40);

  // Ouro
  int goldID = rmCreateObjectDef("gold");
  rmAddObjectDefItem(goldID, "Gold Large", 1, 0.0);
  rmSetObjectDefMinDistance(goldID, 8.0);
  rmAddObjectDefConstraint(goldID, playerConstraint);
  rmAddObjectDefConstraint(goldID, edgeConstraint);
  rmPlaceObjectDefAtLoc(goldID, classPlayer, 0.5, 0.5, 3);

  // Relíquias (centro do mapa)
  int relicID = rmCreateObjectDef("relic");
  rmAddObjectDefItem(relicID, "Relic", 1, 0.0);
  int centerBox = rmCreateBoxConstraint("center", 0.4, 0.4, 0.6, 0.6);
  rmAddObjectDefConstraint(relicID, centerBox);
  rmPlaceObjectDefAtLoc(relicID, classPlayer, 0.5, 0.5, 3);  // classID válido (não 0)

  // ---- 9. Finalizar ----
  rmSetStatusText("", 1.0);
}
