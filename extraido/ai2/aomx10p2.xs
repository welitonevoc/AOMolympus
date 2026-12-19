// *****************************************************************************
//
// aomx10p2.xs:  AI for Xpack scenario 10, player 2.
//
// Scenario designer:  Joe Gillum
// AI designer:  Mike Kidd
//

/*
   06/10/2003:  This is a general-purpose AI.  His role is to build up defensively,
   then send attack groups against the human player while also gathering settlements.
   The Player 4 AI controls a Titan which should keep the human player somewhat
   preoccupied, so this AI is toned down via handicap.
*/
//
// *****************************************************************************





// *****************************************************************************
//
// Globals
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
	cvTransportMap = false;
	cvWaterMap = false;
	cvOkToChat = false;

   cvRushBoomSlider = 0.4;       // Boomer -- changed to slight rusher
   cvMilitaryEconSlider = 0.4;   // Military bias

   cvOffenseDefenseSlider = -0.2;    // Extremely defensive -- changed to more offensive

   cvSliderNoise = 0.0;    // This amount is added or subtracted to/from each slider for some game-to-game variety.

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

   kbSetPlayerHandicap(cMyID, kbGetPlayerHandicap(cMyID) * 0.7);     // 30% handicap penalty
   initMainBase(kbUnitGetPosition(getUnit(cUnitTypeAbstractSettlement)), 80.0);

	cvOkToBuildWalls = false;

	cvOkToResign = false;

	cvMaxGathererPop = 40;

	cvOkToBuildTowers = false;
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
}


