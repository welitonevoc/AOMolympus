// *****************************************************************************
// aomX12p3.xs - AI for XPack scenario 12, player 3
//
// Scenario designer: Jeff Brown
// AI designer: Mike Kidd
//
// INTRO (2003/04/01)
// This player starts out with nothing, and is granted a Titan by trigger at some
// point in the game.  This AI sets up an attack plan that initially attacks enemy
// buildings.  Later, I'll add a rule or aiFunc to change its targeting to the
// gaia trees when appropriate.
// 
//
// *****************************************************************************




int gAttackPlanID = -1;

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


int createAttackPlan(int titan=-1)
{
   static int count=0;

   int retVal = aiPlanCreate("Attack plan "+count, cPlanAttack);
   count = count + 1;
   aiEcho("Titans visible: "+kbUnitCount(cMyID, cUnitTypeAbstractTitan, cUnitStateAlive ));
   if (retVal < 0)
      return(retVal);

   if (aiPlanSetVariableInt(retVal, cAttackPlanPlayerID, 0, 1) == false)
      return(retVal);

//   if (aiPlanSetNumberVariableValues(retVal, cAttackPlanTargetTypeID, 3, true) == false)
//      return;

   aiPlanSetVariableInt(retVal, cAttackPlanTargetTypeID, 0, cUnitTypeBuilding);

   // Specify other continent so that armies will transport
 //  aiPlanSetNumberVariableValues( retVal, cAttackPlanTargetAreaGroups,  1, true);  
 //  aiEcho("Area group for mainland is "+kbAreaGroupGetIDByPosition(kbGetBlockPosition(cbMainland)));
 //  aiPlanSetVariableInt(retVal, cAttackPlanTargetAreaGroups, 0, kbAreaGroupGetIDByPosition(kbGetBlockPosition(cbMainland)));
   
//   aiPlanSetVariableVector(retVal, cAttackPlanGatherPoint, 0, kbUnitGetPosition(findUnit(cMyID, cUnitStateAny, cUnitTypeAbstractTitan)));
//   aiPlanSetVariableFloat(retVal, cAttackPlanGatherDistance, 0, 20.0);

   aiPlanAddUnitType(retVal, cUnitTypeAbstractTitan, 1, 1, 1);

//   aiPlanSetInitialPosition(retVal, kbGetBlockPosition(cbTownCenter));
   aiPlanSetRequiresAllNeedUnits(retVal, true);
   aiPlanSetDesiredPriority(retVal, 50);   
   aiPlanSetVariableVector(retVal, cAttackPlanGatherPoint, 0, kbUnitGetPosition(titan));
   aiPlanSetActive(retVal);
   aiEcho("Activating attack plan "+retVal+".");
   
   return(retVal);
}

void main(void)
{
  aiEcho("AI Filename='"+cFilename+"'.");
   aiRandSetSeed();

   //Calculate some areas.
   kbAreaCalculate(1200.0);
   aiSetAttackResponseDistance(10.0);
}

/*
rule waitForTitan
inactive
minInterval 5
{
  int titanID = findUnit(cMyID, cUnitStateAlive, cUnitTypeAbstractTitan);
  if (titanID >= 0)
  {
     gAttackPlanID = createAttackPlan(titanID);
     xsDisableSelf();
  }
}
*/


void wakeUp(int ignore=0)
{

     gAttackPlanID = createAttackPlan(findUnit(cMyID, cUnitStateAlive, cUnitTypeAbstractTitan));
     xsEnableRule("repeatAttack");
}



rule repeatAttack    // Recreate attack plan if it fails for debugging purposes.
inactive
minInterval 5
{
   aiEcho("Attack plan state is "+aiPlanGetState(gAttackPlanID));
   if (aiPlanGetState(gAttackPlanID) >= 0)
      return;

   aiEcho("**** Recreating attack plan.");
   gAttackPlanID = createAttackPlan(findUnit(cMyID, cUnitStateAlive, cUnitTypeAbstractTitan));
}



int kronosDie(int ignore=0)   // Stop everything that might interfere with trigger control of Kronos
{
   xsDisableRule("repeatAttack");
   aiPlanDestroy(gAttackPlanID);
}