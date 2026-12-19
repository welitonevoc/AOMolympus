// *****************************************************************************
//
// aomx02p2.xs:  AI for Xpack scenario 2, player 2.
//
// Scenario designer:  Karen Sparks
// AI designer:  Mike Kidd
//
// 04/04/2003:  This AI is a general-purpose script, with naval augmentations.
// A maintain plan creates a "defense" navy which patrols up and down the 
// human player's coastline, creating a persistent menace even if the player decides
// to skip naval combat.
//
// *****************************************************************************

// *****************************************************************************
// AoMXaiLoader.xs
//
// 
// Loader file v1.0 for AoMX.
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
// Review aomMKcv.xs to see which control variables are provided, and how and
// where to use them.
//
// *****************************************************************************



// *****************************************************************************
//
// Globals
//
// *****************************************************************************

extern int     gNavalMaintainPlanID = -1; // Maintain patrolling navy.   
extern int     gNavalDefenseSize = -1;    // How many ships do we want?
extern int     gNavalDefendPlanID = -1;   // Used to patrol the coastlines

extern vector  defendPath0 = cInvalidVector;
extern vector  defendPath1 = cInvalidVector;
extern vector  defendPath2 = cInvalidVector;
extern vector  defendPath3 = cInvalidVector;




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
	cvTransportMap = true;
	cvWaterMap = true;
	cvOkToChat = false;

//   cvMaxTradePop = 10;                  // Use no more than 10 trade carts

//   cvMaxAge = cAge2;                    // AI not allowed to go to age 3 or 4.
                                          // See example rule below.

//   cvPrimaryMilitaryUnit = cUnitTypeToxotes;     // Main military unit must be toxotes
//   cvNumberMilitaryUnitTypes = 1;                // Only make one unit type, i.e. toxotes and nothing else

//   cvRushBoomSlider = (aiRandInt(201)-100);
//  cvRushBoomSlider = cvRushBoomSlider/100.0;            // Totally random, -1.0 to 1.0

//   cvMilitaryEconSlider = (aiRandInt(201)-100);
//   cvMilitaryEconSlider = cvMilitaryEconSlider/100.0;    // Random
   cvMilitaryEconSlider = 0.8;   // Strong military bias

//   cvOffenseDefenseSlider = (aiRandInt(201)-100);
//   cvOffenseDefenseSlider = cvOffenseDefenseSlider/100.0;// Random  

   cvSliderNoise = 0.2;    // This amount is added or subtracted to/from each slider for some game-to-game variety.

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

defendPath0 = kbGetBlockPosition("10834");
defendPath1 = kbGetBlockPosition("10835");
defendPath2 = kbGetBlockPosition("10836");
defendPath3 = kbGetBlockPosition("10837");
   
   
   gNavalDefenseSize = (aiGetWorldDifficulty()+1)*2;  // Hack for now, will fine-tune in a switch() later.

   gNavalMaintainPlanID = createSimpleMaintainPlan(cUnitTypeTrireme, gNavalDefenseSize, false, kbBaseGetMainID(cMyID));

   // Init low-priority defend plan to manage exploring naval group
   gNavalDefendPlanID = aiPlanCreate("Naval Defend Plan", cPlanDefend);

   if (gNavalDefendPlanID >= 0)
   {
//      vector pointA=gTownLocation;
//      pointA=xsVectorSetX(pointA, xsVectorGetX(gTownLocation)-50.0);
//      vector pointB=gTownLocation;
//      pointB=xsVectorSetZ(pointB, xsVectorGetZ(gTownLocation)-50.0);

      aiPlanAddUnitType(gNavalDefendPlanID, cUnitTypeTrireme, 0, gNavalDefenseSize, gNavalDefenseSize);    

      aiPlanSetDesiredPriority(gNavalDefendPlanID, 20);                       // Somewhat low, but above land attack plan 
//      aiPlanSetVariableVector(gNavalDefendPlanID, cDefendPlanDefendPoint, 0, kbGetBlockPosition(cbTownCenter));

      aiPlanSetVariableInt(gNavalDefendPlanID, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(gNavalDefendPlanID, cDefendPlanAttackTypeID, 2, true);
      aiPlanSetVariableInt(gNavalDefendPlanID, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(gNavalDefendPlanID, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetVariableFloat(gNavalDefendPlanID, cDefendPlanGatherDistance, 0, 20.0);

      // Start with a simple 4-point reversing patrol
      aiPlanSetNumberVariableValues(gNavalDefendPlanID, cDefendPlanPatrolWaypoint, 6, true);
      aiPlanSetVariableVector(gNavalDefendPlanID, cDefendPlanPatrolWaypoint, 0, defendPath0);
      aiPlanSetVariableVector(gNavalDefendPlanID, cDefendPlanPatrolWaypoint, 1, defendPath1);
      aiPlanSetVariableVector(gNavalDefendPlanID, cDefendPlanPatrolWaypoint, 2, defendPath2);
      aiPlanSetVariableVector(gNavalDefendPlanID, cDefendPlanPatrolWaypoint, 3, defendPath3);
      aiPlanSetVariableVector(gNavalDefendPlanID, cDefendPlanPatrolWaypoint, 4, defendPath2);
      aiPlanSetVariableVector(gNavalDefendPlanID, cDefendPlanPatrolWaypoint, 5, defendPath1);
      aiPlanSetVariableBool(gNavalDefendPlanID, cDefendPlanPatrol, 0, true);

      aiPlanSetVariableFloat(gNavalDefendPlanID, cDefendPlanEngageRange, 0, 40);

      aiPlanSetActive(gNavalDefendPlanID);
   }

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

   // aiSetDefaultStance(cUnitStanceDefensive); // Makes military units use defensive stance.

   // gGathererTypeID = cUnitTypeDwarf;         // Use dwarves instead of villagers...but you'd have to 
                                                // modify the early economy code to get more gold.

   // Create naval maintain plan

}




