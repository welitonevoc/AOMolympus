// *****************************************************************************
//
// AoMX01p7.xs - AI file for player 7 (dark purple/east) in XPack scenario 1
//
// Scenario Designer: Joe Gillum
// AI Designer:  Mike Kidd
//
// 2003/05/22:  This is a tightly scripted AI.  He does not gather, does not
// change unit lines, and does not build, repair or rebuild.  He trains TAs and huskies
// up to a difficulty-based pop limit, and a difficulty-based rate.  He does
// not attack, but aggressively defends the center region of the map.  He uses
// two different defend plans, one wide-radius, one tight.
//
// *****************************************************************************


include "aomxaiutil.xs";   // Get the utilities file
include "AOMXaiMilitaryManager.xs";

// Army control
int   gLastAttackPlanID = -1;       // Used to find "my army" for god power position info
int   gDefendPlanID = -1;
int   gExplorePlanID = -1;          

// The following are set in main() based on difficulty level.
int      gNextAttackTime = 240000;   // Time of next attack
int      gAttackInterval = 240000;   // Wait this long between attacks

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
   aiEcho("Starting AOMx01p7.xs");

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
   gBaseVec = kbGetBlockPosition("3617");

   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiRandSetSeed();
   kbSetTownLocation(gBaseVec);
   aiSetAttackResponseDistance(20.0);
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

   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumUnitTypes, 0, 2);
   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerUnitTypes, 2, true);

   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerTrainDelay, 2, true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 5); 
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 10);
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 2, 30);

   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerNumBuildings, 2, true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 0, 0); 
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 1, 0);
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 2, 1);

   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitPickerFrequency, 0, 60);


   
   kbSetAICostWeight(cResourceGold, 1.3);
   kbSetAICostWeight(cResourceWood, 1.0);
   kbSetAICostWeight(cResourceFood, 1.5);
   kbSetAICostWeight(cResourceFavor, 10.0);

   aiEcho("Difficulty = "+aiGetWorldDifficulty());   

   switch(aiGetWorldDifficulty())      // Set up the attack control and age-up parameters
   {
   case 0:     // Easy
      {
         milPop = 16;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 8); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 8);
         break;
      }
   case 1:     // Moderate
      {
         milPop = 25;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 7); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 7);
         break;
      }
   case 2:     // Difficult
      {
         milPop = 40;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 5); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 5);
         break;
      }
   case 3:     // Nightmare
      {
         milPop = 60;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 1); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 0);
         break;
      }
   }

   aiSetMilitaryPop(milPop);
   aiEcho("Military pop cap is now "+aiGetMilitaryPop());
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitPicker, 0, -1);  // Don't use UP
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 0, cUnitTypeThrowingAxeman);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 1, cUnitTypeHuskarl);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumToMaintain, 0, milPop/2);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumToMaintain, 1, milPop/2);

   // Make defend plan
   defendPlan =aiPlanCreate("Defend Plan", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(defendPlan, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, gBaseVec);
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0, 50.0);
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


      // and another
   int defendPlan2 =aiPlanCreate("Defend Plan2", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan2, cUnitTypeThrowingAxeman, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(defendPlan2, 20);                       // above other defend plan
      aiPlanSetVariableVector(defendPlan2, cDefendPlanDefendPoint, 0, gBaseVec);
      aiPlanSetVariableFloat(defendPlan2, cDefendPlanEngageRange, 0, 100.0);
      aiPlanSetVariableBool(defendPlan2, cDefendPlanPatrol, 0, false);
      aiPlanSetVariableFloat(defendPlan2, cDefendPlanGatherDistance, 0, 20.0);
      aiPlanSetInitialPosition(defendPlan2, gBaseVec);
      aiPlanSetUnitStance(defendPlan2, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendPlan2, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendPlan2, cDefendPlanAttackTypeID, 2, true);
      aiPlanSetVariableInt(defendPlan2, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(defendPlan2, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendPlan2); 
      aiEcho("Creating defend plan");
   }


}





//==============================================================================
// RULE makeAndKeepWall
//==============================================================================
rule makeAndKeepWall
   minInterval 31
   active
{

   //If we already have a build wall plan, don't make another one.
   if(aiPlanGetIDByTypeAndVariableType(cPlanBuildWall, cBuildWallPlanWallType, cBuildWallPlanWallTypeStraight, true) >= 0)
      return;

   int wallPlanID=aiPlanCreate("makeAndKeepWall", cPlanBuildWall);
   if (wallPlanID != -1)
   {
      aiPlanSetVariableInt(wallPlanID, cBuildWallPlanWallType, 0, cBuildWallPlanWallTypeStraight);
      aiPlanSetVariableVector(wallPlanID, cBuildWallPlanWallStart, 0, kbGetBlockPosition("3615"));
      aiPlanSetVariableVector(wallPlanID, cBuildWallPlanWallEnd, 0, kbGetBlockPosition("3616"));
      aiPlanAddUnitType(wallPlanID, cUnitTypeAbstractInfantry, 1, 3, 3);
      aiPlanSetVariableInt(wallPlanID, cBuildWallPlanNumberOfGates, 0, 2);
      aiPlanSetBaseID(wallPlanID, kbBaseGetMainID(cMyID));
      aiPlanSetEscrowID(wallPlanID, cMilitaryEscrowID);
      aiPlanSetDesiredPriority(wallPlanID, 100);
      aiPlanSetActive(wallPlanID, true);
   }
}
