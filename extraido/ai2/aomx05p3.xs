// *****************************************************************************
//
// AoMX05p3.xs - AI file for player 3 (Orange/Set West) in XPack scenario 5
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd
//
// 2003/05/01:  This is a general-purpose AI, one of three that "own" special
// relics that the human player will try to grab.  He is limited to age 3, and
// will use a navy to defend his nearby river.  A special maintain plan makes
// sure he's scorpion-heavy.
//
// 2003/05/04:  Added navy support, custom GP rules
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

   cvRushBoomSlider = 0.0;          // Balanced
   cvMilitaryEconSlider = 0.8;      // Heavy mil emphasis

   cvOffenseDefenseSlider = 0.0;    // Roughly equal between defensive and offensive

   cvSliderNoise = 0.2;    // Some variability

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

   cvRandomMapName = "mediterranean";  // Walling, fishing, transporting all valid

   cvOkToChat = false;
   cvOkToGatherRelics = false;
   cvMaxAge = cAge3;
   cvAge2GodChoice = cTechAge2Anubis;
   cvAge3GodChoice = cTechAge3Nephthys;
   cvOkToUseAge1GodPower = false;      // We'll do vision via rules
   cvOkToUseAge2GodPower = false;      // Done via trigger
   cvOkToUseAge3GodPower = false;      // Ancestors done via rules
   cvPlayerToAttack = 1;               // We just hate player 1
   kbSetPlayerHandicap(cMyID, 0.65 * kbGetPlayerHandicap(cMyID));    // Adjust to 65% of normal
   int numScorps = -1;

   switch(aiGetWorldDifficulty())
   {
   case cDifficultyEasy:
      {
         numScorps = 1;
         cvMaxMilPop = 10;
         break;
      }
   case cDifficultyModerate:
      {
         numScorps = 2;
         cvMaxMilPop = 18;
         break;
      }
   case cDifficultyHard:
      {
         numScorps = 4;
         cvMaxMilPop = 27;
         break;
      }
   case cDifficultyNightmare:
      {
         numScorps = 7;
         cvMaxMilPop = 48;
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

   gNumBoatsToMaintain = 6;   
   gBuildWalls = false;
   xsDisableRule("buildWalls");
   aiPlanDestroy(gWallPlanID);
   xsDisableRule("fillInWallGaps");
   xsDisableRule("NavalGoalMonitor");


   // Add maintain plan for 1 priest

   createSimpleMaintainPlan(cUnitTypePriest, 1, true, kbBaseGetMainID(cMyID));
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

   // Create 2 extra explore plans


   // Jeff is deactivating the following 2 extra explore plans as there are too many priests running around.  5-21-03
   /*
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
   */


   // Add a maintain plan for sphinxes equal to diff+1
   createSimpleMaintainPlan(cUnitTypeSphinx, aiGetWorldDifficulty()+1, false, kbBaseGetMainID(cMyID));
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


rule vision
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
      kbUnitQuerySetUnitType(enemyQuery, cUnitTypeAbstractSettlement);
      kbUnitQuerySetState(enemyQuery, cUnitStateAliveOrBuilding);
   }

   kbUnitQueryResetResults(enemyQuery);
   if (kbUnitQueryExecute(enemyQuery) < 1)
      return;

   vector target = kbUnitGetPosition(kbUnitQueryGetResult(enemyQuery,0));
   aiCastGodPowerAtPosition(cTechVision, target);

   xsDisableSelf();
}


rule serpents
active
minInterval 7
{
   if ( kbGetAge() < cAge2 )
      return;

   if (kbLocationVisible(kbGetBlockPosition("1679")) != true)
   {
      aiEcho("Can't see location "+kbGetBlockPosition("1679"));
      return;
   }
   aiCastGodPowerAtPosition(cTechSerpents, kbGetBlockPosition("1679"));

   xsDisableSelf();
}


// Ancestors on enemy boats in river
rule ancestors
active
minInterval 25
{  

   if ( kbGetAge() < cAge3 )
      return;

   static int boatQuery = -1;

   if (boatQuery < 0)
   {
      boatQuery = kbUnitQueryCreate("Ancestors boat query");
      if (boatQuery < 0)
         return;
      kbUnitQuerySetPlayerID(boatQuery, 1);
      kbUnitQuerySetUnitType(boatQuery, cUnitTypeLogicalTypeNavalMilitary);
      kbUnitQuerySetState(boatQuery, cUnitStateAlive);
   }
   kbUnitQueryResetResults(boatQuery);
   int numBoats = kbUnitQueryExecute(boatQuery);
   if (numBoats < 1)
      return;   

   vector target = kbUnitGetPosition(kbUnitQueryGetResult(boatQuery,aiRandInt(numBoats)));
   aiCastGodPowerAtPosition(cTechSkeletonPower, target);

   xsDisableSelf();
}




//==============================================================================
// RULE newNavalGoalMonitor, replaces normal NavalGoalMonitor
//==============================================================================


