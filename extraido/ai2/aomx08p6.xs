// *****************************************************************************
//
// AoMX08p6.xs - AI file for player 6 (Green/Ra ally) in XPack scenario 8
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
// 2003/05/07:  Very simple...no attacking, limited to age 2, just sit back and 
// act as a trade partner for the human player.  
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

   cvRushBoomSlider = -0.8;          // Boomer
   cvMilitaryEconSlider = -0.8;      // Heavy econ emphasis

   cvOffenseDefenseSlider = -0.8;    // Defensive

   cvSliderNoise = 0.2;    // Some variability

   cvOkToBuildWalls = false; // Don't allow me to build walls.  Jeff gave me all the walls I need.

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

   cvRandomMapName = "savannah";  // No fishing or walling 

   cvOkToAttack = false;         // Defense only
   cvOkToChat = false;
   cvOkToGatherRelics = false;
   cvAge2GodChoice = cTechAge2Ptah;
   cvAge3GodChoice = cTechAge3Hathor;
   cvMaxAge = cAge2;             // Keep me in Age 2 so I can't build Migdols
   cvMaxMilPop = 18;
   cvOkToUseAge1GodPower = false;      
   cvOkToUseAge2GodPower = false;      
   cvOkToUseAge3GodPower = false;      
   cvOkToUseAge4GodPower = false;      
   kbSetPlayerHandicap(cMyID, 0.70 * kbGetPlayerHandicap(cMyID));    // Adjust to 70% of normal

/*
   switch(aiGetWorldDifficulty())
   {
   case cDifficultyEasy:
      {
         cvMaxMilPop = 10;
         break;
      }
   case cDifficultyModerate:
      {
         cvMaxMilPop = 18;
         break;
      }
   case cDifficultyHard:
      {
         cvMaxMilPop = 30;
         break;
      }
   case cDifficultyNightmare:
      {
         cvMaxMilPop = 60;
         break;
      }
   }
*/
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
}






// *****************************************************************************
//
// Rules section
//
// *****************************************************************************
// Add scenario-specific rules and aiFuncs here



rule uberDefense
active
minInterval 60
{
   // Create the uber-defend plan
   static int uberDefend = -1;

   if (uberDefend < 0)
      uberDefend = aiPlanCreate("Uber defend plan", cPlanDefend);

   if (uberDefend < 0)
      return;

 
   aiPlanSetVariableVector(uberDefend, cDefendPlanDefendPoint, 0, kbGetBlockPosition("3370"));
   aiPlanSetVariableFloat(uberDefend, cDefendPlanEngageRange, 0, 65.0);
   aiPlanSetVariableInt(uberDefend, cDefendPlanRefreshFrequency, 0, 30);
   aiPlanSetVariableFloat(uberDefend, cDefendPlanGatherDistance, 0, 20.0);
   aiPlanSetUnitStance(uberDefend, cUnitStanceDefensive);

   
   aiPlanSetNumberVariableValues(uberDefend, cDefendPlanAttackTypeID, 2, true);
   aiPlanSetVariableInt(uberDefend, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
   aiPlanSetVariableInt(uberDefend, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

   aiPlanAddUnitType(uberDefend, cUnitTypeLogicalTypeLandMilitary, 0, 200, 200);
   aiPlanSetDesiredPriority(uberDefend, 80);    // High
   aiPlanSetActive(uberDefend);

   xsDisableSelf();
}

rule killLandScout
active
minInterval 30     // Scout plan created at 1 sec by rule
{
   //Kill explore plan because of performance problems on this map.
   aiEcho("Killing land scout plan, return value is "+aiPlanDestroy(gLandExplorePlanID));
   xsDisableSelf();
}