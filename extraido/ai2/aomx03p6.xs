//*****************************************************************************
//
// AoMX03p6.xs - AI file for player 6 (Purple minor opponent) in XPack scenario 3
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
// 2003/05/20:  This is a tightly scripted AI, it doesn't use the general-purpose
// AI files.  It uses resources from owned plenty vaults to create armies.
// It maintains a defend plan which patrols around its town
//
// 2003/06/02:  Added restoration god power.  Will fire when defend plan has > 5 
// units in it, and more than 5 enemies are within 20 meters of the plan's location.
//
// *****************************************************************************


include "aomxaiutil.xs";   // Get the utilities file
include "AOMXaiMilitaryManager.xs";

// Army control
int   gLastAttackPlanID = -1;       // Used to find "my army" for god power position info
int   gDefendPlanID = -1;
int   gExplorePlanID = -1;          

// The following are set in main() based on difficulty level.
int      gNextAttackTime = 240000;   // Will be adjusted for the wakeup time
int      gAttackInterval = 240000;   // Wait this long between attacks

int      defendPlan = -1;
int      defendInterval = 120;       // How often should defend plan move?
int      defendLastMoveTime = -1;

int      milPop = 100;              // Max military pop

vector   gTemplePurpleSafe = cInvalidVector;

vector   gBaseVec = cInvalidVector;

int      gMainBaseID = -1;








void main()
{
   aiEcho("Starting AOMx03p6.xs");


   gTemplePurpleSafe = kbGetBlockPosition("2217");

   gBaseVec = gTemplePurpleSafe;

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

   aiEcho("Difficulty = "+aiGetWorldDifficulty());   

   switch(aiGetWorldDifficulty())      // Set up the attack control and age-up parameters
   {
   case 0:     // Easy
      {
         milPop = 20;
         break;
      }
   case 1:     // Moderate
      {
         milPop = 40;
         break;
      }
   case 2:     // Difficult
      {
         milPop = 60;
         break;
      }
   case 3:     // Nightmare
      {
         milPop = 120;
         break;
      }
   }




   aiSetMilitaryPop(milPop);
   aiEcho("Military pop cap is now "+aiGetMilitaryPop());
   gMainBaseID = initMainBase(gBaseVec, 70.0);
//   initEcon();

   gLandMilitaryManager = initMilitaryManager(true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumUnitTypes, 0, 3);
   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerTrainDelay, 3,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 10); 
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 20);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 2, 30);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitPickerFrequency, 0, 60);

   kbSetAICostWeight(cResourceGold, 1.3);
   kbSetAICostWeight(cResourceWood, 1.0);
   kbSetAICostWeight(cResourceFood, 1.5);
   kbSetAICostWeight(cResourceFavor, 10.0);


   // Make defend plan
   defendPlan =aiPlanCreate("Defend Plan", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(defendPlan, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, gBaseVec);
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0,50.0);

      aiPlanSetVariableBool(defendPlan, cDefendPlanPatrol, 0, true);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanPatrolWaypoint, 5, true);
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 0, gBaseVec);
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 1, kbGetBlockPosition("2293"));
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 2, kbGetBlockPosition("2294"));
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 3, kbGetBlockPosition("2295"));
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 4, kbGetBlockPosition("2296"));
      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherPercentage, 0, 0.70);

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
}




rule restoration
active
minInterval 3
{
   static int   queryID = -1;
   int count = -1;

   if (aiPlanGetNumberUnits(defendPlan, cUnitTypeUnit) < 5)
      return;

   if (queryID <= 0)
	{
      queryID = kbUnitQueryCreate("enemyQuery");
		kbUnitQuerySetPlayerID(queryID, 1);         
  		kbUnitQuerySetUnitType(queryID, cUnitTypeMilitary);   
      kbUnitQuerySetState(queryID, cUnitStateAlive);
      kbUnitQuerySetPosition(queryID, aiPlanGetLocation(defendPlan));

	}
   kbUnitQuerySetPosition(queryID, aiPlanGetLocation(defendPlan));
   kbUnitQuerySetMaximumDistance(queryID, 20.0);

   kbUnitQueryResetResults(queryID);

   if (kbUnitQueryExecute(queryID) < 5)
      return;     // Not enough enemies

   aiCastGodPowerAtPosition(cTechRestoration, aiPlanGetLocation(defendPlan));
   aiEcho("Invoking restoration at "+aiPlanGetLocation(defendPlan));
   xsDisableSelf();

}
