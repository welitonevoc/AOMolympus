// The Tundra 1.0 (baseado em tundra/The Tundra.scx e readme.txt)
void main(void) {
   rmSetMapSize(220, 220);
   rmSetSeaLevel(0.0);
   rmSetSeaType("norse");
   rmSetLightingSet("norse");
   rmTerrainInitialize("SnowA", 2.0);

   // Jogador 1 (Norte - Fortaleza na montanha) e Jogador 2 (Sul - Costa do rio)
   rmPlacePlayersLine(0.5, 0.78, 0.5, 0.22, 0.0, 0.0);

   // Rio separando o norte do sul
   int riverID = rmCreateArea("tundra river");
   rmSetAreaSize(riverID, 0.14, 0.16);
   rmSetAreaLocation(riverID, 0.5, 0.5);
   rmSetAreaWaterType(riverID, "norse");
   rmSetAreaBaseHeight(riverID, -2.0);
   rmBuildArea(riverID);

   // Montanha de ouro no leste guardada por lobos
   int eastGoldHill = rmCreateArea("east gold mountain");
   rmSetAreaSize(eastGoldHill, 0.08, 0.10);
   rmSetAreaLocation(eastGoldHill, 0.82, 0.50);
   rmSetAreaBaseHeight(eastGoldHill, 6.0);
   rmBuildArea(eastGoldHill);

   int eastGoldID = rmCreateObjectDef("east gold");
   rmAddObjectDefItem(eastGoldID, "Gold Mine", 5, 6.0);
   rmSetObjectDefMinDistance(eastGoldID, 0.0);
   rmSetObjectDefMaxDistance(eastGoldID, 12.0);
   rmPlaceObjectDefInArea(eastGoldID, 0, eastGoldHill, 1);

   int wolvesID = rmCreateObjectDef("east wolves");
   rmAddObjectDefItem(wolvesID, "Wolf", 6, 8.0);
   rmSetObjectDefMinDistance(wolvesID, 2.0);
   rmSetObjectDefMaxDistance(wolvesID, 14.0);
   rmPlaceObjectDefInArea(wolvesID, 0, eastGoldHill, 1);

   // Recursos iniciais por jogador
   int startGoldID = rmCreateObjectDef("start gold");
   rmAddObjectDefItem(startGoldID, "Gold Mine", 1, 2.0);
   rmSetObjectDefMinDistance(startGoldID, 14.0);
   rmSetObjectDefMaxDistance(startGoldID, 20.0);
   rmPlaceObjectDefPerPlayer(startGoldID, true, 1);

   int startTreesID = rmCreateObjectDef("start trees");
   rmAddObjectDefItem(startTreesID, "Pine Snow", 10, 8.0);
   rmSetObjectDefMinDistance(startTreesID, 12.0);
   rmSetObjectDefMaxDistance(startTreesID, 22.0);
   rmPlaceObjectDefPerPlayer(startTreesID, true, 1);

   int startCaribouID = rmCreateObjectDef("start caribou");
   rmAddObjectDefItem(startCaribouID, "Caribou", 4, 4.0);
   rmSetObjectDefMinDistance(startCaribouID, 14.0);
   rmSetObjectDefMaxDistance(startCaribouID, 22.0);
   rmPlaceObjectDefPerPlayer(startCaribouID, true, 1);
}
