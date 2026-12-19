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

   2003/07/17:  Trying again.  Turned out the nomad AI tended to attack the 
   green towns on the way, never attacking the blue player.  To fix this, Joe
   changed the general purpose AI to be player 6, leaving this one (as before) to 
   just run the titan and frost giants.

*/

include "AoMXaiUtil.xs";



int gDefendPlanID = -1;    // Defend plan, will be used for Titan and other units

int titanID = -1;          // Unit ID of the titan.

float traitorRange = 15.0; // How far out can the titan convert a unit?
int   traitorDelay = 10;   // Difficulty-dependent delay between conversions.
int   nextTraitorTime = 0; // At what time may traitor be used again (set by traitoring rule)

// *****************************************************************************
//
// main()
//
// *****************************************************************************
void main(void)
{
   aiEcho("AI Filename='"+cFilename+"'.");

   titanID = getUnit3(cUnitTypeAbstractTitan);

   gDefendPlanID =aiPlanCreate("Defend Plan", cPlanDefend);
   if (gDefendPlanID >= 0)
   {
      aiPlanAddUnitType(gDefendPlanID, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
      aiPlanSetDesiredPriority(gDefendPlanID, 10);                       // Way low, below scouting and attack
      aiPlanSetVariableVector(gDefendPlanID, cDefendPlanDefendPoint, 0, kbUnitGetPosition(titanID));
      aiPlanSetVariableFloat(gDefendPlanID, cDefendPlanEngageRange, 0, 40.0);
      aiPlanSetVariableBool(gDefendPlanID, cDefendPlanPatrol, 0, false);

      aiPlanSetVariableFloat(gDefendPlanID, cDefendPlanGatherDistance, 0, 20.0);
      aiPlanSetInitialPosition(gDefendPlanID, kbUnitGetPosition(titanID));
      aiPlanSetUnitStance(gDefendPlanID, cUnitStanceDefensive);

      aiPlanSetVariableInt(gDefendPlanID, cDefendPlanRefreshFrequency, 0, 5);
//      aiPlanSetNumberVariableValues(gDefendPlanID, cDefendPlanAttackTypeID, 2, true);
//      aiPlanSetVariableInt(gDefendPlanID, cDefendPlanAttackTypeID, 0, cUnitTypeUnit);
      aiPlanSetVariableInt(gDefendPlanID, cDefendPlanAttackTypeID, 0, cUnitTypeBuilding);

      aiPlanSetActive(gDefendPlanID); 
      aiEcho("Creating defend plan");
   }
   switch(aiGetWorldDifficulty())
   {
   case cDifficultyEasy:
      {
         traitorRange = 20.0;
         traitorDelay = 300;
         break;
      }
   case cDifficultyModerate:
      {
         traitorRange = 20.0;
         traitorDelay = 180;
         break;
      }
   case cDifficultyHard:
      {
         traitorRange = 30.0;
         traitorDelay = 150;
         break;
      }
   case cDifficultyNightmare:
      {
         traitorRange = 30.0;
         traitorDelay = 150;
         break;
      }
   }
}



void townDead(int dest=-1)
{
   aiEcho("Switching to town "+dest);
   switch(dest)
   {
   case 0:        
      {
         aiPlanSetVariableVector(gDefendPlanID, cDefendPlanDefendPoint, 0, kbGetBlockPosition("1160"));
         break;
      }
   case 1:    // This means it's time to recreate the defend plan, so it won't hang on the now-converted infantry.
      {
         aiPlanDestroy(gDefendPlanID);
         gDefendPlanID =aiPlanCreate("Defend Plan", cPlanDefend);
         if (gDefendPlanID >= 0)
         {
            aiPlanAddUnitType(gDefendPlanID, cUnitTypeMilitary, 0, 200, 200);    // All unassigned mil units
            aiPlanSetDesiredPriority(gDefendPlanID, 10);                       // Way low, below scouting and attack
            aiPlanSetVariableVector(gDefendPlanID, cDefendPlanDefendPoint, 0, kbUnitGetPosition(titanID));
            aiPlanSetVariableFloat(gDefendPlanID, cDefendPlanEngageRange, 0, 40.0);
            aiPlanSetVariableBool(gDefendPlanID, cDefendPlanPatrol, 0, false);

            aiPlanSetVariableFloat(gDefendPlanID, cDefendPlanGatherDistance, 0, 20.0);
            aiPlanSetInitialPosition(gDefendPlanID, kbUnitGetPosition(titanID));
            aiPlanSetUnitStance(gDefendPlanID, cUnitStanceDefensive);

            aiPlanSetVariableInt(gDefendPlanID, cDefendPlanRefreshFrequency, 0, 5);
            aiPlanSetVariableInt(gDefendPlanID, cDefendPlanAttackTypeID, 0, cUnitTypeBuilding);

            aiPlanSetActive(gDefendPlanID); 
            aiEcho("Creating defend plan");
         }
         aiPlanSetVariableVector(gDefendPlanID, cDefendPlanDefendPoint, 0, kbGetBlockPosition("1161"));
         break;
      }
   case 2:
      {
         aiPlanSetVariableVector(gDefendPlanID, cDefendPlanDefendPoint, 0, kbGetBlockPosition("1162"));
         break;
      }
   case 3:
      {
         aiPlanSetVariableVector(gDefendPlanID, cDefendPlanDefendPoint, 0, kbGetBlockPosition("1163"));
         break;
      }
   case 4:
      {
         aiPlanSetVariableVector(gDefendPlanID, cDefendPlanDefendPoint, 0, kbGetBlockPosition("1164"));
         break;
      }
   case 5:
      {
         aiPlanSetVariableVector(gDefendPlanID, cDefendPlanDefendPoint, 0, kbGetBlockPosition("1165"));
         break;
      }      
   }
}



rule useTraitor
active
minInterval 1
{
   if ( (xsGetTime()/1000) < nextTraitorTime )
      return;

   // Time is OK, let's look for units to nail.
	static int   queryID = -1;
   int unitCount = -1;
   int unitID = -1;

   if (queryID <= 0)
   {
      queryID = kbUnitQueryCreate("traitorQuery");
		kbUnitQuerySetPlayerID(queryID, 1);         
  		kbUnitQuerySetUnitType(queryID, cUnitTypeLogicalTypeValidTraitorsTarget);   
  		kbUnitQuerySetActionType(queryID, cActionGather);
      kbUnitQuerySetState(queryID, cUnitStateAliveOrBuilding);
      kbUnitQuerySetAscendingSort(queryID, true);
      kbUnitQuerySetMaximumDistance(queryID, 40.0);
   }
   kbUnitQuerySetPosition(queryID, kbUnitGetPosition(titanID));
   kbUnitQueryResetResults(queryID);
   unitCount = kbUnitQueryExecute(queryID);

   if (unitCount < 1)
   {
      aiEcho("No traitor targets found.");
      return;
   }

   aiEcho(" ");
//   aiEcho(" ");
//   echoQuery(queryID);

   int select = unitCount;
   if (select > 5)
      select = 5;
   unitID = kbUnitQueryGetResult(queryID, aiRandInt(select));
   aiEcho("Checking unit "+unitID);
/*
   float dx = 0.0;
   float dz = 0.0;
   vector unitLoc = cInvalidVector;
   vector titanLoc = cInvalidVector;

   unitLoc = kbUnitGetPosition(unitID);
   titanLoc = kbUnitGetPosition(titanID);

   dx = xsVectorGetX(unitLoc) - xsVectorGetX(titanLoc);
      if (dx < 0.0)
         dx = dx * -1.0;
   dz = xsVectorGetZ(unitLoc) - xsVectorGetZ(titanLoc);
      if (dz < 0.0)
         dz = dz * -1.0;

   if ( (dx>30) || (dz>30) )
      return;  // too far
*/

   // Let 'er rip
   aiCastGodPowerAtUnit(cTechTraitorsSPC, unitID);
   aiEcho("Casting traitor on unit "+unitID);
//   aiEcho("Dx: "+dx+"  Dz: "+dz);
   nextTraitorTime = (xsGetTime()/1000) + traitorDelay;
}