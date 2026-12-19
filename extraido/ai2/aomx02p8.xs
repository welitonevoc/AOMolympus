// *****************************************************************************
//
// AoMX02p8.xs - AI file for player 8 (red, west of main enemy) in XPack scenario 2
//
// Scenario Designer: Karen Sparks
// AI Designer:  Mike Kidd
//
/* 2003/06/09:  This AI was added to the scenario today.  This is a tightly scripted AI.  
   He does not gather, does not change unit lines, and does not build, repair or rebuild.  
   He trains hoplites and/or hypaspists up to a difficulty-based pop limit, at difficulty-based
   rate.  He sends periodic raids on the HP, with a size and frequency based on difficulty.

   2003/06/10:  Made some number tweaks to attack sizes. Got rid of unused variables.
	2003/07/02:  Made some number tweaks to attack sizes and frequency.
   2003/07/09:  * Added one-line change for "last attack time" to delay first attack to around 6 min.
					 * Changed attack interval for easy, medium and hard. Lowered initial attack size for medium and hard.
   2003/07/10:  Added support for gather points from training plans in military manager.
	2003/07/13:	 Changed easy, medium, hard military pop and maximum attack sizes.
   2003/07/29:  * Added aiFunc to turn on a terminal defense-only mode.
					 * Changed radius of defend plan.

*/
// *****************************************************************************


include "aomxaiutil.xs";   // Get the utilities file
include "AOMXaiMilitaryManager.xs";

// Army control
int   gDefendPlanID = -1;
int   gExplorePlanID = -1;          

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
vector   gFinalDefend = cInvalidVector;
int      gMainBaseID = -1;



void  myrmidonSentry(string blockName=" ")
{     // Create a priority 100 defend plan to hold one myrmidon at this block's location.
   int myrmidonPlan =aiPlanCreate("Myrmidon Plan "+blockName, cPlanDefend);
   aiPlanAddUnitType(myrmidonPlan, cUnitTypeMyrmidon, 1, 1, 1);    // All unassigned mil units
   aiPlanSetDesiredPriority(myrmidonPlan, 95);                       // Over everything
   aiPlanSetVariableVector(myrmidonPlan, cDefendPlanDefendPoint, 0, kbGetBlockPosition(blockName));
   aiPlanSetVariableFloat(myrmidonPlan, cDefendPlanEngageRange, 0,1.0);
   aiPlanSetVariableBool(myrmidonPlan, cDefendPlanPatrol, 0, false);
   aiPlanSetVariableFloat(myrmidonPlan, cDefendPlanGatherDistance, 0, 1.0);
   aiPlanSetInitialPosition(myrmidonPlan, kbGetBlockPosition(blockName));
   aiPlanSetUnitStance(myrmidonPlan, cUnitStancePassive);

   aiPlanSetVariableInt(myrmidonPlan, cDefendPlanRefreshFrequency, 0, 5);
   aiPlanSetVariableInt(myrmidonPlan, cDefendPlanAttackTypeID, 0, cUnitTypeBuilding);

   aiPlanSetActive(myrmidonPlan); 
}




void main()
{
   aiEcho("Starting AOMx02p8.xs");

   /*
   gVector = kbGetBlockPosition("2215");

*/
   gBaseVec = kbGetBlockPosition("8056");
   gDefend = gBaseVec;
   gAttack = kbGetBlockPosition("8055");
   gFinalDefend = kbGetBlockPosition("11569");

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
   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerMaintainPlanID, 2,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerMaintainPlanID, 0, -1);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerMaintainPlanID, 1, -1);


   aiPlanSetNumberUserVariableValues(gLandMilitaryManager, cMilitaryManagerUnitTypes, 2,true);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 0, cUnitTypeHoplite);
   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerUnitTypes, 1, cUnitTypeHypaspist);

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
   aiPlanSetUserVariableVector(gLandMilitaryManager, cMilitaryManagerTrainGatherPoint, 0, gAttack);   // Trained units go there when created.

   aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerLastAttackTime, 0, 180);      // "Last attack" is 3 min in future, to
                                                                                                // delay first attack to around 6 min
   
   kbSetAICostWeight(cResourceGold, 1.3);
   kbSetAICostWeight(cResourceWood, 1.0);
   kbSetAICostWeight(cResourceFood, 1.5);
   kbSetAICostWeight(cResourceFavor, 10.0);

   aiEcho("Difficulty = "+aiGetWorldDifficulty());   

   switch(aiGetWorldDifficulty())      // Set up the attack control and age-up parameters
   {
   case cDifficultyEasy:     // Easy
      {
         milPop = 19;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, 120);    
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 2.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.08);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 5.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 25); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 35);         
         break;
      }
   case cDifficultyModerate:     // Moderate
      {
         milPop = 29;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, 120);    
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 3.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.08);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 10.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 15); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 25);         
         break;
      }
   case cDifficultyHard:     // Difficult
      {
         milPop = 59;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, 100);    
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 5.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.10);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 25.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 10); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 15);
         break;
      }
   case cDifficultyNightmare:     // Nightmare
      {
         milPop = 89;
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerAttackInterval, 0, 100);    
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSize, 0, 25.0);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerAttackSizeMultiplier, 0, 1.2);
         aiPlanSetUserVariableFloat(gLandMilitaryManager, cMilitaryManagerMaxAttackSize, 0, 40.0);
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 0, 7); 
         aiPlanSetUserVariableInt(gLandMilitaryManager, cMilitaryManagerTrainDelay, 1, 10);         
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

   // Create three myrmidon sentry plans
   myrmidonSentry("11579");
   myrmidonSentry("11580");
   myrmidonSentry("11581");
}


void  attack(int ignore=0)
{     // Create an overriding defend plan for the final stage of the game, prevents future attacks.
   int finalDefendPlan =aiPlanCreate("Final Defend Plan", cPlanDefend);
   aiPlanAddUnitType(finalDefendPlan, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
   aiPlanSetDesiredPriority(finalDefendPlan, 95);                       // Over everything
   aiPlanSetVariableVector(finalDefendPlan, cDefendPlanDefendPoint, 0, gFinalDefend);
   aiPlanSetVariableFloat(finalDefendPlan, cDefendPlanEngageRange, 0,40.0);
   aiPlanSetVariableBool(finalDefendPlan, cDefendPlanPatrol, 0, false);
   aiPlanSetVariableFloat(finalDefendPlan, cDefendPlanGatherDistance, 0, 26.0);
   aiPlanSetInitialPosition(finalDefendPlan, gFinalDefend);
   aiPlanSetUnitStance(finalDefendPlan, cUnitStanceDefensive);

   aiPlanSetVariableInt(finalDefendPlan, cDefendPlanRefreshFrequency, 0, 5);
   aiPlanSetNumberVariableValues(finalDefendPlan, cDefendPlanAttackTypeID, 2, true);
   aiPlanSetVariableInt(finalDefendPlan, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
   aiPlanSetVariableInt(finalDefendPlan, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

   aiPlanSetActive(finalDefendPlan); 
}
