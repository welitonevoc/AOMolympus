// *****************************************************************************
//
// AoMX06p5.xs - AI file for player 5 (burgundy, southeast) in XPack scenario 6
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
/* 2003/06/09:  A tightly scripted AI.  Uses unlimited resources to train
   toxotes and hoplites to a difficulty-based level at a difficulty-based rate.
   Periodically launches attacks at the human player, maintaining a reserve of 
   defensive units.
*/
// *****************************************************************************


include "aomxaiutil.xs";   // Get the utilities file
include "AOMXaiMilitaryManager.xs";

// Army control
int   gDefendPlanID = -1;
int   gExplorePlanID = -1;          

// The following are set in main() based on difficulty level.
int      gNextAttackTime = 780;   // Time of next attack.
int      gAttackInterval = 180;   // Wait this long between attacks.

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
vector   gAttack = cInvalidVector;
vector   gDefend = cInvalidVector;

int      gMainBaseID = -1;








void main()
{
   aiEcho("Starting AOMx06p5.xs");

   /*
   gVector = kbGetBlockPosition("2215");

*/
   gBaseVec = kbGetBlockPosition("1232");
   gDefend = gBaseVec;
   gAttack = kbGetBlockPosition("1232");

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


   gMainBaseID = initMainBase(gBaseVec, 50.0);
//   initEcon();

   gLandMilitaryManager = initMilitaryManager(true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerLastAttackTime, 0, 420);   // Pretend "last attack" was at 7 min 

   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumUnitTypes, 0, 2);
   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerMaintainPlanID, 2,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerMaintainPlanID, 0, -1);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerMaintainPlanID, 1, -1);


   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerUnitTypes, 2,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 0, cUnitTypeToxotes);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 1, cUnitTypeHoplite);

   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerTrainDelay, 2,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 10); 
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 20);
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 2, 30);

   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerNumBuildings, 1,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 0, -1); 
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 1, -1);
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumBuildings, 2, 1);

   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitPicker, 0, -1);  // No unit picker
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitPickerFrequency, 0, 60);

   aiPlanSetUserVariableVector(gLandMilitaryManager, cMilitaryManagerAttackGatherPoint, 0, gAttack);

   
   kbSetAICostWeight(cResourceGold, 1.3);
   kbSetAICostWeight(cResourceWood, 1.0);
   kbSetAICostWeight(cResourceFood, 1.5);
   kbSetAICostWeight(cResourceFavor, 10.0);

   aiEcho("Difficulty = "+aiGetWorldDifficulty());   

   switch(aiGetWorldDifficulty())      // Set up the attack control and age-up parameters
   {
   case cDifficultyEasy:     // Easy
      {
         milPop = 40;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, -1);   //Do not attack. Jeff 7-22-03 
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 4.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.2);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 8.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 30); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 45);         
         break;
      }
   case cDifficultyModerate:     // Moderate
      {
         milPop = 60;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, -1);    //Do not attack. Jeff 7-22-03
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 6.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.2);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 13.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 20); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 30);         
         break;
      }
   case cDifficultyHard:     // Difficult
      {
         milPop = 80;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, -1);    //Do not attack. Jeff 7-22-03
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 10.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.2);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 20.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 15); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 20);
         break;
      }
   case cDifficultyNightmare:     // Nightmare
      {
         milPop = 100;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, -1);    //Do not attack. Jeff 7-22-03
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 15.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.2);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 30.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 10); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 12);         
         break;
      }
   }

   aiSetMilitaryPop(milPop);
   aiEcho("Military pop cap is now "+aiGetMilitaryPop());
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 0, cUnitTypeMyrmidon);
//   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumToMaintain, 0, milPop);

   // Make defend plan
   defendPlan =aiPlanCreate("Defend Plan", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(defendPlan, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, gDefend);
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0,70.0);
      aiPlanSetVariableBool(defendPlan, cDefendPlanPatrol, 0, false);
      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherDistance, 0, 30.0);
      aiPlanSetInitialPosition(defendPlan, gBaseVec);
      aiPlanSetUnitStance(defendPlan, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendPlan, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanAttackTypeID, 2, true);
      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendPlan); 
      aiEcho("Creating defend plan");
   }

}


rule useRestoration
   minInterval 5
   active
{
   // look for a group of 6 enemy units, at my main army's location
   int   attackArmyID = -1;

   attackArmyID = aiPlanGetVariableInt(gLandMilitaryManager, cMilitaryManagerLastAttackPlan, 0);

   vector pVec = aiPlanGetLocation(attackArmyID);
   if (aiPlanGetNumberUnits(attackArmyID, cUnitTypeUnit) < 6)
      return;     // Skip it if I don't have 6 units there.

   static int tempQuery = -1;
   if (tempQuery < 0)
   {  // Doesn't exist, set it up
      tempQuery = kbUnitQueryCreate("useRestoration");

      if ( configQuery(tempQuery, cUnitTypeUnit, -1, cUnitStateAlive, 1, pVec, true, 30) == false)
         return;  
   }
   else
      kbUnitQuerySetPosition(tempQuery, pVec); // Because pVec changes as army moves
   kbUnitQueryResetResults(tempQuery);
   int targetCount = kbUnitQueryExecute(tempQuery);  

   if (targetCount < 4)
      return;     // Skip it if he has 3 or fewer units there.

   aiEcho("Using Restoration");
   if ( aiCastGodPowerAtPosition(cTechRestoration, pVec) == true)
   {
      aiEcho("Deactivating UseRestoration");
      xsDisableSelf();
      xsEnableRule("useBronze");
   }
}


rule useBronze 
   minInterval 5
   inactive
{
   // look for a group of 6 enemy units, at my main army's location
   int   attackArmyID = -1;

   attackArmyID = aiPlanGetVariableInt(gLandMilitaryManager, cMilitaryManagerLastAttackPlan, 0);

   vector pVec = aiPlanGetLocation(attackArmyID);
   if (aiPlanGetNumberUnits(attackArmyID, cUnitTypeUnit) < 6)
      return;

   static int tempQuery = -1;
   if (tempQuery < 0)
   {  // Doesn't exist, set it up
      tempQuery = kbUnitQueryCreate("useBronze");

      if ( configQuery(tempQuery, cUnitTypeUnit, -1, cUnitStateAlive, 1, pVec, true, 30) == false)
         return;
   }
   else
      kbUnitQuerySetPosition(tempQuery, pVec); // Because pVec changes as army moves
   kbUnitQueryResetResults(tempQuery);
   int targetCount = kbUnitQueryExecute(tempQuery);  

   if (targetCount < 4)
      return;

   aiEcho("Using Bronze");
   if ( aiCastGodPowerAtPosition(cTechBronze, pVec) == true)
   {
      aiEcho("Deactivating UseBronze");
      xsDisableSelf();
   }
}