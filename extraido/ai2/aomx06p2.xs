// *****************************************************************************
//
// AoMX06p2.xs - AI file for player 2 (red) in XPack scenario 6
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
// 2003/05/22:  This is a tightly scripted AI.  He does not gather, does not
// change unit lines, and does not build, repair or rebuild.  He trains Myrmidons
// up to a difficulty-based pop limit, and a difficulty-based rate.  He sends 
// periodic raids on the HP, with a size and frequency based on difficulty.
//
// *****************************************************************************


include "aomxaiutil.xs";   // Get the utilities file
include "AOMXaiMilitaryManager.xs";

// Army control
int   gDefendPlanID = -1;
int   gExplorePlanID = -1;          

// The following are set in main() based on difficulty level.
int      gNextAttackTime = 300;   // Time of next attack, in ms.
int      gAttackInterval = 300;   // Wait this long between attacks, in ms.

int      defendPlan = -1;
int      defendInterval = -1;       // How often should defend plan move?
int      defendLastMoveTime = -1;

int      milPop = 100;              // Max military pop

/*
vector   gTempleRedSafe = cInvalidVector;
vector   gTempleNorthWoods = cInvalidVector;
vector   gTemplePurpleSafe = cInvalidVector;
vector   gTempleCenterNorth = cInvalidVector;
vector   gTempleCenterSouth = cInvalidVector;
vector   gTempleCenterEast = cInvalidVector;
vector   gTempleCavern = cInvalidVector;
vector   gTempleIsland = cInvalidVector;
*/

vector   gBaseVec = cInvalidVector;

int      gMainBaseID = -1;








void main()
{
   aiEcho("Starting AOMx06p2.xs");

   /*
   gTempleRedSafe = kbGetBlockPosition("2215");
   gTempleNorthWoods = kbGetBlockPosition("2216");
   gTemplePurpleSafe = kbGetBlockPosition("2217");
   gTempleCenterNorth = kbGetBlockPosition("2218");
   gTempleCenterSouth = kbGetBlockPosition("2219");
   gTempleCenterEast = kbGetBlockPosition("2223");
   gTempleCavern = kbGetBlockPosition("2220");
   gTempleIsland = kbGetBlockPosition("2221");
*/
   gBaseVec = kbGetBlockPosition("1234");

   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiRandSetSeed();
   kbSetTownLocation(gBaseVec);
   aiSetAttackResponseDistance(15.0);
   aiSetMostHatedPlayerID(1);

//   aiSetAgeEventHandler(cAge2, "age2EventHandler");
/*
void age2EventHandler(int bogus=-1)
{
}
*/
//   aiSetAgeEventHandler(cAge3, "age3EventHandler");
//   aiSetAgeEventHandler(cAge4, "age4EventHandler");

/* Age-up rule example
rule goToAge2
   inactive
   minInterval 10
{
   if ( xsGetTime() < age2Time)
      return;
   researchTech(cTechAge2Heimdall);
   xsDisableSelf();
}
*/

   kbEscrowSetPercentage( cEconomyEscrowID, cAllResources, 0.0);
   kbEscrowSetPercentage( cMilitaryEscrowID, cAllResources, 0.0);
   kbEscrowAllocateCurrentResources();





   gMainBaseID = initMainBase(gBaseVec, 70.0);
//   initEcon();

   gLandMilitaryManager = initMilitaryManager(true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumUnitTypes, 0, 1);

   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 10); 
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 20);
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 2, 30);

   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerNumBuildings, 1,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 0, 3); 
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 1, 2);
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 2, 1);

   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitPickerFrequency, 0, 60);


   
   kbSetAICostWeight(cResourceGold, 1.3);
   kbSetAICostWeight(cResourceWood, 1.0);
   kbSetAICostWeight(cResourceFood, 1.5);
   kbSetAICostWeight(cResourceFavor, 10.0);

   aiEcho("Difficulty = "+aiGetWorldDifficulty());   

   switch(aiGetWorldDifficulty())      // Set up the attack control and age-up parameters
   {
   case cDifficultyEasy:     // Easy
      {
         milPop = 12;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, -1);    // Do not attack
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 2.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 2.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 30); 
         break;
      }
   case cDifficultyModerate:     // Moderate
      {
         milPop = 25;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, -1);    // Do not attack
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 4.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 4.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 20); 
         break;
      }
   case cDifficultyHard:     // Difficult
      {
         milPop = 50;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, -1);    // Do not attack
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 7.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 7.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 15); 
         break;
      }
   case cDifficultyNightmare:     // Nightmare
      {
         milPop = 100;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, -1);    // Do not attack
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 12.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 12.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 10); 
         break;
      }
   }

   aiSetMilitaryPop(milPop);
   aiEcho("Military pop cap is now "+aiGetMilitaryPop());
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitPicker, 0, -1);  // Don't use UP
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 0, cUnitTypeMyrmidon);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumToMaintain, 0, milPop/2);

   // Make defend plan
   defendPlan =aiPlanCreate("Defend Plan", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(defendPlan, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, kbGetBlockPosition("1234"));
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0,70.0);
      aiPlanSetVariableBool(defendPlan, cDefendPlanPatrol, 0, false);
      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherDistance, 0, 20.0);
      aiPlanSetInitialPosition(defendPlan, gBaseVec);
      aiPlanSetUnitStance(defendPlan, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendPlan, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanAttackTypeID, 2, true);
      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendPlan); 
      aiEcho("Creating defend plan");
   }

   // Create maintain plans for heroes based on difficulty.
   
   // Actually, do NOT maintain heroes.  If heroes die, they are dead.  Jeff, 7-17-03.
   /*
   if (aiGetWorldDifficulty() >= cDifficultyHard)
   {
      maintainUnit(cUnitTypeHeroGreekJason, 1, kbGetBlockPosition("1234"));
      maintainUnit(cUnitTypeHeroGreekOdysseus, 1, kbGetBlockPosition("1234"));
      maintainUnit(cUnitTypeHeroGreekAchilles, 1, kbGetBlockPosition("1234"));
      maintainUnit(cUnitTypeHeroGreekPerseus, 1, kbGetBlockPosition("1234"));
      maintainUnit(cUnitTypeHeroGreekHeracles, 1, kbGetBlockPosition("1234"));
      maintainUnit(cUnitTypeHeroGreekPolyphemus, 1, kbGetBlockPosition("1234"));
      maintainUnit(cUnitTypeHeroGreekHippolyta, 1, kbGetBlockPosition("1234"));
   }
   */
}



