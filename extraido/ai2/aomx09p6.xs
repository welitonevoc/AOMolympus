// *****************************************************************************
//
// aomx09p6.xs
// AI for Xpack scenario 9, player 2:  The traitor AI
//
// 2003/04/03:  This AI is centered around a titan unit. The titan is rampaging 
// through the countryside, destroying green buildings.  Nearby enemy units are
// occasionally converted to his control.  The converted units are added to the
// attack plan, although a separate defend plan (focused on the titan) may
// need to be used.
//
// Will need to modify attack plan to keep it accepting new units.
/*
   2003/05/02:  The Titan will be driven by a defend plan.  The military units
   will be in that plan, or another plan tasked to defend the titan.  The Titan's
   defend plan will start out centered on the first green TC.  When each TC is
   destroyed, an aiFunc will be triggered to tell the Titan to move to the next
   town.  If all the towns are destroyed, the AI wins. (Yeah!)

   At a difficulty-dependent interval, the titan will 'traitor' a nearby enemy 
   unit.

   2003/07/16:  OK, time to start over.  Switching to a general-purpose 'nomad'
   style AI that will build up on the first settlement once that town is destroyed.
   At the start, the defend plan will have the Titan, any converted Frost Giants,
   and all the military.  Once the town is destroyed, the townDead(1) call will
   alert us to start the economy, and remove the general military units from
   the special purpose defend plan.  The Titan and Frost giants will continue as
   before, while the AI builds up and attacks as usual.

   2003/07/17:  Well, try again. We're now moving to player 6, to allow this
   player to be *neutral* to green and avoid attacking the buildings.  As such,
   control of the titan and frost giants remains with player 2, and this player 
   takes on the nomad role when the infantry units convert to player 6 and 
   the start() aiFunc is fired.  (This happens when the first green town
   is totally leveled.)

*/
//
// *****************************************************************************

include "AoMXaiUtil.xs";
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
   cvRandomMapName = "nomad";            // Pretend this is a nomad start
   cvDelayStart = true;                // Do not start nomading until we get our townDead(1) call.
   gBuildWalls = false;

   cvRushBoomSlider = -0.8;          // Boomy
   cvMilitaryEconSlider = 0.4;      // Mil bias
   cvOffenseDefenseSlider = -0.6;    // defensive

   cvSliderNoise = 0.0;    // No variability

   aiEcho("In setParameters, sliders are...");
   aiEcho("RushBoom "+cvRushBoomSlider+", MilitaryEcon "+cvMilitaryEconSlider+", OffenseDefense "+cvOffenseDefenseSlider);

   cvOkToChat = false;
   cvOkToGatherRelics = false;
   cvPlayerToAttack = 1;               // We just hate player 1
   kbSetPlayerHandicap(cMyID, 1.0 * kbGetPlayerHandicap(cMyID));    // Adjust to 80% of normal
	aiEcho("Game mode is "+aiGetGameMode());
	cvMaxGathererPop = 30;

	cvMaxAge = cAge3;

	cvOkToUseAge1GodPower = false;

	cvMaxSettlements = 2;

	cvOkToBuildWalls = false;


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
	createSimpleMaintainPlan(cUnitTypeUlfsark, 2, true, -1);
   gNumBoatsToMaintain = 0;   
}





void start(int dest=-1)
{
  // This means it's time to turn on the nomad AI, since town 0 is now dead.

         // Move at least one infantry unit toward the settlement to trigger nomad build
         aiTaskUnitMove(findUnit(cMyID, cUnitStateAlive, cUnitTypeAbstractInfantry), kbGetBlockPosition("1160"));
         aiEcho("Moving infantry unit to first town.");

         aiEcho("Resuming AI init.");
         setDelayStart(false);   // Wakes up the AI

         createSimpleBuildPlan(cUnitTypeHouse, 10, 90, false, true, cEconomyEscrowID, kbBaseGetMainID(cMyID), 3);
}




void defendTitan(int ignore=0)
{     // Create a high-pri defend plan to defend the titan unit
   aiEcho("Defend Titan function called.");
   int titanID = -1;
   int titanQuery = kbUnitQueryCreate("Titan query");
   configQuery(titanQuery, cUnitTypeAbstractTitan, -1, cUnitStateAlive, 2);
   if (kbUnitQueryExecute(titanQuery) >= 0)
   {
      titanID = kbUnitQueryGetResult(titanQuery, 0);
      aiEcho("Titan ID is "+titanID);
   }
   else
   {
      aiEcho("Titan not found, giving up on defend plan.");
      return;
   }

   int defendPlan =aiPlanCreate("Defend Plan", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(defendPlan, 100);                       // Over all else
      aiPlanSetVariableInt(defendPlan, cDefendPlanDefendTargetID, 0, titanID);
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0, 20.0);
      aiPlanSetVariableBool(defendPlan, cDefendPlanPatrol, 0, false);
      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherDistance, 0, 20.0);
      aiPlanSetInitialPosition(defendPlan, kbBaseGetLocation(cMyID, kbBaseGetMainID(cMyID)));
      aiPlanSetUnitStance(defendPlan, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendPlan, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanAttackTypeID, 2, true);
      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendPlan); 
      aiEcho("Creating titan defend plan");
   }

}