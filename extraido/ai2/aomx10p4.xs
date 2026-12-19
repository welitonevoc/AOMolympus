// *****************************************************************************
//
// aomx10p4.xs:  AI for Xpack scenario 10, player 2.
//
// Scenario designer:  Joe Gillum
// AI designer:  Mike Kidd
//

/*
   06/10/2003:  This is a special-purpose AI.  He controls the titan and the
   escort prometheans (promethei?) that guard him.  He works as a state 
   machine driven by gState as follows:
      1)  Go to a defensive area.
      2)  Attack first wonder
      3)  Attack second wonder
      4)  Attack third wonder
      5)  Attack a random player-1 settlement, excluding the player's first base.
   Each state is implemented via a defend plan for the titan, allowing him to 
   attack buildings in a tight radius around a point.  A rule watches that area
   and resets the titan to state 1 whenever the building is destroyed.

   The prometheans are controlled via a separate defend plan, and told to defend
   the Titan, wherever he is.

  07/28/2003:  Added a mechanism to cap the promethean pop, especially on lower
  difficulty levels.  A rule checks the promethean pop, and deletes units if it's
  over the limit.

*/
//
// *****************************************************************************
include "AoMXaiUtil.xs";

int gState = 0;      // Main state variable for titan, see intro comments
int gTitanDefend = -1;     // Defend plan for titan
int gPrometheanDefend = -1;   // Defend plan for prometheans
vector target = cInvalidVector;     // Destination for Titan defend plan
int   titanID = -1;     // Titan Unit ID
int   maxAttackSize = -1;  // Max size for periods promethean attack groups
int   minAttackSize = -1;
int   lastAttackTime = 0; // Seconds
int   attackInterval = -1; // Seconds
int   maxPrometheans = -1;    // Max number of prometheans (2x for little ones)


//==============================================================================
// findUnit
//
// Will find the first unit of the given playerID
//==============================================================================
int findUnit(int playerID=0, int state=cUnitStateAny, int unitTypeID=-1)
{
   int count=-1;
   static int unitQueryID=-1;

   //If we don't have the query yet, create one.
   if (unitQueryID < 0)
      unitQueryID=kbUnitQueryCreate("miscFindUnitQuery");
   
	//Define a query to get all matching units
	if (unitQueryID != -1)
	{
		kbUnitQuerySetPlayerID(unitQueryID, playerID);
      kbUnitQuerySetUnitType(unitQueryID, unitTypeID);
      kbUnitQuerySetState(unitQueryID, state);
	}
	else
   	return(-1);

   kbUnitQueryResetResults(unitQueryID);
	int numberFound=kbUnitQueryExecute(unitQueryID);
   for (i=0; < numberFound)
      return(kbUnitQueryGetResult(unitQueryID, i));
   return(-1);
}

