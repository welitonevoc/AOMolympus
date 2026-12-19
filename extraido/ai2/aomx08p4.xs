// *****************************************************************************
//
// AoMX08p4.xs - AI file for player 4 (Cerberus Titan) in XPack scenario 8
//
// Scenario Designer: Jeff Brown
// AI Designer:  Mike Kidd  (NOTE this AI was originally written for aomx07p3 and copied and slightly adapted for aomx08p4)
//
//

/*
   2003/07/15:   a tightly scripted AI that drives so he goes around smashing the P8 (yellow) buildings.  
   When the Guardian is regenerated to a certain degree, a trigger will fire to deactivate this AI so triggers can take over the AI's movement. 
   It creates a defend plan that causes the titan to attack player 8 buildings, but doesn't
   encourage it to go into the player 1 town.  
*/
//
// *****************************************************************************

int defendPlan = -1;


void main()
{
   aiEcho("Starting Scn08p4.xs");
   aiRandSetSeed();
   kbSetTownLocation(kbGetBlockPosition("2051"));
   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiSetAttackResponseDistance(10.0);

}


void wakeUp( int ignore=0)    
{
   
   defendPlan =aiPlanCreate("Defend Plan", cPlanDefend);
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeAbstractTitan, 0, 1, 1);    // just the titan
      aiPlanSetDesiredPriority(defendPlan, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, kbGetBlockPosition("2051"));
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0, 85.0);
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
      aiPlanSetInitialPosition(defendPlan, kbGetBlockPosition("2051"));
      aiPlanSetUnitStance(defendPlan, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendPlan, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanAttackTypeID, 1, true);
      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 0, cUnitTypeBuilding);

      aiPlanSetActive(defendPlan); 
      aiEcho("Creating defend plan");
   }
}

void shutDown( int ignore=0)  
{
   aiPlanDestroy(defendPlan);
}