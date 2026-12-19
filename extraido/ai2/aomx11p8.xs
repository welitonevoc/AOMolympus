// *****************************************************************************
// AoMX11p8.xs - AI for xpack scenario 11, player 8
//
// Scenario designer: Karen Sparks
// AI designer: Mike Kidd
/*
   2003/06/25:  This is a clone of player 6, with different waypoints.
	2003/07/18:  Added aifunc to call defend plan back to center
   2003/07/18:  Removed patrolling completely.
   2003/07/25:  Added support for non-automata military units
*/
// *****************************************************************************


vector   point0 = cInvalidVector;      // Patrol points for automata
vector   point1 = cInvalidVector;
vector   point2 = cInvalidVector;
vector   point3 = cInvalidVector;
vector   point4 = cInvalidVector;
vector   pointCenter = cInvalidVector; // Final patrol point at map center
vector   pointDefend = cInvalidVector; // Defend point for automataSPC

int      defendAutomata = -1;
int      defendAutomataSPC = -1;


// *****************************************************************************
//
// Simple Main
//
// *****************************************************************************

void main()
{
   aiEcho("Starting Scn11p8.xs");
   aiRandSetSeed();

   point0 = kbGetBlockPosition("19424");
   point1 = kbGetBlockPosition("19425");
   point2 = kbGetBlockPosition("19426");
   point3 = kbGetBlockPosition("19428");
   point4 = kbGetBlockPosition("19424");
   pointCenter = kbGetBlockPosition("19423");
   pointDefend = kbGetBlockPosition("19547");


   kbSetTownLocation(pointDefend);
   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiSetAttackResponseDistance(10.0);

   // Create automata defend plan
   defendAutomata =aiPlanCreate("Automata", cPlanDefend);
   if (defendAutomata >= 0)
   {
      aiPlanAddUnitType(defendAutomata, cUnitTypeLogicalTypeLandMilitary, 0, 200, 200);    // All mil land units
      aiPlanSetDesiredPriority(defendAutomata, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0, point0);
      aiPlanSetVariableFloat(defendAutomata, cDefendPlanEngageRange, 0, 20.0);
      aiPlanSetVariableBool(defendAutomata, cDefendPlanPatrol, 0, false);
/*
      aiPlanSetNumberVariableValues(defendAutomata, cDefendPlanPatrolWaypoint, 6, true);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 0, point0);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 1, point1);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 2, point2);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 3, point3);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 4, point4);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 5, pointCenter);
      aiPlanSetVariableFloat(defendAutomata, cDefendPlanGatherPercentage, 0, 0.60); // Low, because reinforcements keep coming in.
*/
      aiPlanSetVariableFloat(defendAutomata, cDefendPlanGatherDistance, 0, 5.0);
      aiPlanSetInitialPosition(defendAutomata, pointDefend);
      aiPlanSetUnitStance(defendAutomata, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendAutomata, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendAutomata, cDefendPlanAttackTypeID, 2, true);
      aiPlanSetVariableInt(defendAutomata, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(defendAutomata, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendAutomata); 
      aiEcho("Creating Automata defend plan");
   }

   xsEnableRule("monitorDefend");




   // Create automataSPC defend plan
   defendAutomataSPC =aiPlanCreate("AutomataSPC", cPlanDefend);
   if (defendAutomataSPC >= 0)
   {
      aiPlanAddUnitType(defendAutomataSPC, cUnitTypeAutomatonSPC, 0, 200, 200);    // All automataSPC
      aiPlanSetDesiredPriority(defendAutomataSPC, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendAutomataSPC, cDefendPlanDefendPoint, 0,pointDefend);
      aiPlanSetVariableFloat(defendAutomataSPC, cDefendPlanEngageRange, 0, 60.0);
      aiPlanSetVariableBool(defendAutomataSPC, cDefendPlanPatrol, 0, false);

      aiPlanSetVariableFloat(defendAutomataSPC, cDefendPlanGatherDistance, 0, 30.0);
      aiPlanSetInitialPosition(defendAutomataSPC, pointDefend);
      aiPlanSetUnitStance(defendAutomataSPC, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendAutomataSPC, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendAutomataSPC, cDefendPlanAttackTypeID, 2, true);
      aiPlanSetVariableInt(defendAutomataSPC, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(defendAutomataSPC, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendAutomataSPC); 
      aiEcho("Creating defend plan");
   }


}


void safe(int ignore=0)    // Force both defend plans to stop patrolling and return to center
{
   aiPlanSetVariableBool(defendAutomata, cDefendPlanPatrol, 0, false);
   aiPlanSetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0, pointCenter);
	aiPlanSetVariableInt(defendAutomata, cDefendPlanCurrentWaypoint, 0, -1);		// No patrolling at all!
   aiEcho("Setting defend plan to move to center at "+pointCenter);
}



rule monitorDefend      // Watch for arrival at the destination, choose a new destination
minInterval 3
inactive
{
      vector dest = cInvalidVector;       // Where the plan should be going
      vector planVec = cInvalidVector;    // Where the plan thinks it is.
      dest = aiPlanGetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0);
      planVec = aiPlanGetLocation(defendAutomata);

      // check for arrival based on dx and dz both within 5 meters
      float dx = xsVectorGetX(dest) - xsVectorGetX(planVec);
      if (dx < 0.0)
         dx = dx * -1.0;
      float dz = xsVectorGetZ(dest) - xsVectorGetZ(planVec);
      if (dz < 0.0)
         dz = dz * -1.0;

      if ( (dx < 5.0) && (dz < 5.0) )     // We have arrived, pick a new destination
      {     // Ignores possibility of picking current one, that would just wait 3 seconds...no biggie.
         switch(aiRandInt(4))    // 0..3
         {
         case 0:
            {
               aiPlanSetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0, point0);
               aiEcho("Choosing destination 0 at "+point0);
               break;
            }
         case 1:
            {
               aiPlanSetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0, point1);
               aiEcho("Choosing destination 1 at "+point1);
               break;
            }
         case 2:
            {
               aiPlanSetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0, point2);
               aiEcho("Choosing destination 2 at "+point2);
               break;
            }
         case 3:
            {
               aiPlanSetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0, point3);
               aiEcho("Choosing destination 3 at "+point3);
               break;
            }
         }
      }
}