// *****************************************************************************
//
// AoMX08p3.xs - AI file for player 3 (Orange/Oranos) in XPack scenario 8
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
// 2003/05/07:  Defensive boomer, will not wall.  Sends attacks with the intent
// of killing the player's Son of Osiris before the guardian can be recharged.
//
// 2003/05/12:  Changed to lite boomer to allow more age-2 attacks.  Killed oracle 
// train plan to limit his scouting ability.  Jeff wants this one to primarily
// attack the player town, so the town is revealed and the Son of Osiris area is not.
/*
   2003/07/01:  In an effort to have it attack more frequently, I changed:
      Rush boom from -.3 to +.8
      Offense/defense from -.6 to +.9
*/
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

   cvRushBoomSlider = 0.8;          // Rusher
   cvMilitaryEconSlider = 0.7;      // Moderate military emphasis

   cvOffenseDefenseSlider = 0.9;    // Offensive

   cvSliderNoise = 0.1;    // Some variability

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

   cvRandomMapName = "midgard";  // fishing

   cvOkToChat = false;
   cvOkToBuildWalls = false;
   cvOkToGatherRelics = false;
   cvAge2GodChoice = cTechAge2Prometheus;
   cvAge3GodChoice = cTechAge3Hyperion;
   cvAge4GodChoice = cTechAge4Helios;
   cvOkToUseAge1GodPower = true;      
   cvOkToUseAge2GodPower = true;      
   cvOkToUseAge3GodPower = true;      
   cvOkToUseAge4GodPower = false;     // Vortex will be used to defend against guardian attack
   cvPlayerToAttack = 1;               // We just hate player 1
//   kbSetPlayerHandicap(cMyID, 0.70 * kbGetPlayerHandicap(cMyID));    // Adjust to 70% of normal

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
   int planID = aiPlanGetIDByTypeAndVariableType(cPlanTrain, cTrainPlanUnitType, cUnitTypeOracleScout, true);
   aiEcho("**** Oracle plan ID is "+planID);
   aiPlanDestroy(planID);
}






// *****************************************************************************
//
// Rules section
//
// *****************************************************************************
// Add scenario-specific rules and aiFuncs here

/*                        //Jeff has deactivated this with the hope that this AI will attack the player's town and NOT SOO.

rule attackSoOMonitor    // Make sure the attack plans are targeting SoO if he exists
active
minInterval 3
{

   static int  lastPlanUpdated = -1;

   if ( gMostRecentAttackPlanID != lastPlanUpdated)
   {
      aiEcho("***** Updating attack plan "+gMostRecentAttackPlanID);
      if (kbUnitCount(1, cUnitTypePharaohofOsiris, cUnitStateAlive) > 0 )
      {
         aiEcho("***** Son of Osiris found.");
         lastPlanUpdated = gMostRecentAttackPlanID;
         
         aiPlanSetNumberVariableValues(gMostRecentAttackPlanID, cAttackPlanTargetID, 0, true);
//         aiPlanSetVariableInt(gMostRecentAttackPlanID, cAttackPlanTargetID, 0, -1);

         aiPlanSetNumberVariableValues(gMostRecentAttackPlanID, cAttackPlanTargetTypeID, 1, true);
         aiPlanSetVariableInt(gMostRecentAttackPlanID, cAttackPlanTargetTypeID, 0, cUnitTypePharaohofOsiris);
      }
   }
}
*/


rule vortex    // Fire at the enemy guardian if within 100m of center of base
active
minInterval 7
{

   static int enemyQuery = -1;
   static int lastTime = 0;
   static int count = 0;
   static bool ready = false;    // Tripped to true when the units are spawned, causes vortex to fire next time.

   if (ready == true)
   {
      kbUnitQueryResetResults(enemyQuery);
      kbUnitQueryExecute(enemyQuery);
      vector target = kbUnitGetPosition(kbUnitQueryGetResult(enemyQuery,0));
      aiEcho("***** Casting vortex at "+target);
      aiCastGodPowerAtPosition(cTechVortex, target);
      lastTime = xsGetTime();
      count = count+1;
      ready = false;
      if (count >= 2)
      xsDisableSelf();
   }

   if (enemyQuery < 0)
   {
      enemyQuery = kbUnitQueryCreate("Vortex query");
      if (enemyQuery < 0)
         return;
      kbUnitQuerySetPlayerID(enemyQuery, 1);
      kbUnitQuerySetUnitType(enemyQuery, cUnitTypeGuardianXP);
      kbUnitQuerySetState(enemyQuery, cUnitStateAlive);
      kbUnitQuerySetPosition(enemyQuery, kbBaseGetLocation(cMyID, kbBaseGetMainID(cMyID)));
      kbUnitQuerySetMaximumDistance(enemyQuery, 100.0);
   }
   
   kbUnitQueryResetResults(enemyQuery);
   if (kbUnitQueryExecute(enemyQuery) < 1)
      return;

   if ( (xsGetTime() - lastTime) < (2*60*1000) )
      return;  // Less than 2 min elapsed

   // We're ready to go
   ready = true;  // Set flag to fire next time
   // Spawn/cheat units to be vortexed
   aiEcho("Spawning units");
   aiUnitCreateCheat( cMyID, cUnitTypeLancer, kbGetBlockPosition("2224"), "Contarius", 10);
   aiUnitCreateCheat( cMyID, cUnitTypeSwordsman, kbGetBlockPosition("2224"), "Murmillo", 10);
   aiUnitCreateCheat( cMyID, cUnitTypeArcherAtlantean, kbGetBlockPosition("2224"), "Arcus", 10);
   aiUnitCreateCheat( cMyID, cUnitTypeTridentSoldier, kbGetBlockPosition("2224"), "Destroyer", 5);
   aiUnitCreateCheat( cMyID, cUnitTypeHekaGigantes, kbGetBlockPosition("2224"), "Heka", 7);
   aiUnitCreateCheat( cMyID, cUnitTypeStymphalianBird, kbGetBlockPosition("2224"), "Stympy", 5);
}

