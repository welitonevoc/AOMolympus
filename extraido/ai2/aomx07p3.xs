// *****************************************************************************
//
// AoMX07p3.xs - AI file for player 3 (Titan) in XPack scenario 7
//
// Scenario Designer: Joe Gillum
// AI Designer:  Mike Kidd
//
// 2003/04/10:  This is a general-purpose AI, playing the role of the human's 
// initial opponent.  It will build up and defend it's town, and will attack 
// the human player when it can.
//
// As such, this AI is an aggressive boomer, with no permission to attack until
// the attackNow() aiFunc is called.

/*
   2003/06/23:  Total restart...this is now a tightly scripted AI that drives 
   the titan until the titan is converted to player 4's control.  It creates a 
   defend plan that causes the titan to attack player 5 buildings, but doesn't
   encourage it to go into the player 1 town.
*/
//
// *****************************************************************************

int defendPlan = -1;


void main()
{
   aiEcho("Starting Scn07p3.xs");
   aiRandSetSeed();
   kbSetTownLocation(kbGetBlockPosition("4473"));
   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiSetAttackResponseDistance(10.0);

   defendPlan =aiPlanCreate("Defend Plan", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeAbstractTitan, 0, 1, 1);    // just the titan
      aiPlanSetDesiredPriority(defendPlan, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, kbGetBlockPosition("4473"));
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0, 70.0);
      aiPlanSetVariableBool(defendPlan, cDefendPlanPatrol, 0, false);
      /*  Alternately, for patrolling:
      aiPlanSetVariableBool(defendPlan, cDefendPlanPatrol, 0, true);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanPatrolWaypoint, 5, true);
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 0, gBaseVec);
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 1, kbGetBlockPosition("2293"));
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 2, kbGetBlockPosition("2294"));
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 3, kbGetBlockPosition("2295"));
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 4, kbGetBlockPosition("2296"));
      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherPercentage, 0, 0.70);
      */
      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherDistance, 0, 40.0);
      aiPlanSetInitialPosition(defendPlan, kbGetBlockPosition("4473"));
      aiPlanSetUnitStance(defendPlan, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendPlan, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanAttackTypeID, 1, true);
      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 0, cUnitTypeBuilding);

      aiPlanSetActive(defendPlan); 
      aiEcho("Creating defend plan");
   }


}