void main()
{
   aiEcho("Starting Scn10p4.xs");
   aiRandSetSeed();
   kbSetTownLocation(kbGetBlockPosition("2716"));
   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiSetAttackResponseDistance(10.0);

   // Find the Titan
   int query = -1;
   query = kbUnitQueryCreate("Find Titan");
   configQuery(query, cUnitTypeAbstractTitan, -1, cUnitStateAlive, 4);
   kbUnitQueryExecute(query);
   titanID = kbUnitQueryGetResult(query, 0); 

   switch(aiGetWorldDifficulty())
   {
   case cDifficultyEasy:
      {
         maxPrometheans = 2;
         maxAttackSize = 2;
         minAttackSize = 1;
         lastAttackTime = 0;
         attackInterval = 300;
         break;
      }
   case cDifficultyModerate:
      {
         maxPrometheans = 4;
         maxAttackSize = 4;
         minAttackSize = 2;
         lastAttackTime = 0;
         attackInterval = 240;
         break;
      }
   case cDifficultyHard:
      {
         maxPrometheans = 8;
         maxAttackSize = 7;
         minAttackSize = 3;
         lastAttackTime = 0;
         attackInterval = 120;
         break;
      }
   case cDifficultyNightmare:
      {
         maxPrometheans = 20;
         maxAttackSize = 10;
         minAttackSize = 5;
         lastAttackTime = 0;
         attackInterval = 60;
         break;
      }
   }

   // Create Titan Defense plan
   gTitanDefend =aiPlanCreate("Titan Defend Plan", cPlanDefend);
   if (gTitanDefend >= 0)
   {
      aiPlanAddUnitType(gTitanDefend, cUnitTypeAbstractTitan, 0, 1, 1);    // Just the titan
      aiPlanSetDesiredPriority(gTitanDefend, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(gTitanDefend, cDefendPlanDefendPoint, 0, kbGetBlockPosition("2716"));
      aiPlanSetVariableFloat(gTitanDefend, cDefendPlanEngageRange, 0, 20.0);  // Tight
      aiPlanSetVariableBool(gTitanDefend, cDefendPlanPatrol, 0, false);
      aiPlanSetVariableFloat(gTitanDefend, cDefendPlanGatherDistance, 0, 10.0);
      aiPlanSetInitialPosition(gTitanDefend, kbGetBlockPosition("2716"));
      aiPlanSetUnitStance(gTitanDefend, cUnitStancePassive);

      aiPlanSetVariableInt(gTitanDefend, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(gTitanDefend, cDefendPlanAttackTypeID, 1, true);
      aiPlanSetVariableInt(gTitanDefend, cDefendPlanAttackTypeID, 0, cUnitTypeBuilding);

      aiPlanSetActive(gTitanDefend); 
      aiEcho("Creating defend plan");
   }
   // Create Promethean Defense plan
   gPrometheanDefend =aiPlanCreate("Promethean Defend Plan", cPlanDefend);
   if (gPrometheanDefend >= 0)
   {
      aiPlanAddUnitType(gPrometheanDefend, cUnitTypePromethean, 0, 200, 200);       // All the prometheans
      aiPlanAddUnitType(gPrometheanDefend, cUnitTypePrometheanSmall, 0, 200, 200);  // And the little ones
      aiPlanSetDesiredPriority(gPrometheanDefend, 10);                              // Way low, below scouting and attack
      aiPlanSetVariableVector(gPrometheanDefend, cDefendPlanDefendPoint, 0, kbGetBlockPosition("2716"));
      aiPlanSetVariableFloat(gPrometheanDefend, cDefendPlanEngageRange, 0, 30.0);  // Somewhat tight
      aiPlanSetVariableBool(gPrometheanDefend, cDefendPlanPatrol, 0, false);
      aiPlanSetVariableFloat(gPrometheanDefend, cDefendPlanGatherDistance, 0, 20.0);
      aiPlanSetInitialPosition(gPrometheanDefend, kbGetBlockPosition("2716"));
      aiPlanSetUnitStance(gPrometheanDefend, cUnitStancePassive);
//      aiPlanSetVariableInt(gPrometheanDefend, cDefendPlanDefendTargetID, 0, titanID); 

      aiPlanSetVariableInt(gPrometheanDefend, cDefendPlanRefreshFrequency, 0, 5);
      aiPlanSetNumberVariableValues(gPrometheanDefend, cDefendPlanAttackTypeID, 1, true);
      aiPlanSetVariableInt(gPrometheanDefend, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);

      aiPlanSetActive(gPrometheanDefend); 
      aiEcho("Creating defend plan");
   }

}


void titanState(int newState = 0)
{
   gState = newState;
   aiEcho("Changing state to "+newState);
   switch(gState)
   {
   case 1:     // Retreat, defensive position  //move to position 1
      {
         target = kbGetBlockPosition("2702");
         aiEcho("Target is at "+target);
         break;
      }
   case 2:     // Attack wonder #1  //move to position 2
      {
         target = kbGetBlockPosition("2701");
         aiEcho("Target is at "+target);
         break;
      }
   case 3:     // Attack wonder #2  //move to position 3
      {
         target = kbGetBlockPosition("2703");
         aiEcho("Target is at "+target);
         break;
      }
   case 4:     // Attack wonder #3  //move to position 4
      {
         target = kbGetBlockPosition("2716");
         aiEcho("Target is at "+target);
         break;
      }

   }
   aiPlanSetVariableVector(gTitanDefend, cDefendPlanDefendPoint, 0, target);
   aiPlanSetVariableVector(gPrometheanDefend, cDefendPlanDefendPoint, 0, target);

}



rule attackGenerator
   active
   minInterval 120
{
   if ( (xsGetTime()/1000) < (lastAttackTime+attackInterval) )
      return;     // Isn't time yet

   if ( kbUnitCount(cMyID, cUnitTypePromethean, cUnitStateAlive) < minAttackSize)
      return;     // Not enough of them

   lastAttackTime = xsGetTime()/1000;  // Save the time

   vector start =  aiPlanGetVariableVector(gPrometheanDefend, cDefendPlanDefendPoint, 0);

   int   attackID=aiPlanCreate("AttackOfTheKillerPrometheans", cPlanAttack);
   if (attackID < 0)
      return;

   if (aiPlanSetVariableInt(attackID, cAttackPlanPlayerID, 0, 1) == false)
      return;

   if (aiPlanSetNumberVariableValues(attackID, cAttackPlanTargetTypeID, 3, true) == false)
      return;

   aiPlanSetVariableInt(attackID, cAttackPlanTargetTypeID, 0, cUnitTypeUnit);
   aiPlanSetVariableInt(attackID, cAttackPlanTargetTypeID, 1, cUnitTypeBuilding);
   aiPlanSetVariableInt(attackID, cAttackPlanTargetTypeID, 2, cUnitTypeAbstractWall);

   aiPlanSetVariableVector(attackID, cAttackPlanGatherPoint, 0, start);
   aiPlanSetVariableFloat(attackID, cAttackPlanGatherDistance, 0, 500.0);     // Don't gather, just go

   aiPlanAddUnitType(attackID, cUnitTypePromethean, minAttackSize, maxAttackSize, maxAttackSize);
 
   aiPlanSetInitialPosition(attackID, start);
   aiPlanSetRequiresAllNeedUnits(attackID, false);
   aiPlanSetDesiredPriority(attackID, 70);   // higher than defend plans
   aiPlanSetActive(attackID);
   aiEcho("Activating attack plan "+attackID);

}


rule prunePromes  // "Harvest" the crop if we have too many prometheans
   active
   minInterval 2
{
   // First, the big guys.
   if (kbUnitCount(cMyID, cUnitTypePromethean, cUnitStateAlive) > maxPrometheans)
   {
      aiTaskUnitDelete(findUnit(cMyID, cUnitStateAlive, cUnitTypePromethean));   // Kill one of them
      aiEcho("Deleting a big promethean.");
   }

   // Next, the little guys
   if (kbUnitCount(cMyID, cUnitTypePrometheanSmall, cUnitStateAlive) > (2*maxPrometheans))
   {
      aiTaskUnitDelete(findUnit(cMyID, cUnitStateAlive, cUnitTypePrometheanSmall));   // Kill one of them
      aiEcho("Deleting a little promethean.");
   }
}