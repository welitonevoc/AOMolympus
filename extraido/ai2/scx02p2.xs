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

   cvRushBoomSlider = (aiRandInt(201)-100);
   cvRushBoomSlider = cvRushBoomSlider/100.0;            // Totally random, -1.0 to 1.0

   cvMilitaryEconSlider = (aiRandInt(201)-100);
   cvMilitaryEconSlider = cvMilitaryEconSlider/100.0;    // Random

   cvOffenseDefenseSlider = (aiRandInt(201)-100);
   cvOffenseDefenseSlider = cvOffenseDefenseSlider/100.0;// Random  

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