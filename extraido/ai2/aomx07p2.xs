// *****************************************************************************
//
// AoMX07p2.xs - AI file for player 2 (North AI near Kastor) in XPack scenario 7
//
// Scenario Designer: Joe Gillum
// AI Designer:  Mike Kidd
//
// 2003/04/10:  This is a general-purpose AI, playing the role of Kastor's 
// opponent.  It will build up and defend its town, and will attack 
// Kastor when it can (assuming the aiFunc attackNow() has been called to give 
// it permission.
// 
// This AI will play at full strength with normal resources, while Kastor's AI
// will play with a -20 handicap but a stronger start.  The net result is that 
// as the game goes on, player 2 will become significantly stronger than Kastor.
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

   cvRandomMapName="watering hole";    // No transporting, no fishing.

   cvOkToAttack = false;            // Defensive only for now

//   kbSetPlayerHandicap( cMyID, 0.8 * kbGetPlayerHandicap(cMyID) );   

   cvDelayStart = true;             // Do not start until wakeUp() is called


   cvRushBoomSlider = -0.8;         // Heavy boomer
   cvMilitaryEconSlider = 0.0;      // Eco/mil balanced
   cvOffenseDefenseSlider = 0.7;    // Strong aggression bias

   cvSliderNoise = 0.0;             // This amount is added or subtracted to/from each slider for some game-to-game variety.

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
// Functions
//
// *****************************************************************************

void  wakeUp(int ignore)
{
   setDelayStart(false);   // OK to go!
}


void attackNow(int ignore)
{
   setOkToAttack(true);
}

// *****************************************************************************
//
// Rules section
//
// *****************************************************************************
// Add scenario-specific rules and aiFuncs here


rule fakeWakeUp
active
minInterval 10
{
   if (xsGetTime() < 60000)
      return;
   xsDisableSelf();
   wakeUp(0);
}

rule fakeOkToAttack
active
minInterval 11
{
   if (xsGetTime() < 60*15*1000) // < 15 min?
      return;
   xsDisableSelf();
   attackNow(0);
}