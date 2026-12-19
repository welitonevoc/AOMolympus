// *****************************************************************************
//
// AoMX05p2.xs - AI file for player 2 (Ra/Red north) in XPack scenario 5
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
// 2003/04/29:  This is a general-purpose AI, one of three that "own" special
// relics that the human player will try to grab.  He is limited to age 2, and 
// is an aggressive rusher.
//
// *****************************************************************************

// *****************************************************************************
//
// Use this file's name in ai XML files to choose this personality. 
// 
// Make a copy of this file for each AI player in each scenario
// if you want to use the general-purpose AI for that player.  DO NOT make
// changes to the original copies of the other files, as they may be updated in the future.
// 
// You may edit copies of this file.  Typically, this will be done three ways.
//
// First, you may want to set parameters before the AI starts up.  For example,
// a line below would tell the AI to make Toxotes as the main unit if the
// comment slashes were removed.  The setParameters() function runs before the
// AI files do most of their initial setup work.
//
// Second, you may want to override some specific initial decisions made by the 
// AI at startup.  This is done in the setOverrides() function.  One of the 
// commented-out lines shows how to force the AI to use dwarves instead of 
// norse villagers, although that would not be good to do "as is" because the
// economy would not have enough gold without further adjustment.
//
// Finally, you could add rules at the bottom.  For example, the commented-out
// okToAgeUp rule below would set remove the age-upgrade restriction at the 20 
// minute mark.
//
// Review aomXcv.xs to see which control variables are provided, and how and
// where to use them.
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
   cvOkToResign = false;               // Don't allow me to surrender

//   cvMaxTradePop = 10;                  // Use no more than 10 trade carts

//   cvMaxAge = cAge2;                    // AI not allowed to go to age 3 or 4.
                                          // See example rule below.

//   cvPrimaryMilitaryUnit = cUnitTypeToxotes;     // Main military unit must be toxotes
//   cvNumberMilitaryUnitTypes = 1;                // Only make one unit type, i.e. toxotes and nothing else

   cvRushBoomSlider = 0.8;          // Serious rusher

   cvMilitaryEconSlider = 0.8;      // Heavy mil emphasis

   cvOffenseDefenseSlider = 1.0;    // All offense, all the time 

   cvSliderNoise = 0.0;    // This amount is added or subtracted to/from each slider for some game-to-game variety.

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

   cvOkToChat = false;
   cvOkToGatherRelics = false;
   cvMaxAge = cAge3;
   cvAge2GodChoice = cTechAge2Bast;
//   cvOkToUseAge2GodPower = false;      // We'll do eclipse manually
   cvPlayerToAttack = 1;               // We just hate player 1
   kbSetPlayerHandicap(cMyID, 0.80 * kbGetPlayerHandicap(cMyID));    // Adjust to 80% of normal
   
   switch(aiGetWorldDifficulty())
   {
   case cDifficultyEasy:
      {
         cvMaxMilPop = 11;
         break;
      }
   case cDifficultyModerate:
      {
         cvMaxMilPop = 20;
         break;
      }
   case cDifficultyHard:
      {
         cvMaxMilPop = 27;
         break;
      }
   case cDifficultyNightmare:
      {
         cvMaxMilPop = 60;
         break;
      }
   }
}


