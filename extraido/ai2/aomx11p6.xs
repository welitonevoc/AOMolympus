// *****************************************************************************
// AoMX11p6.xs - AI for xpack scenario 11, player 6
//
// Scenario designer: Karen Sparks
// AI designer: Mike Kidd
//
// This player controls spawned groups of automata.  Their role is add danger to the 
// pass between the defenseless allies (players 2-4) and the human player.  The
// 'hook' is that the player must somehow secure the passes to allow the AI villagers
// to flee to safety.
//
// This AI will organize the automata into one or multiple defend plans, with the
// number determined by difficulty.
/* Each defend plan will wander back and forth between waypoints (map center, and
   one near each AI player), killing whatever it encounters.  The defend plans will
   adjust their need/want/max numbers to allocate available units evenly.

	06.19.2003 - Changed player from 8 to 6

   2003/06/25 - Added another defend plan for regular automata, marching back
   and forth from the center to two remote marks, fighting everything.

   2003/06/25 - Complete redesign.  Now, this AI (and two clone AIs, #7 and #8) will
   control two types of myth units: automata and automataSPC.  The Automata will form
   a patrolling defend plan, and will tour their towns with occasional trips to the map 
   center.  The automataSPC will come to life when the human player invades, and 
   will form a simple point/radius defend plan.

   2003/17/25 - Replaced missing block for the Automatons.
	2003/07/18:  Added aifunc to call defend plan back to center
*/
// 
//
// *****************************************************************************


vector   point0 = cInvalidVector;      // Patrol points for automata
vector   point1 = cInvalidVector;
vector   point2 = cInvalidVector;
vector   point3 = cInvalidVector;
vector   point4 = cInvalidVector;
vector   point5 = cInvalidVector;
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
   aiEcho("Starting Scn11p6.xs");
   aiRandSetSeed();

   point0 = kbGetBlockPosition("18339");
   point1 = kbGetBlockPosition("18306");
   point2 = kbGetBlockPosition("18306");
   point3 = kbGetBlockPosition("22187");
   point4 = kbGetBlockPosition("18338");
   point5 = kbGetBlockPosition("18339");
   pointCenter = kbGetBlockPosition("18639");
   pointDefend = kbGetBlockPosition("19548");


   kbSetTownLocation(pointDefend);
   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiSetAttackResponseDistance(10.0);

   // Create automata defend plan
   defendAutomata =aiPlanCreate("Automata", cPlanDefend);
   if (defendAutomata >= 0)
   {
      aiPlanAddUnitType(defendAutomata, cUnitTypeAutomaton, 0, 200, 200);    // All automatata
      aiPlanSetDesiredPriority(defendAutomata, 10);                       // Way low, below scouting and attack
//      aiPlanSetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0, kbGetBlockPosition(pointDefend));
      aiPlanSetVariableFloat(defendAutomata, cDefendPlanEngageRange, 0, 20.0);
//      aiPlanSetVariableBool(defendAutomata, cDefendPlanPatrol, 0, false);
      
      aiPlanSetVariableBool(defendAutomata, cDefendPlanPatrol, 0, true);
      aiPlanSetNumberVariableValues(defendAutomata, cDefendPlanPatrolWaypoint, 7, true);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 0, point0);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 1, point1);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 2, point2);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 3, point3);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 4, point4);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 5, point5);
      aiPlanSetVariableVector(defendAutomata, cDefendPlanPatrolWaypoint, 6, pointCenter);
      aiPlanSetVariableFloat(defendAutomata, cDefendPlanGatherPercentage, 0, 0.60); // Low, because reinforcements keep coming in.

      aiPlanSetVariableFloat(defendAutomata, cDefendPlanGatherDistance, 0, 10.0);
      aiPlanSetInitialPosition(defendAutomata, pointDefend);
      aiPlanSetUnitStance(defendAutomata, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendAutomata, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(defendAutomata, cDefendPlanAttackTypeID, 2, true);
      aiPlanSetVariableInt(defendAutomata, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(defendAutomata, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendAutomata); 
      aiEcho("Creating Automata defend plan");
   }




   // Create automataSPC defend plan
   defendAutomataSPC =aiPlanCreate("AutomataSPC", cPlanDefend);
   if (defendAutomataSPC >= 0)
   {
      aiPlanAddUnitType(defendAutomataSPC, cUnitTypeAutomatonSPC, 0, 200, 200);    // All automataSPC
      aiPlanSetDesiredPriority(defendAutomataSPC, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(defendAutomataSPC, cDefendPlanDefendPoint, 0, pointDefend);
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


rule spew
active
mininterval 10
{
   aiEcho("Automaton count: "+kbUnitCount(cMyID, cUnitTypeAutomaton, cUnitStateAlive));
   aiEcho("AutomatonSPC count: "+kbUnitCount(cMyID, cUnitTypeAutomatonSPC, cUnitStateAlive));
}



void safe(int ignore=0)    // Force both defend plans to stop patrolling and return to center
{
   aiPlanSetVariableBool(defendAutomata, cDefendPlanPatrol, 0, false);
   aiPlanSetVariableVector(defendAutomata, cDefendPlanDefendPoint, 0, pointCenter);
	aiPlanSetVariableInt(defendAutomata, cDefendPlanCurrentWaypoint, 0, -1);		// No patrolling at all!
   aiEcho("Setting defend plan to move to center at "+pointCenter);
}
