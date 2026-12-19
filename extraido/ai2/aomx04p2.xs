// *****************************************************************************
/*

   aomx04p2.xs - AI for player 2 in Scenario 4

   Scenario Designer: Joe Gillum
   AI Designer: Mike Kidd

   2003/07/08:  Changed personality to defensive rusher from chaotic.  Dropped 
   handicap penalty from -50% to -30%.

*/
//
// *****************************************************************************

include "AoMXaiCV.xs";      // The control variable definitions
include "AoMXai.xs";        // The whole AI complex
include "AoMXaiCVFuncs.xs"; // Control Variable set functions.


include "AoMXaiUtil.xs";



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
   kbSetPlayerHandicap(cMyID, 0.8 * kbGetPlayerHandicap(cMyID)); // 30% weaker
   cvOkToChat = false;

   cvRushBoomSlider = 0.8;             // Rusher

   cvMilitaryEconSlider = 0.5;

   cvOffenseDefenseSlider = 0.8;      // Offensive

   cvSliderNoise = 0.0;    // This amount is added or subtracted to/from each slider for some game-to-game variety.

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);
   initMainBase(kbUnitGetPosition(getUnit(cUnitTypeAbstractSettlement)), 80.0);
	aiEcho("Main base is "+kbBaseGetMainID(cMyID));
	aiEcho("Settlement is at "+kbUnitGetPosition(getUnit(cUnitTypeAbstractSettlement)));

	cvMaxAge = cAge3;

	cvOkToGatherRelics = false;

	cvOkToBuildTowers = false;

	cvOkToBuildWalls = false;

	cvMaxGathererPop = 30;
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
}






// *****************************************************************************
//
// Rules section
//
// *****************************************************************************
// Add scenario-specific rules and aiFuncs here


/*
rule okToAgeUp
active
minInterval 9  // run every 9 seconds or so 
{
   if ( (xsGetTime()/60000) < 20 )
      return;     // Not yet 20 minutes, bail out

   setMaxAge(cAge4);      // Let this player age up
   xsDisableSelf();        // Turn off this rule
}
*/

/*
rule setAge3Units
active
minInterval 5
{
   if (kbGetAge() < cAge3)
      return;
   aiEcho("Setting mix to inf/cav.");
   setNumberMilitaryUnitTypes(2);
   setMilitaryUnitPrefs(cUnitTypeHoplite, cUnitTypeHippikon);
   xsDisableSelf();
   xsEnableRule("setAge4Units");
}

rule setAge4Units
inactive
minInterval 5
{
   if (kbGetAge() < cAge4)
      return;
   aiEcho("Setting mix to cav/counterArcher/siege.");
   setNumberMilitaryUnitTypes(3);
   setMilitaryUnitPrefs(cUnitTypeHippikon, cUnitTypePeltast, cUnitTypePetrobolos);
   xsDisableSelf();
   xsEnableRule("setFinalUnits");
}

rule setFinalUnits
inactive
minInterval 5
{
   static int targetTime = -1;
   if (targetTime == -1)
      targetTime = xsGetTime() + 600000;   // 10 minutes from now

   if (xsGetTime() < targetTime)
      return;

   aiEcho("Turning off unit choices.");
   setNumberMilitaryUnitTypes();
   setMilitaryUnitPrefs();
   xsDisableSelf();
}
*/