rule newNavalGoalMonitor
   minInterval 13
   active
{
   //Don't do anything in the first age.
   if ((kbGetAge() < 1) || (aiGetMostHatedPlayerID() < 0))
      return;

   //See if we have any enemy warships running around.
   int numberEnemyWarships=0;
   //Find the largest warship count for any of our enemies.
   for (i=0; < cNumberPlayers)
   {
      if ((kbIsPlayerEnemy(i) == true) &&
         (kbIsPlayerResigned(i) == false) &&
         (kbHasPlayerLost(i) == false))
      {
         int tempNumberEnemyWarships=kbUnitCount(i, cUnitTypeLogicalTypeNavalMilitary, cUnitStateAlive);
         //int tempNumberEnemyDocks=kbUnitCount(i, cUnitTypeDock, cUnitStateAlive);
         if (tempNumberEnemyWarships > numberEnemyWarships)
            numberEnemyWarships=tempNumberEnemyWarships;
      }
   }
   numberEnemyWarships = numberEnemyWarships + 2;

   //Figure out the min/max number of warships we want.
   int minShips=0;
   int maxShips=0;
   if (numberEnemyWarships > 0)
   {
      //Build at most 2 ships on easy.
      if (aiGetWorldDifficulty() == cDifficultyEasy)
      {
         minShips=1;
         maxShips=2;
      }
      //Build at most "6" ships on moderate.
      else if (aiGetWorldDifficulty() == cDifficultyModerate)
      {
         minShips=numberEnemyWarships/2;
         maxShips=numberEnemyWarships*3/4;
         if (minShips < 1)
            minShips=1;
         if (maxShips < 1)
            maxShips=1;
         if (minShips > 3)
            minShips=3;
         if (maxShips > 6)
            maxShips=6;
      }
      //Build the "same" number (within reason) on Hard/Titan.
      else
      {
         minShips=numberEnemyWarships*3/4;
         maxShips=numberEnemyWarships;
         if (minShips < 1)
            minShips=1;
         if (maxShips < 1)
            maxShips=1;
         if (minShips > 5)
            minShips=5;
         if (maxShips > 8)
            maxShips=8;
      }
   }

   //If this is enabled on KOTH, that means we have the water version.  Pretend the enemy
   //has lots of boats so that we will have lots, too.
   if (cvRandomMapName == "king of the hill")
   {
      minShips=6;
      maxShips=12;
   }

   //If we already have a Naval UP, just set the numbers and be done.  If we don't
   //want anything, just set 1 since we've already done it before.
   if (gNavalUPID >= 0)
   {
      if (maxShips <= 0)
      {
         kbUnitPickSetMinimumNumberUnits(gNavalUPID, 1);
         kbUnitPickSetMaximumNumberUnits(gNavalUPID, 1);
      }
      else
      {
         kbUnitPickSetMinimumNumberUnits(gNavalUPID, minShips);
         kbUnitPickSetMaximumNumberUnits(gNavalUPID, maxShips);
      }
      return;
   }

   //Else, we don't have a Naval attack goal yet.  If we don't want any ships,
   //just return.
   if (maxShips <= 0)
      return;
    
   //Else, create the Naval attack goal.
   aiEcho("Creating NavalAttackGoal for "+maxShips+" ships since I've seen "+numberEnemyWarships+" for Player "+aiGetMostHatedPlayerID()+".");
   gNavalUPID=kbUnitPickCreate("Naval");
   if (gNavalUPID < 0)
   {
      xsDisableSelf();
      return;
   }
   //Fill in the UP.
   kbUnitPickResetAll(gNavalUPID);
   kbUnitPickSetPreferenceWeight(gNavalUPID, 1.0);
   kbUnitPickSetCombatEfficiencyWeight(gNavalUPID, 2.0);
   kbUnitPickSetCostWeight(gNavalUPID, 2.0);
   kbUnitPickSetDesiredNumberUnitTypes(gNavalUPID, 3, 2, true);
   kbUnitPickSetMinimumNumberUnits(gNavalUPID, minShips);
   kbUnitPickSetMaximumNumberUnits(gNavalUPID, maxShips);
   kbUnitPickSetAttackUnitType(gNavalUPID, cUnitTypeLogicalTypeNavalMilitary);
   kbUnitPickSetGoalCombatEfficiencyType(gNavalUPID, cUnitTypeLogicalTypeNavalMilitary);
   kbUnitPickSetPreferenceFactor(gNavalUPID, cUnitTypeLogicalTypeNavalMilitary, 1.0);
   kbUnitPickSetMovementType(gNavalUPID, cMovementTypeWater);
   //Create the attack goal.
   gNavalAttackGoalID=createSimpleAttackGoal("Naval Attack", -1, gNavalUPID, -1, kbGetAge(), -1, -1, false);
   if (gNavalAttackGoalID < 0)
   {
      xsDisableSelf();
      return;
   }
   aiPlanSetVariableBool(gNavalAttackGoalID, cGoalPlanAutoUpdateBase, 0, false);
   aiPlanSetVariableBool(gNavalAttackGoalID, cGoalPlanSetAreaGroups, 0, false);
}



/*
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
*/
