// *****************************************************************************
// AoMX11p2.xs - AI for xpack scenario 11, player 2 (yellow, southeast)
//
// This starts as a general-purpose AI, but limited to a handful of villagers
// and a token economy.  This AI is to wait in his corner until signalled, and 
// then run all his villagers up to the center of the map where they convert to
// the human player's control.  After that, the AI starts making a new batch
// of villagers.
/* 06/23/2003: A bevy of changes for Content Complete:
		* Fixing Block ID/Names
		* Making docks not happen
		* Delaying the start of AI activity
		* Getting rid of Age restrictions (AI now starts, from the scenario side, in Age 4)
		* Max gatherer pop changed to 15, meaning 5 villagers (15 pop)

  06/24/2003:  More changes because the gather plans illegally steal from the higher-
  priority defend plan, so the villagers don't flee reliably.  Now, this AI just creates and
  feebly defends a town.  When the signal happens, the villagers are converted to another player,
  and that player manages the fleeing action.  This AI's military units stay at home, and
  do NOT try to escort the fleeing villagers.
*/

//
// *****************************************************************************

include "AoMXaiCV.xs";      // The control variable definitions
include "AoMXai.xs";        // The whole AI complex
include "AoMXaiCVFuncs.xs"; // Control Variable set functions.


// *****************************************************************************
//
// setParameters()
//
// Do most of the control variable (cv) initial declarations here.
//
// *****************************************************************************
void setParameters(void)   // This function is called from main() before init() is run.
{
   aiEcho("Starting setParameters()");
   cvDoAutoSaves = false;              // Don't turn on the autosave rule
   cvOkToChat = false;
   cvMaxGathererPop = 15;              // 5 vills at a time
   cvMaxMilPop = 8;
   cvOkToAttack = false;
   cvOkToResign = false;
   cvOkToUseAge1GodPower = false;
   cvOkToUseAge2GodPower = false;
   cvOkToUseAge3GodPower = false;
   cvOkToUseAge4GodPower = false;
   cvPlayerToAttack = 6;
   cvWaterMap = false;
   cvTransportMap = false;
	cvDelayStart = true;

//   cvMaxAge = cAge2;                    // AI not allowed to go to age 3 or 4.
                                          
   cvPrimaryMilitaryUnit = cUnitTypeSwordsman;   // Main military unit must be Murmillo
   cvNumberMilitaryUnitTypes = 1;                // Only make one unit type, i.e. Murmillo and nothing else

   cvRushBoomSlider = 0.0;          // Balanced
   cvMilitaryEconSlider = -0.7;     // Econ bias
   cvOffenseDefenseSlider = 1.0;    // Do NOT build walls/towers
   cvSliderNoise = 0.0;    // This amount is added or subtracted to/from each slider for some game-to-game variety.

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);
}


// *****************************************************************************
//
// setOverrides()
//
// Override certain defaults here as indicated in the aomMKcv.xs file.
//
// *****************************************************************************
void setOverrides(void)    // This function is called from main() after init() is run.  Use it to 
                           // override any initial settings done in the main scripts.
{
   aiEcho("Starting setOverrides()");
	gNumBoatsToMaintain = 0;
	setTransportMap(false);
   xsDisableRule("findFish");

   // aiSetDefaultStance(cUnitStanceDefensive); // Makes military units use defensive stance.

   // gGathererTypeID = cUnitTypeDwarf;         // Use dwarves instead of villagers...but you'd have to 
                                                // modify the early economy code to get more gold.
}






// *****************************************************************************
//
// Rules section
//
// *****************************************************************************
// Add scenario-specific rules and aiFuncs here

int defendPlan = -1;

void runAway(int ignore=-1)
{
/*
	aiEcho("runAway");
   // Make a high-priority defend plan, grab everyone, run to safety.
   defendPlan =aiPlanCreate("runAway", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeAbstractVillager, 0, 200, 200);    // All vills
      aiPlanAddUnitType(defendPlan, cUnitTypeMilitary, 0, 200, 200); // All military
      aiPlanSetDesiredPriority(defendPlan, 100);                       // Max
      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, kbGetBlockPosition("17740"));
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0, 10.0);
      aiPlanSetVariableBool(defendPlan, cDefendPlanPatrol, 0, false);

      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherDistance, 0, 10.0);
      aiPlanSetInitialPosition(defendPlan, kbGetBlockPosition("17740"));
      aiPlanSetUnitStance(defendPlan, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendPlan, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanAttackTypeID, 0, true);
//      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
//      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendPlan); 
      aiEcho("**** Creating defend plan");
      xsEnableRule("defendPlanFull");
   }
*/
}


void start(int ignore=-1)
{
	setDelayStart(false);
}


/*
rule defendPlanFull  // Stop adding units after a few secs.
inactive
minInterval 20
{
   aiPlanSetNoMoreUnits(defendPlan, true);
   aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, kbGetBlockPosition("12988")); // Run to center
   xsDisableSelf();
   xsEnableRule("defendPlanDone");
      aiEcho("**** Defend plan full");
   aiEcho("Villagers in defend plan: "+aiPlanGetNumberUnits(defendPlan, cUnitTypeVillagerAtlantean));
   aiEcho("Units in defend plan: "+aiPlanGetNumberUnits(defendPlan, cUnitTypeUnit));
}


rule defendPlanDone  // Kill defend plan when all villagers are gone
inactive
minInterval 5
{
   aiEcho("Villagers in defend plan: "+aiPlanGetNumberUnits(defendPlan, cUnitTypeVillagerAtlantean));
   aiEcho("Units in defend plan: "+aiPlanGetNumberUnits(defendPlan, cUnitTypeUnit));

   if (aiPlanGetNumberUnits(defendPlan, cUnitTypeVillagerAtlantean) > 0)
      return;

   aiPlanDestroy(defendPlan);
   xsDisableSelf();
   aiEcho("**** Deleting defend plan");
}
/*
/*
rule spoofRunAway
inactive
minInterval 240
{
   aiEcho("**** Run Away is firing");

   runAway(0);
}
*/

/*
//==============================================================================
// RULE makeAndKeepWall
//==============================================================================
rule makeAndKeepWall
   minInterval 31
   inactive
{

   //If we already have a build wall plan, don't make another one.
   if(aiPlanGetIDByTypeAndVariableType(cPlanBuildWall, cBuildWallPlanWallType, cBuildWallPlanWallTypeStraight, true) >= 0)
      return;

   int wallPlanID=aiPlanCreate("makeAndKeepWall", cPlanBuildWall);
   if (wallPlanID != -1)
   {
      aiPlanSetVariableInt(wallPlanID, cBuildWallPlanWallType, 0, cBuildWallPlanWallTypeStraight);
      aiPlanSetVariableVector(wallPlanID, cBuildWallPlanWallStart, 0, kbGetBlockPosition("15615"));
      aiPlanSetVariableVector(wallPlanID, cBuildWallPlanWallEnd, 0, kbGetBlockPosition("15616"));
      aiPlanAddUnitType(wallPlanID, cUnitTypeAbstractVillager, 1, 1, 1);
      aiPlanSetVariableInt(wallPlanID, cBuildWallPlanNumberOfGates, 0, 1);
      aiPlanSetBaseID(wallPlanID, kbBaseGetMainID(cMyID));
      aiPlanSetEscrowID(wallPlanID, cMilitaryEscrowID);
      aiPlanSetDesiredPriority(wallPlanID, 100);
      aiPlanSetActive(wallPlanID, true);
   }
}
*/