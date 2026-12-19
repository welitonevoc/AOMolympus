// *****************************************************************************
//
// AoMX01p6.xs - AI file for player 6 (yellow/center) in XPack scenario 1
//
// Scenario Designer: Joe Gillum
// AI Designer:  Mike Kidd
//
// 2003/05/22:  This is a tightly scripted AI.  He does not gather, does not
// change unit lines, and does not build, repair or rebuild.  He trains ulfsarks
// up to a difficulty-based pop limit, and a difficulty-based rate.  He does
// not attack, but aggressively defends the center region of the map.
/*
   2003/07/28:  Cut and pasted bulk of player 3 file, to let this ulfark player
   do occasional raids.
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
int      gNextAttackTime = 300000;   // Time of next attack
int      gAttackInterval = 300000;   // Wait this long between attacks

int      defendPlan = -1;
int      defendInterval = -1;       // How often should defend plan move?
int      defendLastMoveTime = -1;

int      milPop = 30;              // Max military pop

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
   aiEcho("Starting AOMx01p3.xs");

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
   gBaseVec = kbGetBlockPosition("3618");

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
   case 0:     // Easy
      {
         milPop = 8;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, 330);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 1.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 1.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 60); 
         break;
      }
   case 1:     // Moderate
      {
         milPop = 16;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, 220);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 2.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.15);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 4.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 20); 
         break;
      }
   case 2:     // Difficult
      {
         milPop = 24;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, 150);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 4.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.15);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 9.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 15); 
         break;
      }
   case 3:     // Nightmare
      {
         milPop = 36;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, 110);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 6.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.15);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 12.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 10); 
         break;
      }
   }

   aiSetMilitaryPop(milPop);
   aiEcho("Military pop cap is now "+aiGetMilitaryPop());
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitPicker, 0, -1);  // Don't use UP
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 0, cUnitTypeUlfsark);
   aiPlanSetUserVariableVector(gLandMilitaryManager, cMilitaryManagerTrainGatherPoint, 0, kbGetBlockPosition("4507"));
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerNumToMaintain, 0, milPop);

   // Make defend plan
   defendPlan =aiPlanCreate("Defend Plan", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(defendPlan, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, gBaseVec);
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0, 30.0);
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






//==============================================================================
// RULE: fishing
//==============================================================================
rule fishing
   minInterval 30
   active
{

	//Get the closest water area.  if there isn't one, we can't fish.
	static int areaID=-1;
	if (areaID == -1)
		areaID=kbAreaGetClosetArea(kbBaseGetLocation(cMyID, kbBaseGetMainID(cMyID)), cAreaTypeWater);
	if (areaID == -1)
	{
		aiEcho("Can't fish on this map, no water.");
		xsDisableSelf();
		return;
	}
   aiEcho("Closest water area is "+areaID+", centered at "+kbAreaGetCenter(areaID));
	
   //Get our fish gatherer.
	int fishGatherer=kbTechTreeGetUnitIDTypeByFunctionIndex(cUnitFunctionFish,0);

	//Create the fish plan.
	int fishPlanID=aiPlanCreate("FishPlan", cPlanFish);
	if (fishPlanID >= 0)
	{
		aiEcho("Starting up the fishing plan.  Will fish when I find fish.");
      aiPlanSetDesiredPriority(fishPlanID, 52);
		aiPlanSetVariableVector(fishPlanID, cFishPlanLandPoint, 0, kbBaseGetLocation(cMyID, kbBaseGetMainID(cMyID)));
		//If you don't explicitly set the water point, the plan will find one for you.
      aiPlanSetVariableVector(fishPlanID, cFishPlanWaterPoint, 0, kbAreaGetCenter(areaID));
      aiPlanSetVariableBool(fishPlanID, cFishPlanAutoTrainBoats, 0, true);
		aiPlanSetEscrowID(fishPlanID, cEconomyEscrowID);
		aiPlanAddUnitType(fishPlanID, fishGatherer, 2, 4, 4);
      aiPlanSetVariableFloat(fishPlanID, cFishPlanMaximumDockDist, 0, 500.0);
		aiPlanSetActive(fishPlanID);
	}

	xsDisableSelf();
}