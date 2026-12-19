// *****************************************************************************
// AoMX11p8.xs - AI for xpack scenario 11, player 10, who handles the fleeing
// villagers for player 4
/*

   Scenario Designer: Karen Sparks
   AI Designer: Mike Kidd

   06/24/2003:  This script is a near copy of player 8

*/
//
// *****************************************************************************

int defendPlan = -1;

// *****************************************************************************
//
// Simple Main
//
// *****************************************************************************

void main()
{
   aiEcho("Starting Scn11p10.xs");
   aiRandSetSeed();
   kbSetTownLocation(kbGetBlockPosition("17743"));
   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiSetAttackResponseDistance(10.0);
}


void runAway(int ignore=-1)      // Villagers have been converted, grab them and run
{
   static int count = 0;
   defendPlan =aiPlanCreate("Defend Plan "+count, cPlanDefend);
   count = count + 1;
   if (defendPlan >= 0)
   {
      aiPlanAddUnitType(defendPlan, cUnitTypeAbstractVillager, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(defendPlan, 10);                       // Way low, below scouting and attack
//      aiPlanSetVariableVector(defendPlan, cDefendPlanDefendPoint, 0, kbGetBlockPosition("17740"));
      aiPlanSetVariableFloat(defendPlan, cDefendPlanEngageRange, 0, 20.0);

      aiPlanSetVariableBool(defendPlan, cDefendPlanPatrol, 0, true);
      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanPatrolWaypoint, 2, true);
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 0, kbGetBlockPosition("17743"));
      aiPlanSetVariableVector(defendPlan, cDefendPlanPatrolWaypoint, 1, kbGetBlockPosition("17830"));
//      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherPercentage, 0, 0.90);

      aiPlanSetVariableFloat(defendPlan, cDefendPlanGatherDistance, 0, 3.0);     // Ultra tight
      aiPlanSetInitialPosition(defendPlan, kbGetBlockPosition("17743"));
      aiPlanSetUnitStance(defendPlan, cUnitStanceDefensive);

      aiPlanSetVariableInt(defendPlan, cDefendPlanRefreshFrequency, 0, 5);
//      aiPlanSetNumberVariableValues(defendPlan, cDefendPlanAttackTypeID, 2, true);
//      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
//      aiPlanSetVariableInt(defendPlan, cDefendPlanAttackTypeID, 1, cUnitTypeBuilding);

      aiPlanSetActive(defendPlan); 
      aiEcho("Creating defend plan");
   }
   xsEnableRule("killDefendPlan");
}

rule killDefendPlan     // When the defend plan has no villagers, kill it.
inactive
minInterval 10
{
   aiEcho("Villagers in defend plan: "+aiPlanGetNumberUnits(defendPlan, cUnitTypeAbstractVillager));

   if (aiPlanGetNumberUnits(defendPlan, cUnitTypeAbstractVillager) > 0)
      return;

   aiPlanDestroy(defendPlan);
   xsDisableSelf();
   aiEcho("Deleting defend plan");
}