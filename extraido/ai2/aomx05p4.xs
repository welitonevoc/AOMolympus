// *****************************************************************************
//
// AoMX05p4.xs - AI file for player 4 (Yellow/Set South) in XPack scenario 5
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
// 2003/05/04:  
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

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

   cvRandomMapName = "savannah";  // No fishing or walling for this guy

   cvOkToAttack = false;         // Defense only
   cvOkToChat = false;
   cvOkToGatherRelics = false;
   cvAge2GodChoice = cTechAge2Ptah;
   cvAge3GodChoice = cTechAge3Sekhmet;
   cvAge4GodChoice = cTechAge4Thoth;
   cvOkToUseAge1GodPower = false;      // We'll do vision via rules
   cvOkToUseAge2GodPower = true;      
   cvOkToUseAge3GodPower = true;       // Citadel as usual
   cvOkToUseAge4GodPower = false;      // Meteor manual
   cvPlayerToAttack = 1;               // We just hate player 1
   kbSetPlayerHandicap(cMyID, 0.50 * kbGetPlayerHandicap(cMyID));    // Adjust to 50% of normal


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
         cvMaxMilPop = 50;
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

   gNumBoatsToMaintain = 0;   
   gBuildWalls = false;
   xsDisableRule("buildWalls");
   aiPlanDestroy(gWallPlanID);
   xsDisableRule("fillInWallGaps");
   xsDisableRule("NavalGoalMonitor");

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

 
   aiPlanSetVariableVector(uberDefend, cDefendPlanDefendPoint, 0, kbBaseGetLocation(cMyID, kbBaseGetMainID(cMyID)));
   aiPlanSetVariableFloat(uberDefend, cDefendPlanEngageRange, 0, 100.0);
   aiPlanSetVariableInt(uberDefend, cDefendPlanRefreshFrequency, 0, 30);
   aiPlanSetVariableFloat(uberDefend, cDefendPlanGatherDistance, 0, 50.0);
   aiPlanSetUnitStance(uberDefend, cUnitStanceDefensive);

   
   aiPlanSetNumberVariableValues(uberDefend, cDefendPlanAttackTypeID, 2, true);
   aiPlanSetVariableInt(uberDefend, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
   aiPlanSetVariableInt(uberDefend, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

   aiPlanAddUnitType(uberDefend, cUnitTypeLogicalTypeLandMilitary, 0, 200, 200);
   aiPlanSetDesiredPriority(uberDefend, 80);    // High
   aiPlanSetActive(uberDefend);

   xsDisableSelf();
}



rule vision    // Fire at the location of any unit after 4 min
active
minInterval 7
{
   if (xsGetTime() < 4*60*1000)
      return;

   static int enemyQuery = -1;

   if (enemyQuery < 0)
   {
      enemyQuery = kbUnitQueryCreate("Vision TC query");
      if (enemyQuery < 0)
         return;
      kbUnitQuerySetPlayerID(enemyQuery, 1);
      kbUnitQuerySetUnitType(enemyQuery, cUnitTypeUnit);
      kbUnitQuerySetState(enemyQuery, cUnitStateAlive);
   }

   kbUnitQueryResetResults(enemyQuery);
   if (kbUnitQueryExecute(enemyQuery) < 1)
      return;

   vector target = kbUnitGetPosition(kbUnitQueryGetResult(enemyQuery,0));
   aiCastGodPowerAtPosition(cTechVision, target);

   xsDisableSelf();
}

rule meteor    // Fire at the enemy TC
active
minInterval 7
{
   if ( kbGetAge() < cAge4 )
      return;

   static int enemyQuery = -1;

   if (enemyQuery < 0)
   {
      enemyQuery = kbUnitQueryCreate("Meteor query");
      if (enemyQuery < 0)
         return;
      kbUnitQuerySetPlayerID(enemyQuery, 1);
      kbUnitQuerySetUnitType(enemyQuery, cUnitTypeAbstractSettlement);
      kbUnitQuerySetState(enemyQuery, cUnitStateAliveOrBuilding);
   }

   kbUnitQueryResetResults(enemyQuery);
   if (kbUnitQueryExecute(enemyQuery) < 1)
      return;

   vector target = kbUnitGetPosition(kbUnitQueryGetResult(enemyQuery,0));
   aiCastGodPowerAtPosition(cTechMeteor, target);

   xsDisableSelf();
}