// *****************************************************************************
//
// setOverrides()
//
// Override certain defaults here as indicated in the aomxcv.xs file.
//
// *****************************************************************************
void setOverrides(void)    // This function is called from main() after init() is run.  Use it to 
                           // override any initial settings done in the main scripts.
{
   aiEcho("Starting setOverrides()");

   gNumBoatsToMaintain = 2;   // Only 2 fishing spots

   // Add maintain plan for 3 priests, create 2 extra explore plans
   createSimpleMaintainPlan(cUnitTypePriest, 3, true, kbBaseGetMainID(cMyID));
	int extraExplore1=aiPlanCreate("Explore_Extra1", cPlanExplore);
   if (extraExplore1 >= 0)
   {
      aiPlanAddUnitType(extraExplore1, gLandScout, 1, 1, 1);

      aiPlanSetEscrowID(extraExplore1, cEconomyEscrowID);
      aiPlanSetVariableFloat(extraExplore1, cExplorePlanLOSMultiplier, 0, 1.7);
      aiPlanSetInitialPosition(extraExplore1, kbBaseGetLocation(cMyID,kbBaseGetMainID(cMyID)));
      aiPlanSetVariableBool(extraExplore1, cExplorePlanCanBuildLOSProto, 0, true);
      aiPlanSetActive(extraExplore1);
   }
	int extraExplore2=aiPlanCreate("Explore_Extra2", cPlanExplore);
   if (extraExplore2 >= 0)
   {
      aiPlanAddUnitType(extraExplore2, gLandScout, 1, 1, 1);

      aiPlanSetEscrowID(extraExplore2, cEconomyEscrowID);
      aiPlanSetVariableFloat(extraExplore2, cExplorePlanLOSMultiplier, 0, 1.7);
      aiPlanSetInitialPosition(extraExplore2, kbBaseGetLocation(cMyID,kbBaseGetMainID(cMyID)));
      aiPlanSetVariableBool(extraExplore2, cExplorePlanCanBuildLOSProto, 0, true);
      aiPlanSetActive(extraExplore2);
   }

   // Add a maintain plan for sphinxes equal to difficulty
   createSimpleMaintainPlan(cUnitTypeSphinx, aiGetWorldDifficulty(), false, kbBaseGetMainID(cMyID));
}






// *****************************************************************************
//
// Rules section
//
// *****************************************************************************
// Add scenario-specific rules and aiFuncs here

void  wimpy(int ignore=0)
{
   kbSetPlayerHandicap(cMyID, 0.10 * kbGetPlayerHandicap(cMyID));    // Adjust to 10% of normal
}


void relicGone(int ignore = 0)      // Called by trigger when AI player loses his relic
{
   xsDisableRule("SpecialBronze");
}



rule SpecialBronze      // Casts bronzes as needed until disabled
active
minInterval 5
{
   if (kbGetAge() < cAge2)
      return;

   static int lastCastTime = -120000;  // Used to prevent casting more than once in 2 min
   static int enemyQuery = -1;

   if (enemyQuery < 0)
   {
      enemyQuery = kbUnitQueryCreate("Special bronze enemy query");
      if (enemyQuery < 0)
         return;
      kbUnitQuerySetPlayerID(enemyQuery, 1);
      kbUnitQuerySetUnitType(enemyQuery, cUnitTypeUnit);
      kbUnitQuerySetState(enemyQuery, cUnitStateAlive);
      kbUnitQuerySetMaximumDistance(enemyQuery, 20.0);
   }



   if(gMostRecentAttackPlanID < 0)      // No attack plan yet
      return;

   if(aiPlanGetState(gMostRecentAttackPlanID) >= cPlanStateGather)   // Not dead, done, etc.
   {
      // Check location, # my units, # enemy units, and time.  If all add up, use bronze at plan location
      int myArmySize = aiPlanGetNumberUnits(gMostRecentAttackPlanID, cUnitTypeUnit);
      if (myArmySize < 4)
         return;

      int enemyArmySize = 0;
      kbUnitQuerySetPosition(enemyQuery, aiPlanGetLocation(gMostRecentAttackPlanID));
      kbUnitQueryResetResults(enemyQuery);
      enemyArmySize = kbUnitQueryExecute(enemyQuery);
      if (enemyArmySize < 4)
         return;

      if ( (xsGetTime() - lastCastTime) < 120000 )
         return;

      aiCastGodPowerAtPosition(cTechBronzeWeapons, aiPlanGetLocation(gMostRecentAttackPlanID));
      lastCastTime = xsGetTime();
   }
}

