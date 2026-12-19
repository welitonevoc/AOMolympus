// *****************************************************************************
//
// AoMX07p6.xs - AI file for player 6 (Kastor) in XPack scenario 7
//
// Scenario Designer: Joe Gillum
// AI Designer:  Mike Kidd
//
// 2003/04/10:  This is a general-purpose AI, playing the role of the human's 
// ally in scenario 7.  The human player must use a roc to transport over and save
// Kastor (this player) before he is overwhelmed by the evil player 2.
//
// As such, this AI is a defensive boomer, with no permission to attack...he will
// wall in, tower up, and defend his town.
/*
   2003/06/23:  Added call to reset the primary base.
*/
//
// *****************************************************************************


include "AoMXaiCV.xs";      // The control variable definitions
include "AoMXai.xs";        // The whole AI complex
include "AoMXaiCVFuncs.xs"; // Control Variable set functions.

include "AoMXaiutil.xs";   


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

   cvRandomMapName="watering hole";    // No transporting, no fishing, please wall in...

   cvOkToAttack = false;            // Defensive only
   cvPlayerToAttack = 2;            // Nearby atlantean

	if(aiGetWorldDifficulty()==cDifficultyEasy)
		kbSetPlayerHandicap( cMyID, 1.5 * kbGetPlayerHandicap(cMyID) );
	else if(aiGetWorldDifficulty()==cDifficultyModerate)
		kbSetPlayerHandicap( cMyID, 1.2 * kbGetPlayerHandicap(cMyID) );   // Tone Kastor down to 80% of normal
	else
		kbSetPlayerHandicap( cMyID, 0.6 * kbGetPlayerHandicap(cMyID) );


   cvDelayStart = true;             // Do not start until wakeUp() is called


   cvRushBoomSlider = -0.4;         // Moderate boomer
   cvMilitaryEconSlider = -0.5;     // Significant bias toward econ
   cvOffenseDefenseSlider = -1.0;   // Extreme defense bias

   cvSliderNoise = 0.0;    // This amount is added or subtracted to/from each slider for some game-to-game variety.

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

   initMainBase(kbGetBlockPosition("5810"), 80.0);

	cvOkToChat = false;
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

   xsDisableRule("buildSkyPassages");            // Turn off Oranos tendency to build sky passages.
   // aiSetDefaultStance(cUnitStanceDefensive); // Makes military units use defensive stance.

   // gGathererTypeID = cUnitTypeDwarf;         // Use dwarves instead of villagers...but you'd have to 
                                                // modify the early economy code to get more gold.
}



// *****************************************************************************
//
// Functions
//
// *****************************************************************************

void  wakeUp(int ignore = 0)
{
   setDelayStart(false);   // OK to go!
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