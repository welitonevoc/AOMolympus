// *****************************************************************************
//
// AoMX03p2.xs - AI file for player 2 (Zeus/Red main opponent) in XPack scenario 3
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
// 2003/05/14:  This is a tightly scripted AI, it doesn't use the general-purpose
// AI files.  It uses resources from owned plenty vaults to create armies.
// It maintains a defend plan which is periodically moved to a plenty vault to 
// simulate a geographically-based attack.
//
// 2003/06/02:  Added restoration god power.  Will fire when defend plan has > 5 
// units in it, and more than 5 enemies are within 20 meters of the plan's location.
/*
   2003/07/30:  Made changes to prevent the AI from choosing the temple nearest
   the player in the first 10 minutes.
*/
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
int      numTargets = 5;            // How many of the 5 Plenty Vaults will the AI go after?

vector   gTempleRedSafe = cInvalidVector;
vector   gTempleNorthWoods = cInvalidVector;
vector   gTemplePurpleSafe = cInvalidVector;
vector   gTempleCenterNorth = cInvalidVector;
vector   gTempleCenterSouth = cInvalidVector;
vector   gTempleCenterEast = cInvalidVector;
vector   gTempleCavern = cInvalidVector;
vector   gTempleIsland = cInvalidVector;

vector   gBaseVec = cInvalidVector;

int      gMainBaseID = -1;








void main()
{
   aiEcho("Starting AOMx03p2.xs");

   gTempleRedSafe = kbGetBlockPosition("2215");
   gTempleNorthWoods = kbGetBlockPosition("2216");
   gTemplePurpleSafe = kbGetBlockPosition("2217");
   gTempleCenterNorth = kbGetBlockPosition("2218");
   gTempleCenterSouth = kbGetBlockPosition("2219");
   gTempleCenterEast = kbGetBlockPosition("2223");
   gTempleCavern = kbGetBlockPosition("2220");
   gTempleIsland = kbGetBlockPosition("2221");

   gBaseVec = kbGetBlockPosition("2222");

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
         defendInterval = 240;
         milPop = 30;
         numTargets = 3;
         break;
      }
   case 1:     // Moderate
      {
         defendInterval = 180;
         milPop = 60;
         numTargets = 4;
         break;
      }
   case 2:     // Difficult
      {
         defendInterval = 110;
         milPop = 100;
         numTargets = 5;
         break;
      }
   case 3:     // Nightmare
      {
         defendInterval = 90;
         milPop = 160;
         numTargets = 5;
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
}





// Defend movement rule
// Check time interval
// If time, select new destination
// Set center of defend plan
rule defendMove
active
minInterval 10
{
   int timeElapsed = (xsGetTime()/1000) - defendLastMoveTime;
   if (timeElapsed < defendInterval)
      return;

   int randLimit = 0;
   if (xsGetTime() < 10*60*1000)
      randLimit = 4;    // In first 10 minutes, avoid the south central temple.
   else
      randLimit = 5;    // After 10 min, try anything.

   vector dest = cInvalidVector;
   // Choose a destination from the following:
   /*
      vector   gTempleRedSafe = cInvalidVector;
      vector   gTempleNorthWoods = cInvalidVector;
      vector   gTemplePurpleSafe = cInvalidVector;
      vector   gTempleCenterNorth = cInvalidVector;
      vector   gTempleCenterSouth = cInvalidVector;
      vector   gTempleCenterEast = cInvalidVector;
      vector   gTempleCavern = cInvalidVector;
      vector   gTempleIsland = cInvalidVector;
   skip PurpleSafe and Island, and redSafe
   */
   switch(aiRandInt(randLimit))
   {
   case 0:
      {
      dest = gTempleNorthWoods;
      aiEcho("  Over the river and through the woods.");
      break;
      }
   case 1:
      {
      dest = gTempleCenterNorth;
      aiEcho("  Get out, you hoser!");
      break;
      }
   case 2:
      {
      dest = gTempleCenterEast;
      aiEcho("  Time to head back east."); 
      break;
      }
   case 3:
      {
      dest = gTempleCavern;
      aiEcho("  Spelunking!");
      break;
      }
   case 4:
      {
      dest = gTempleCenterSouth;
      aiEcho("  Y'all look out now.");
      break;
      }
   }

   aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, dest);
   defendLastMoveTime = xsGetTime()/1000;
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