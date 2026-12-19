// *****************************************************************************
// aomX12p2.xs - General-purpose AI script for xpack scenario 12, player 2
//
// Scenario designer: Jeff Brown
// AI designer:  Mike Kidd
//
// INTRO (2003/04/01)
// 
// This player is generally offensive at this point. - Jeff

// Eventually may launch special dedicated attacks toward 
// the gaia trees. (Modification not yet implemented, uses normal attack logic now.)
//
// 2003/05/27:  God sequence will be Leto, Hyperion and Helios.  Deconstruction normal,
// spiders at specific map locations, and vortex on aiFunc call from triggers.
// 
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

vector   tc = cInvalidVector;
vector   gaia0 = cInvalidVector;
vector   gaia1 = cInvalidVector;
vector   gaia2 = cInvalidVector;
vector   gaia3 = cInvalidVector;
vector   gaia4 = cInvalidVector;
vector   vortexTarget = cInvalidVector;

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

   tc = kbGetBlockPosition("1775");
   gaia0 = kbGetBlockPosition("1776");
   gaia1 = kbGetBlockPosition("1777");
   gaia2 = kbGetBlockPosition("1778");
   gaia3 = kbGetBlockPosition("1779");
   //gaia4 = kbGetBlockPosition("1780"); //Jeff has removed one Gaia Pool.  This AI block is still on map but is now unused.  7-19-03
   
   cvOkToUseAge1GodPower=false;
   vortexTarget = kbGetBlockPosition("1781");

   cvDoAutoSaves = false;              // Don't turn on the autosave rule
   cvOkToChat = false;
   cvOkToResign = false;
   cvPlayerToAttack = 1;

   cvTransportMap = false;
   cvDelayStart = true;             // Suspend the initialization until wakeUp() is called

   
//   cvAge2GodChoice = cTechAge2Leto;
   cvOkToUseAge1GodPower = false;   //  Do not deconstruct buildings
   cvOkToUseAge2GodPower = false;   //  Spiders done in rule below
   cvAge3GodChoice = cTechAge3Hyperion;
   cvAge4GodChoice = cTechAge4Helios;
   cvOkToUseAge4GodPower = false;   //  Vortex via trigger/aiFunc()

// cvRushBoomSlider = (aiRandInt(201)-100);
// cvRushBoomSlider = cvRushBoomSlider/100.0;            // Totally random, -1.0 to 1.0

   cvRushBoomSlider = 0.7;                              // heavy toward rush

   cvMilitaryEconSlider = (aiRandInt(201)-100);
   cvMilitaryEconSlider = cvMilitaryEconSlider/100.0;    // Random

   cvOffenseDefenseSlider = 0.5;                        // Quite offensive - Jeff 6-23-03
 
   cvSliderNoise = 0.1;                                  // Just a bit of variability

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
   setTransportMap(false);
   gNumBoatsToMaintain = 3;
}






// *****************************************************************************
//
// Rules section
//
// *****************************************************************************
// Add scenario-specific rules and aiFuncs here


void vortex(int ignore=0)
{
   // Invoke vortex on enemy town
   aiCastGodPowerAtPosition(cTechVortex, tc);
}


void wakeUp(int ignore=0)
{
   setDelayStart(false);   // Let the start-up resume
   xsEnableRule("spiders");
}



rule spiders   // Periodically casts spiders on specified locations
inactive
minInterval 20
{
   static int count = 0;
   static int lastTime = -1000;  // Pretend we haven't used it for 1000 seconds
   int interval = 420;             // 7 minutes

   if (kbGetAge() < cAge2)
      return;

   int timeElapsed = (xsGetTime()/1000) - lastTime;   // In seconds
   if ( timeElapsed < interval ) 
      return;



   switch(aiRandInt(4))
   {
   case 0:
      {
         aiCastGodPowerAtPosition(cTechSpiders, gaia0);
         aiEcho("Casting spiders at "+gaia0);
         break;
      }
   case 1:
      {
         aiCastGodPowerAtPosition(cTechSpiders, gaia1);
         aiEcho("Casting spiders at "+gaia1);
         break;
      }
   case 2:
      {
         aiCastGodPowerAtPosition(cTechSpiders, gaia2);
         aiEcho("Casting spiders at "+gaia2);
         break;
      }
   case 3:
      {
         aiCastGodPowerAtPosition(cTechSpiders, gaia3);
         aiEcho("Casting spiders at "+gaia3);
         break;
      }
   case 4:
      {
         aiCastGodPowerAtPosition(cTechSpiders, gaia4);
         aiEcho("Casting spiders at "+gaia4);
         break;
      }
   }
   lastTime = xsGetTime()/1000;
   count = count + 1;
   if (count >= 3)
      xsDisableSelf();
}

