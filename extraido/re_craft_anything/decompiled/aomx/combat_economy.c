// Auto-decompiled by Ghidra 12.1.4 ARM64 | Program: aomxnocd.exe | Subsystem: combat_economy

/* ============================================================
 * Function: FUN_00446920 @ 0x00446920 (size=1760)
 * Strings: Creating console | Entering initial contexts | aiDebug | aidebug | Creating cursors | cursor_attack | cursor_workon | cursor_build | command god power icon | command no god power icon | cursor_gather | clock
 * ============================================================ */

void FUN_00446920(void)

{
  int iVar1;
  int *piVar2;
  undefined4 uVar3;
  int in_ECX;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0096ba31;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_00679b10();
  iVar1 = FUN_00401080();
  local_4 = 0;
  if (iVar1 == 0) {
    iVar1 = 0;
  }
  else {
    iVar1 = FUN_00455400();
  }
  local_4 = 0xffffffff;
  *(int *)(in_ECX + 0xd18) = iVar1;
  if (iVar1 != 0) {
    iVar1 = FUN_00401080();
    local_4 = 1;
    if (iVar1 == 0) {
      iVar1 = 0;
    }
    else {
      iVar1 = FUN_004205f0();
    }
    local_4 = 0xffffffff;
    *(int *)(in_ECX + 0xd1c) = iVar1;
    if (iVar1 != 0) {
      iVar1 = FUN_00401080();
      local_4 = 2;
      if (iVar1 == 0) {
        piVar2 = (int *)0x0;
      }
      else {
        piVar2 = (int *)FUN_0041db50();
      }
      local_4 = 0xffffffff;
      *(int **)(in_ECX + 0xec8) = piVar2;
      if (piVar2 != (int *)0x0) {
        (**(code **)(*piVar2 + 4))();
        FUN_004558e0();
        (**(code **)(**(int **)(in_ECX + 0xd18) + 0x10))();
        FUN_004268f0();
        FUN_00598330();
        FUN_005978c0();
        FUN_004268f0();
        FUN_0063fb80();
        iVar1 = FUN_00595940();
        if ((iVar1 != 0) && ((*(byte *)(iVar1 + 0x18) & 8) == 0)) {
          FUN_0063fb80();
        }
        FUN_004268f0();
        uVar3 = FUN_0063cd60(s_cursor_attack_00a0a694,1);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x18) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_workon_00a0a684,4);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x1c) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_build_00a0a674,2);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x20) = uVar3;
        uVar3 = FUN_0063cd60(s_command_god_power_icon_00a0a65c,5);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x24) = uVar3;
        uVar3 = FUN_0063cd60(s_command_no_god_power_icon_00a0a640,6);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x28) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_gather_00a0a630,3);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x2c) = uVar3;
        uVar3 = FUN_0063cd60(s_clock_00a0a628,10);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x30) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_pray_00a0a61c,0xc);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x38) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_convert_00a0a60c,0x15);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x40) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_dropfood_00a0a5fc,0x16);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x44) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_dropwood_00a0a5ec,0x17);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x48) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_dropgold_00a0a5dc,0x18);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x4c) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_empower_00a0a5cc,0x14);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x50) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_garrison_00a0a5bc,0x12);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x54) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_guard_00a0a5ac,0xf);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x58) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_patrol_00a0a59c,0x10);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x5c) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_repair_00a0a58c,0x11);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x60) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_ungarrison_00a0a578,0x13);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 100) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_select_00a0a568,0x19);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x68) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_gathergold_00a0a554,0x1a);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x6c) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_gatherwood_00a0a540,0x1b);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x70) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_gatherfood_00a0a52c,0x1c);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x74) = uVar3;
        uVar3 = FUN_0063cd60(s_Command_God_No_Isis_Icon_00a0a510,0x1d);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x78) = uVar3;
        uVar3 = FUN_0063cd60(s_command_god_no_gaia_icon_00a0a4f4,0x1e);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x7c) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_gatherfood_00a0a52c,0x1f);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x80) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_gatherfood_00a0a52c,0x20);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x84) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_gatherfood_00a0a52c,0x21);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x88) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_gatherfood_00a0a52c,0x22);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x8c) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_can_t_build_00a0a4e0,0x23);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x90) = uVar3;
        uVar3 = FUN_0063cd60(s_cursor_help_00a0a4d4,0xd);
        *(undefined4 *)(*(int *)(in_ECX + 0xd14) + 0x3c) = uVar3;
      }
    }
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_00456a10 @ 0x00456a10 (size=617)
 * Strings: market | market2 | setgather | cleargather | eject | garrison | transform | stance1 | stance2 | stance3 | townbell | returntowork
 * ============================================================ */

void FUN_00456a10(void)

{
  FUN_00401b70(0x1e,0);
  FUN_004fbe10(u_market_00a0beb0,0xffffffff,0);
  FUN_004fbe10(u_market2_00a0bea0,0xffffffff,0);
  FUN_004fbe10(u_setgather_00a0be8c,0xffffffff,0);
  FUN_004fbe10(u_cleargather_00a0be74,0xffffffff,0);
  FUN_004fbe10(u_eject_00a0be68,0xffffffff,0);
  FUN_004fbe10(u_garrison_00a0be54,0xffffffff,0);
  FUN_004fbe10(u_transform_00a0be40,0xffffffff,0);
  FUN_004fbe10(u_stance1_00a0be30,0xffffffff,0);
  FUN_004fbe10(u_stance2_00a0be20,0xffffffff,0);
  FUN_004fbe10(u_stance3_00a0be10,0xffffffff,0);
  FUN_004fbe10(u_townbell_00a08440,0xffffffff,0);
  FUN_004fbe10(u_returntowork_00a0bdf4,0xffffffff,0);
  FUN_004fbe10(u_guard_00a0bde8,0xffffffff,0);
  FUN_004fbe10(u_patrol_00a0bdd8,0xffffffff,0);
  FUN_004fbe10(u_AgeUp1_00a0bdc8,0xffffffff,0);
  FUN_004fbe10(u_AgeUp2_00a0bdb8,0xffffffff,0);
  FUN_004fbe10(u_AgeUp3_00a0bda8,0xffffffff,0);
  FUN_004fbe10(u_Repair_00a0bd98,0xffffffff,0);
  FUN_004fbe10(u_Empower_00a0bd88,0xffffffff,0);
  FUN_004fbe10(u_CombatOn_00a0bd74,0xffffffff,0);
  FUN_004fbe10(u_CombatOff_00a0bd60,0xffffffff,0);
  FUN_004fbe10(u_Formation1_00a0bd48,0xffffffff,0);
  FUN_004fbe10(u_Formation2_00a0bd30,0xffffffff,0);
  FUN_004fbe10(u_Formation3_00a0bd18,0xffffffff,0);
  FUN_004fbe10(u_Formation4_00a0bd00,0xffffffff,0);
  FUN_004fbe10(u_Delete_00a0bcf0,0xffffffff,0);
  FUN_004fbe10(u_Stop_00a0bce4,0xffffffff,0);
  FUN_004fbe10(u_Unbuild_00a0bcd4,0xffffffff,0);
  FUN_004fbe10(u_Unbuild2_00a0bcc0,0xffffffff,0);
  FUN_004fbe10(u_SummonWorkers_00a0bca4,0xffffffff,0);
  return;
}



/* ============================================================
 * Function: FUN_00526ec0 @ 0x00526ec0 (size=152)
 * Strings: UI Hitpoint Bar D
 * ============================================================ */

undefined4
FUN_00526ec0(undefined4 param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4,
            undefined4 param_5,float param_6)

{
  int iVar1;
  int *piVar2;
  undefined4 uVar3;
  undefined4 unaff_ESI;
  
  if ((DAT_00aa09f4 & 1) == 0) {
    DAT_00aa09f4 = DAT_00aa09f4 | 1;
    DAT_00aa0a68 = (**(code **)(*DAT_00a9e5a0 + 0x9c))(0,s_UI_Hitpoint_Bar_D_00a1d6d8);
  }
  piVar2 = (int *)FUN_004fe8c0(DAT_00aa0a68,1);
  if (piVar2 == (int *)0x0) {
    return 0;
  }
  (**(code **)(*piVar2 + 0x14))(0.5 - param_6 * 0.5,1);
  iVar1 = *(int *)(DAT_00a9d244 + 4);
  uVar3 = (**(code **)(*piVar2 + 0xc))
                    (unaff_ESI,0x1f8,param_3,param_3,param_3,iVar1 + 0x10,iVar1 + 0x1c,iVar1 + 0x28)
  ;
  return uVar3;
}



/* ============================================================
 * Function: FUN_00583c00 @ 0x00583c00 (size=9139)
 * Strings: Bored | Build | Convert | Death | Decay | Gather | HandAttack | Hunting | MoveByGroup | RangedAttack | Repair | Research
 * ============================================================ */

bool FUN_00583c00(void)

{
  char cVar1;
  int *in_ECX;
  undefined4 uStack_4;
  
  (**(code **)(*in_ECX + 0x2c))();
  in_ECX[0xcee] = 0;
  in_ECX[0xcef] = 100;
  FUN_00582c50(0,s_Bored_00a2186c,1);
  FUN_00582c50(1,s_Build_00a21864,0x32);
  FUN_00582c50(2,s_Convert_00a2185c,0x60);
  FUN_00582c50(3,s_Death_00a21854,100);
  FUN_00582c50(4,s_Decay_00a2184c,100);
  FUN_00582c50(5,s_Gather_00a21844,0x32);
  FUN_00582c50(6,s_HandAttack_00a21838,0x5f);
  FUN_00582c50(7,&DAT_00a21830,0x32);
  FUN_00582c50(8,s_Hunting_00a21828,0x32);
  FUN_00582c50(9,&DAT_00a21820,0);
  FUN_00582c50(10,&DAT_00a21818,0x19);
  FUN_00582c50(0xb,s_MoveByGroup_00a2180c,100);
  FUN_00582c50(0xc,s_RangedAttack_00a217fc,0x60);
  FUN_00582c50(0xd,s_Repair_00a217f4,0x32);
  FUN_00582c50(0xe,s_Research_00a217e8,100);
  FUN_00582c50(0xf,s_Train_00a217e0,100);
  FUN_00582c50(0x10,s_OverrideAnimation_00a217cc,100);
  FUN_00582c50(0x11,&DAT_00a217c4,0x5a);
  FUN_00582c50(0x12,s_Attack_00a1c1e8,0x50);
  FUN_00582c50(0x13,s_Unused0_00a217bc,100);
  FUN_00582c50(0x14,s_Wander_00a217b4,100);
  FUN_00582c50(0x15,s_Enter_00a217ac,0x50);
  FUN_00582c50(0x16,s_AutoConvert_00a217a0,10);
  FUN_00582c50(0x17,s_Birth_00a21798,100);
  FUN_00582c50(0x18,s_AreaAttack_00a2178c,0x5f);
  FUN_00582c50(0x19,s_Freeze_00a21784,0x60);
  FUN_00582c50(0x1a,s_Dormant_00a2177c,100);
  FUN_00582c50(0x1b,s_GatherPoint_00a21770,1);
  FUN_00582c50(0x1c,s_MoveAttack_00a21764,100);
  FUN_00582c50(0x1d,s_Thrown_00a2175c,100);
  FUN_00582c50(0x1e,s_Lightning_00a21750,100);
  FUN_00582c50(0x1f,s_Light_00a21748,100);
  FUN_00582c50(0x20,s_JumpAttack_00a2173c,0x60);
  FUN_00582c50(0x21,s_Unused1_00a21734,100);
  FUN_00582c50(0x22,s_Meteor_00a04010,100);
  FUN_00582c50(0x23,s_Attach_00a2172c,100);
  FUN_00582c50(0x24,s_Guide_00a21724,0x19);
  FUN_00582c50(0x25,s_JumpMove_00a21718,100);
  FUN_00582c50(0x26,s_Pickup_00a21710,0x50);
  FUN_00582c50(0x27,s_DiveBomb_00a21704,99);
  FUN_00582c50(0x28,s_Unused2_00a216fc,100);
  FUN_00582c50(0x29,s_Regenerate_00a216f0,10);
  FUN_00582c50(0x2a,&DAT_00a216ec,0x50);
  FUN_00582c50(0x2b,s_Empower_00a216e4,0x32);
  FUN_00582c50(0x2c,s_AutoGather_00a216d8,10);
  FUN_00582c50(0x2d,s_Throw_00a216d0,0x60);
  FUN_00582c50(0x2e,&DAT_00a216c8,0x60);
  FUN_00582c50(0x2f,s_Dropoff_00a216c0,0x50);
  FUN_00582c50(0x30,s_WhirlwindAttack_00a216b0,0x60);
  FUN_00582c50(0x31,s_ChargedRangedAttack_00a2169c,0x61);
  FUN_00582c50(0x32,s_Eject_00a21694,100);
  FUN_00582c50(0x33,s_FreezeAttack_00a21684,0x62);
  FUN_00582c50(0x34,s_ConvertAttack_00a21674,0x62);
  FUN_00582c50(0x35,s_Trade_00a2166c,0x50);
  FUN_00582c50(0x36,s_Guard_00a21664,0x5a);
  FUN_00582c50(0x37,s_AutoMover_00a21658,0x50);
  FUN_00582c50(0x38,s_GetOnMover_00a2164c,0x50);
  FUN_00582c50(0x39,s_Swallow_00a21644,100);
  FUN_00582c50(0x3a,&DAT_00a2163c,100);
  FUN_00582c50(0x3b,s_LightningAttack_00a2162c,0x61);
  FUN_00582c50(0x3c,s_Explore_00a21624,0x61);
  FUN_00582c50(0x3d,&DAT_00a21620,99);
  FUN_00582c50(0x3e,s_Boost_00a21618,100);
  FUN_00582c50(0x3f,s_CorpseDecay_00a2160c,100);
  FUN_00582c50(0x40,s_Teleport_00a21600,100);
  FUN_00582c50(0x41,s_BuckAttack_00a215f4,100);
  FUN_00582c50(0x42,s_TownBell_00a215e8,100);
  FUN_00582c50(0x43,s_HeroDeath_00a215dc,100);
  FUN_00582c50(0x44,s_Unbuild_00a215d4,10);
  FUN_00582c50(0x45,s_AutoLOS_00a215cc,10);
  FUN_0058ae00(0,&DAT_009fe994);
  FUN_0058ae00(1,s_Attack_00a1c1e8);
  FUN_0058ae00(2,&DAT_00a21820);
  FUN_0058ae00(3,s_Bored_00a2186c);
  FUN_0058ae00(4,s_Build_00a21864);
  FUN_0058ae00(5,s_Carry_00a215c4);
  FUN_0058ae00(6,s_Death_00a21854);
  FUN_0058ae00(7,s_Decay_00a2184c);
  FUN_0058ae00(8,s_GatherChop_00a215b8);
  FUN_0058ae00(9,s_GatherFarm_00a215ac);
  FUN_0058ae00(10,s_GatherHunt_00a215a0);
  FUN_0058ae00(0xb,s_GatherMine_00a21594);
  FUN_0058ae00(0xc,s_RangedAttack_00a217fc);
  FUN_0058ae00(0xd,&DAT_00a21590);
  FUN_0058ae00(0xe,&DAT_00a21588);
  FUN_0058ae00(0xf,&DAT_00a21580);
  FUN_0058ae00(0x10,s_PivotRight_00a21574);
  FUN_0058ae00(0x11,s_PivotLeft_00a21568);
  FUN_0058ae00(0x12,s_Birth_00a21798);
  FUN_0058ae00(0x13,s_Charging_00a2155c);
  FUN_0058ae00(0x14,s_Dormant_00a2177c);
  FUN_0058ae00(0x15,s_WalkAttack_00a21550);
  FUN_0058ae00(0x16,s_CastAttack_00a21544);
  FUN_0058ae00(0x17,&DAT_00a2153c);
  FUN_0058ae00(0x18,s_Flail_00a21534);
  FUN_0058ae00(0x19,s_Cinematic_00a098d0);
  FUN_0058ae00(0x1a,&DAT_00a216c8);
  FUN_0058ae00(0x1b,s_JumpTakeoff_00a21528);
  FUN_0058ae00(0x1c,s_JumpFly_00a21520);
  FUN_0058ae00(0x1d,s_JumpLand_00a21514);
  FUN_0058ae00(0x1e,s_Pickup_00a21710);
  FUN_0058ae00(0x1f,s_Throw_00a216d0);
  FUN_0058ae00(0x20,&DAT_00a2150c);
  FUN_0058ae00(0x21,s_Empower_00a216e4);
  FUN_0058ae00(0x22,s_LeftAttack_00a21500);
  FUN_0058ae00(0x23,s_RightAttack_00a214f4);
  FUN_0058ae00(0x24,s_BehindAttack_00a214e4);
  FUN_0058ae00(0x25,s_Convert_00a2185c);
  FUN_0058ae00(0x26,s_RangedWalkAttack_00a214d0);
  FUN_0058ae00(0x27,s_WhirlwindAttack_00a216b0);
  FUN_0058ae00(0x28,s_FreezeAttack_00a21684);
  FUN_0058ae00(0x29,s_Opened_00a214c8);
  FUN_0058ae00(0x2a,s_Closed_00a214c0);
  FUN_0058ae00(0x2b,s_Opening_00a214b8);
  FUN_0058ae00(0x2c,s_Closing_00a214b0);
  FUN_0058ae00(0x2d,s_GatherBush_00a214a4);
  FUN_0058ae00(0x2e,&DAT_00a21620);
  FUN_0058ae00(0x2f,s_TeleportIn_00a21498);
  FUN_0058ae00(0x30,s_TeleportOut_00a2148c);
  FUN_0058ae00(0x31,s_GatherFish_00a21480);
  FUN_0058ae00(0x32,&DAT_00a21830);
  FUN_0058ae00(0x33,s_Recover_00a21478);
  FUN_0058ae00(0x34,s_MaxLOS_00a21470);
  FUN_0058aff0(0,s_Select_00a21468);
  FUN_0058aff0(1,s_Attack_00a1c1e8);
  FUN_0058aff0(2,s_Grunt_00a21460);
  FUN_0058aff0(3,&PTR_LAB_00a2145c);
  FUN_0058aff0(4,s_Death_00a21854);
  FUN_0058aff0(5,s_Creation_00a21450);
  FUN_0058aff0(6,&DAT_00a21818);
  FUN_0058aff0(7,s_Acknowledge_00a21444);
  FUN_0058aff0(8,s_Exists_00a2143c);
  FUN_0058aff0(9,s_GodPowerFailed_00a2142c);
  FUN_0058aff0(10,s_Ambient_00a21424);
  FUN_0058aff0(0xb,s_RangedAttack_00a217fc);
  FUN_0058aff0(0xc,s_Pickup_00a21710);
  FUN_0058aff0(0xd,&DAT_00a216ec);
  FUN_0058aff0(0,s_sound_attackwarning_wav_00a2140c);
  FUN_0058aff0(1,s_sound_battlecry_wav_00a213f8);
  FUN_0058ae00(0,s_fireloop_00a213ec);
  FUN_0058ae00(1,s_Garrison_00a213e0);
  FUN_0058ae00(2,s_BackToWork_00a213d4);
  FUN_0058ae00(3,s_GatherPoint_00a21770);
  FUN_0058ae00(4,s_CantDoThat_00a213c8);
  FUN_0058ae00(5,s_ChatReceived_00a213b8);
  FUN_0058ae00(6,s_TownBell_00a215e8);
  FUN_0058ae00(7,s_ResearchComplete_00a213a4);
  FUN_0058ae00(8,&DAT_00a213a0);
  FUN_0058ae00(9,&DAT_00a21398);
  FUN_0058ae00(10,s_IceMono_00a21390);
  FUN_0058ae00(0xb,s_MedusaStone_00a21384);
  FUN_0058ae00(0xc,s_Wonder_00a1d8c4);
  FUN_0058ae00(0xd,s_PriestConvert_00a21374);
  FUN_0058ae00(0xe,s_IsisPreventsGP_00a21364);
  FUN_0058ae00(0xf,s_PopCapHit_00a21358);
  FUN_0058ae00(0x10,s_ConvertFinished_00a21348);
  FUN_0058ae00(0x11,s_BonusUnitCreated_00a21334);
  FUN_0058ae00(0x12,s_ShadeCreated_00a21324);
  FUN_0058ae00(0x13,s_HeroDeath_00a215dc);
  FUN_0058ae00(0x14,s_TributeReceived_00a21314);
  FUN_0058ae00(0x15,s_HeroRevive_00a21308);
  FUN_0058ae00(0x16,&DAT_00a21300);
  FUN_0058ae00(0x17,s_Arrow_00a212f8);
  FUN_0058ae00(0x18,s_UI_GameFound_00a212e8);
  FUN_0058ae00(0x19,s_HeavyFall_00a212dc);
  FUN_0058ae00(0x1a,s_UI_PrivateChat_00a212cc);
  FUN_0058ae00(0x1b,s_UI_Invitation_00a212bc);
  FUN_0058ae00(0x1c,s_UI_InvitationDeclined_00a212a4);
  FUN_0058ae00(0x1d,s_UI_InvitationAccepted_00a2128c);
  FUN_0058ae00(0x1e,s_UI_GameLocated_00a2127c);
  FUN_0058ae00(0x1f,s_OracleDone_00a21270);
  FUN_0058ae00(0x20,&DAT_00a21268);
  FUN_0058ae00(0x21,s_Resign_00a21260);
  FUN_0058ae00(0x22,s_SkyPassageIn_00a21250);
  FUN_0058ae00(0x23,s_SkyPassageOut_00a21240);
  FUN_0058ae00(0x24,s_TimeShift_00a21234);
  FUN_0058ae00(0x25,s_DeconstructionLoop_00a21220);
  FUN_0058ae00(0x26,s_RepeatOn_00a21214);
  FUN_0058ae00(0x27,s_RepeatOff_00a21208);
  FUN_0058ae00(0x28,s_PlentyVaultStolen_00a211f4);
  FUN_0058a980(0,s_Normal_00a1c2c8);
  FUN_0058a980(1,s_Quiet_00a211ec);
  FUN_0058b4d0(0,s_MaxHP_00a211e4);
  FUN_0058b4d0(1,s_AttackRange_00a211d8);
  FUN_0058b4d0(2,s_ArmorNormal_00a211cc);
  FUN_0058b4d0(3,s_ArmorPierce_00a211c0);
  FUN_0058b4d0(4,s_AttackNormal_00a211b0);
  FUN_0058b4d0(5,s_AttackPierce_00a211a0);
  FUN_0058b4d0(6,s_AttackCrush_00a21194);
  FUN_0058b4d0(7,s_Range_00a2118c);
  FUN_0058ae00(0,s_Damage_00a21184);
  FUN_0058ae00(1,s_MoveDone_00a21178);
  FUN_0058ae00(2,s_MoveFailed_00a2116c);
  FUN_0058ae00(3,s_UnderAttack_00a21160);
  FUN_0058ae00(4,s_AnimationLooped_00a21150);
  FUN_0058ae00(5,s_Killed_00a21148);
  FUN_0058ae00(6,s_Attack_00a1c1e8);
  FUN_0058ae00(7,&DAT_00a21820);
  FUN_0058ae00(8,s_ProjectileHitUnit_00a21134);
  FUN_0058ae00(9,s_ProjectileHitTerrain_00a2111c);
  FUN_0058ae00(10,s_SubActionDone_00a2110c);
  FUN_0058ae00(0xb,s_SubActionFailed_00a210fc);
  FUN_0058ae00(0xc,s_PreliminaryDeath_00a210e8);
  FUN_0058ae00(0xd,s_GenericSound_00a210d8);
  FUN_0058ae00(0xe,s_SpecificSound_00a210c8);
  FUN_0058ae00(0xf,s_SpecificSoundSet_00a210b4);
  FUN_0058ae00(0x10,s_CallForHelp_00a210a8);
  FUN_0058ae00(0x11,s_Bored_00a2186c);
  FUN_0058ae00(0x12,s_TaskUnit_00a2109c);
  FUN_0058ae00(0x13,s_SubActionSearchNeeded_00a21084);
  FUN_0058ae00(0x14,s_Retarget_00a21078);
  FUN_0058ae00(0x15,s_FootstepLeft_00a21068);
  FUN_0058ae00(0x16,s_FootstepRight_00a21058);
  FUN_0058ae00(0x17,s_Pickup_00a21710);
  FUN_0058ae00(0x18,s_Throw_00a216d0);
  FUN_0058ae00(0x19,s_TargetDied_00a2104c);
  FUN_0058ae00(0x1a,&DAT_00a21818);
  FUN_0058ae00(0x1b,s_WaypointReached_00a2103c);
  FUN_0058ae00(0x1c,s_GoneIdle_00a21030);
  FUN_0058ae00(0x1d,s_Return_00a21028);
  FUN_0058ae00(0x1e,&DAT_00a21020);
  FUN_0058ae00(0x1f,s_ChangeState_00a21014);
  FUN_0058ae00(0x20,s_TargetGone_00a21008);
  FUN_0058ae00(0x21,s_Foundation_00a20ffc);
  FUN_0058ae00(0x22,s_Failure_00a20ff4);
  FUN_0058ae00(0x23,s_Success_00a20fec);
  FUN_0058ae00(0x24,s_Train_00a217e0);
  FUN_0058ae00(0x25,s_Research_00a217e8);
  FUN_0058ae00(0x26,s_EjectUnit_00a20fe0);
  FUN_0058ae00(0x27,s_DropoffResource_00a20fd0);
  FUN_0058ae00(0x28,s_ReflectDamage_00a20fc0);
  FUN_0058ae00(0x29,s_Poison_00a20fb8);
  FUN_0058ae00(0x2a,s_MoveRetry_00a20fac);
  FUN_0058aff0(0,s_Sound_00a1cf64);
  FUN_0058aff0(1,s_TextOutput_00a20fa0);
  FUN_0058aff0(2,s_ConsoleCommand_00a20f90);
  FUN_0058aff0(3,s_SetAge_00a20f88);
  FUN_0058aff0(4,&DAT_00a20f80);
  FUN_0058aff0(5,s_TechStatus_00a20f74);
  FUN_0058aff0(6,s_ReplaceVisuals_00a20f64);
  FUN_0058aff0(7,s_CreateUnit_00a20f58);
  FUN_0058aff0(8,s_SharedLOS_00a20f4c);
  FUN_0058aff0(9,s_TextOutputAll_00a20f3c);
  FUN_0058aff0(10,s_UnitAction_00a20f30);
  FUN_0058aff0(0xb,s_Damage_00a21184);
  FUN_0058aff0(0xc,s_Death_00a21854);
  FUN_0058aff0(0xd,s_ModifyTerrain_00a20f20);
  FUN_0058aff0(0xe,s_CameraShake_00a20f14);
  FUN_0058aff0(0xf,s_CreatePower_00a20f08);
  FUN_0058aff0(0x10,s_SetName_00a20f00);
  FUN_0058ae00(0,s_Hitpoints_00a20ef4);
  FUN_0058ae00(1,s_Scale_00a20eec);
  FUN_0058ae00(2,&DAT_00a20ee8);
  FUN_0058ae00(3,s_WorkRate_00a20edc);
  FUN_0058ae00(4,&DAT_00a20ed4);
  FUN_0058ae00(5,s_CarryCapacity_00a20ec4);
  FUN_0058ae00(6,s_RETIREDObstructionSize_00a20eac);
  FUN_0058ae00(7,s_MaximumVelocity_00a20e9c);
  FUN_0058ae00(8,s_MaximumRange_00a20e8c);
  FUN_0058ae00(9,s_TrainPoints_00a20e80);
  FUN_0058ae00(10,s_Resource_00a20e74);
  FUN_0058ae00(0xb,s_InventoryAmount_00a20e64);
  FUN_0058ae00(0xc,s_Armor_00a20e5c);
  FUN_0058ae00(0xd,s_Damage_00a21184);
  FUN_0058ae00(0xe,s_UnusedUsedToBeUnitLine_00a20e44);
  FUN_0058ae00(0xf,s_MaxResource_00a20e38);
  FUN_0058ae00(0x10,s_PermanentCost_00a20e28);
  FUN_0058ae00(0x11,s_Enable_00a20e20);
  FUN_0058ae00(0x12,s_InventoryCarried_00a20e0c);
  FUN_0058ae00(0x13,s_AnimationRate_00a20dfc);
  FUN_0058ae00(0x14,s_HeroCost_00a20df0);
  FUN_0058ae00(0x15,s_FavorRatio_00a20de4);
  FUN_0058ae00(0x16,s_PopulationCap_00a20dd4);
  FUN_0058ae00(0x17,s_SetCivilization_00a20dc4);
  FUN_0058ae00(0x18,s_Market_00a1800c);
  FUN_0058ae00(0x19,s_MaximumContained_00a20db0);
  FUN_0058ae00(0x1a,s_MinimumRange_00a20da0);
  FUN_0058ae00(0x1b,s_UpgradeLevel_00a20d90);
  FUN_0058ae00(0x1c,s_ResourceTrickleRate_00a20d7c);
  FUN_0058ae00(0x1d,s_MinimumResourceTrickleRate_00a20d60);
  FUN_0058ae00(0x1e,s_MaximumResourceTrickleRate_00a20d44);
  FUN_0058ae00(0x1f,s_BonusResourceTrickleRateDecay_00a20d24);
  FUN_0058ae00(0x20,s_BaseBonusResourceTrickleRate_00a20d04);
  FUN_0058ae00(0x21,s_AdditionalBonusResourceTrickleRa_00a20cd8);
  FUN_0058ae00(0x22,s_DamageBonus_00a20ccc);
  FUN_0058ae00(0x23,s_TributePenalty_00a20cbc);
  FUN_0058ae00(0x24,s_PopulationCount_00a20cac);
  FUN_0058ae00(0x25,s_InventorySlot_00a20c9c);
  FUN_0058ae00(0x26,s_GrantedTech_00a20c90);
  FUN_0058ae00(0x27,s_WorldAtPeace_00a20c80);
  FUN_0058ae00(0x28,s_MinWorkRate_00a20c74);
  FUN_0058ae00(0x29,s_ArmorVulnerability_00a20c60);
  FUN_0058ae00(0x2a,s_PopulationCapAddition_00a20c48);
  FUN_0058ae00(0x2b,s_ActionEnable_00a20c38);
  FUN_0058ae00(0x2c,s_Lifespan_00a20c2c);
  FUN_0058ae00(0x2d,s_RechargeTime_00a20c1c);
  FUN_0058ae00(0x2e,s_BuildLimit_00a20c10);
  FUN_0058ae00(0x2f,s_AllowedAge_00a20c04);
  FUN_0058ae00(0x30,s_TrackRating_00a20bf8);
  FUN_0058ae00(0x31,s_BuildPoints_00a20bec);
  FUN_0058ae00(0x32,s_NumberProjectiles_00a20bd8);
  FUN_0058b1e0(0,s_TypeCount_00a20bcc);
  FUN_0058b1e0(1,s_TechStatus_00a20f74);
  FUN_0058b1e0(2,s_SpecificAge_00a20bc0);
  FUN_0058b1e0(3,s_Culture_00a1c178);
  FUN_0058b1e0(4,s_Civilization_00a20bb0);
  FUN_0058ae00(0,&DAT_00a217c4);
  uStack_4 = 1;
  if (in_ECX[0xe40] == 1) {
    FUN_0058bd90(s_Research_00a217e8,&uStack_4);
  }
  uStack_4 = 2;
  if (in_ECX[0xe40] == 2) {
    FUN_0058bd90(s_Train_00a217e0,&uStack_4);
  }
  uStack_4 = 3;
  if (in_ECX[0xe40] == 3) {
    FUN_0058bd90(s_Build_00a21864,&uStack_4);
  }
  uStack_4 = 4;
  if (in_ECX[0xe40] == 4) {
    FUN_0058bd90(s_SetGatherPoint_00a20ba0,&uStack_4);
  }
  uStack_4 = 5;
  if (in_ECX[0xe40] == 5) {
    FUN_0058bd90(s_CancelBuildingQueueItem_00a20b88,&uStack_4);
  }
  uStack_4 = 6;
  if (in_ECX[0xe40] == 6) {
    FUN_0058bd90(s_CreateUnit_00a20f58,&uStack_4);
  }
  uStack_4 = 7;
  if (in_ECX[0xe40] == 7) {
    FUN_0058bd90(s_DeleteUnit_00a20b7c,&uStack_4);
  }
  uStack_4 = 8;
  if (in_ECX[0xe40] == 8) {
    FUN_0058bd90(s_PropagateSharedVar_00a20b68,&uStack_4);
  }
  uStack_4 = 9;
  if (in_ECX[0xe40] == 9) {
    FUN_0058bd90(s_AddResource_00a20b5c,&uStack_4);
  }
  uStack_4 = 10;
  if (in_ECX[0xe40] == 10) {
    FUN_0058bd90(&DAT_00a20b54,&uStack_4);
  }
  uStack_4 = 0xb;
  if (in_ECX[0xe40] == 0xb) {
    FUN_0058bd90(s_CreateLogicalGroup_00a20b40,&uStack_4);
  }
  uStack_4 = 0xc;
  if (in_ECX[0xe40] == 0xc) {
    FUN_0058bd90(s_DestroyLogicalGroup_00a20b2c,&uStack_4);
  }
  uStack_4 = 0xd;
  if (in_ECX[0xe40] == 0xd) {
    FUN_0058bd90(s_AddUnitsToLogicalGroup_00a20b14,&uStack_4);
  }
  uStack_4 = 0xe;
  if (in_ECX[0xe40] == 0xe) {
    FUN_0058bd90(s_Cinematic_00a098d0,&uStack_4);
  }
  uStack_4 = 0xf;
  if (in_ECX[0xe40] == 0xf) {
    FUN_0058bd90(s_Pause_00a20b0c,&uStack_4);
  }
  uStack_4 = 0x10;
  if (in_ECX[0xe40] == 0x10) {
    FUN_0058bd90(s_SpecialPower_00a20afc,&uStack_4);
  }
  uStack_4 = 0x11;
  if (in_ECX[0xe40] == 0x11) {
    FUN_0058bd90(s_Market_00a1800c,&uStack_4);
  }
  uStack_4 = 0x12;
  if (in_ECX[0xe40] == 0x12) {
    FUN_0058bd90(s_Eject_00a21694,&uStack_4);
  }
  uStack_4 = 0x13;
  if (in_ECX[0xe40] == 0x13) {
    FUN_0058bd90(s_FileOp_00a20af4,&uStack_4);
  }
  uStack_4 = 0x14;
  if (in_ECX[0xe40] == 0x14) {
    FUN_0058bd90(s_Resign_00a21260,&uStack_4);
  }
  uStack_4 = 0x15;
  if (in_ECX[0xe40] == 0x15) {
    FUN_0058bd90(s_Console_00a20aec,&uStack_4);
  }
  uStack_4 = 0x16;
  if (in_ECX[0xe40] == 0x16) {
    FUN_0058bd90(s_Enter_00a217ac,&uStack_4);
  }
  uStack_4 = 0x17;
  if (in_ECX[0xe40] == 0x17) {
    FUN_0058bd90(s_Tribute_00a20ae4,&uStack_4);
  }
  uStack_4 = 0x18;
  if (in_ECX[0xe40] == 0x18) {
    FUN_0058bd90(s_Speed_00a20adc,&uStack_4);
  }
  uStack_4 = 0x19;
  if (in_ECX[0xe40] == 0x19) {
    FUN_0058bd90(s_UnitHP_00a20ad4,&uStack_4);
  }
  uStack_4 = 0x1a;
  if (in_ECX[0xe40] == 0x1a) {
    FUN_0058bd90(s_UnitOrientation_00a20ac4,&uStack_4);
  }
  uStack_4 = 0x1b;
  if (in_ECX[0xe40] == 0x1b) {
    FUN_0058bd90(s_AutoBuilding_00a20ab4,&uStack_4);
  }
  uStack_4 = 0x1c;
  if (in_ECX[0xe40] == 0x1c) {
    FUN_0058bd90(s_Transform_00a20aa8,&uStack_4);
  }
  uStack_4 = 0x1d;
  if (in_ECX[0xe40] == 0x1d) {
    FUN_0058bd90(s_RepairFailedBuilding_00a20a90,&uStack_4);
  }
  uStack_4 = 0x1e;
  if (in_ECX[0xe40] == 0x1e) {
    FUN_0058bd90(s_Guide_00a21724,&uStack_4);
  }
  uStack_4 = 0x1f;
  if (in_ECX[0xe40] == 0x1f) {
    FUN_0058bd90(s_StopGuiding_00a20a84,&uStack_4);
  }
  uStack_4 = 0x20;
  if (in_ECX[0xe40] == 0x20) {
    FUN_0058bd90(s_Teleport_00a21600,&uStack_4);
  }
  uStack_4 = 0x21;
  if (in_ECX[0xe40] == 0x21) {
    FUN_0058bd90(s_UnitStance_00a20a78,&uStack_4);
  }
  uStack_4 = 0x22;
  if (in_ECX[0xe40] == 0x22) {
    FUN_0058bd90(s_PlayerRelation_00a20a68,&uStack_4);
  }
  uStack_4 = 0x23;
  if (in_ECX[0xe40] == 0x23) {
    FUN_0058bd90(s_AddToInventory_00a20a58,&uStack_4);
  }
  uStack_4 = 0x24;
  if (in_ECX[0xe40] == 0x24) {
    FUN_0058bd90(s_MoveInventory_00a20a48,&uStack_4);
  }
  uStack_4 = 0x25;
  if (in_ECX[0xe40] == 0x25) {
    FUN_0058bd90(s_RemoveFromInventory_00a20a34,&uStack_4);
  }
  uStack_4 = 0x26;
  if (in_ECX[0xe40] == 0x26) {
    FUN_0058bd90(s_InsertInventory_00a20a24,&uStack_4);
  }
  uStack_4 = 0x27;
  if (in_ECX[0xe40] == 0x27) {
    FUN_0058bd90(s_UseInventoryItem_00a20a10,&uStack_4);
  }
  uStack_4 = 0x28;
  if (in_ECX[0xe40] == 0x28) {
    FUN_0058bd90(s_AssignItem_00a20a04,&uStack_4);
  }
  uStack_4 = 0x29;
  if (in_ECX[0xe40] == 0x29) {
    FUN_0058bd90(s_FillPlayerArmy_00a209f4,&uStack_4);
  }
  uStack_4 = 0x2a;
  if (in_ECX[0xe40] == 0x2a) {
    FUN_0058bd90(s_TownBell_00a215e8,&uStack_4);
  }
  uStack_4 = 0x2b;
  if (in_ECX[0xe40] == 0x2b) {
    FUN_0058bd90(s_Explore_00a21624,&uStack_4);
  }
  uStack_4 = 0x2c;
  if (in_ECX[0xe40] == 0x2c) {
    FUN_0058bd90(s_PlayAnimation_00a209e4,&uStack_4);
  }
  uStack_4 = 0x2d;
  if (in_ECX[0xe40] == 0x2d) {
    FUN_0058bd90(s_AdjustArmy_00a209d8,&uStack_4);
  }
  uStack_4 = 0x2e;
  if (in_ECX[0xe40] == 0x2e) {
    FUN_0058bd90(s_Repair_00a217f4,&uStack_4);
  }
  uStack_4 = 0x2f;
  if (in_ECX[0xe40] == 0x2f) {
    FUN_0058bd90(s_Empower_00a216e4,&uStack_4);
  }
  uStack_4 = 0x30;
  if (in_ECX[0xe40] == 0x30) {
    FUN_0058bd90(s_StatInfo_00a209cc,&uStack_4);
  }
  uStack_4 = 0x31;
  if (in_ECX[0xe40] == 0x31) {
    FUN_0058bd90(s_AIChat_00a209c4,&uStack_4);
  }
  uStack_4 = 0x32;
  if (in_ECX[0xe40] == 0x32) {
    FUN_0058bd90(s_PlayerData_00a209b8,&uStack_4);
  }
  uStack_4 = 0x33;
  if (in_ECX[0xe40] == 0x33) {
    FUN_0058bd90(s_Formation_00a209ac,&uStack_4);
  }
  uStack_4 = 0x34;
  if (in_ECX[0xe40] == 0x34) {
    FUN_0058bd90(s_Cheat_00a209a4,&uStack_4);
  }
  uStack_4 = 0x35;
  if (in_ECX[0xe40] == 0x35) {
    FUN_0058bd90(s_Unbuild_00a215d4,&uStack_4);
  }
  uStack_4 = 0x36;
  if (in_ECX[0xe40] == 0x36) {
    FUN_0058bd90(s_RepeatQueue_00a20998,&uStack_4);
  }
  uStack_4 = 0;
  if (in_ECX[0x206f] == 0) {
    FUN_0040df10(s_Foobar_00a20990,&uStack_4);
  }
  uStack_4 = 0;
  if (in_ECX[0x2090] == 0) {
    FUN_0040e060(s_Mobile_00a20988,&uStack_4);
  }
  uStack_4 = 1;
  if (in_ECX[0x2090] == 1) {
    FUN_0040e060(&DAT_00a20980,&uStack_4);
  }
  uStack_4 = 2;
  if (in_ECX[0x2090] == 2) {
    FUN_0040e060(s_Ranged_00a20978,&uStack_4);
  }
  uStack_4 = 3;
  if (in_ECX[0x2090] == 3) {
    FUN_0040e060(s_Protected_00a2096c,&uStack_4);
  }
  uStack_4 = 0;
  if (in_ECX[0x20c5] == 0) {
    FUN_0058bd90(&DAT_00a21818,&uStack_4);
  }
  uStack_4 = 1;
  if (in_ECX[0x20c5] == 1) {
    FUN_0058bd90(s_Attack_00a1c1e8,&uStack_4);
  }
  uStack_4 = 2;
  if (in_ECX[0x20c5] == 2) {
    FUN_0058bd90(s_Build_00a21864,&uStack_4);
  }
  uStack_4 = 3;
  if (in_ECX[0x20c5] == 3) {
    FUN_0058bd90(s_Train_00a217e0,&uStack_4);
  }
  uStack_4 = 4;
  if (in_ECX[0x20c5] == 4) {
    FUN_0058bd90(s_Research_00a217e8,&uStack_4);
  }
  uStack_4 = 5;
  if (in_ECX[0x20c5] == 5) {
    FUN_0058bd90(&DAT_00a217c4,&uStack_4);
  }
  uStack_4 = 6;
  if (in_ECX[0x20c5] == 6) {
    FUN_0058bd90(s_Gather_00a21844,&uStack_4);
  }
  uStack_4 = 7;
  if (in_ECX[0x20c5] == 7) {
    FUN_0058bd90(s_Explore_00a21624,&uStack_4);
  }
  uStack_4 = 8;
  if (in_ECX[0x20c5] == 8) {
    FUN_0058bd90(&DAT_00a20f80,&uStack_4);
  }
  uStack_4 = 9;
  if (in_ECX[0x20c5] == 9) {
    FUN_0058bd90(s_Progression_00a20960,&uStack_4);
  }
  uStack_4 = 10;
  if (in_ECX[0x20c5] == 10) {
    FUN_0058bd90(s_BuildWall_00a20954,&uStack_4);
  }
  uStack_4 = 0xb;
  if (in_ECX[0x20c5] == 0xb) {
    FUN_0058bd90(&DAT_00a1d884,&uStack_4);
  }
  uStack_4 = 0xc;
  if (in_ECX[0x20c5] == 0xc) {
    FUN_0058bd90(&DAT_00a2094c,&uStack_4);
  }
  uStack_4 = 0xd;
  if (in_ECX[0x20c5] == 0xd) {
    FUN_0058bd90(s_HuntAggressive_00a2093c,&uStack_4);
  }
  uStack_4 = 0xe;
  if (in_ECX[0x20c5] == 0xe) {
    FUN_0058bd90(&DAT_009ff52c,&uStack_4);
  }
  uStack_4 = 0xf;
  if (in_ECX[0x20c5] == 0xf) {
    FUN_0058bd90(&DAT_00a20934,&uStack_4);
  }
  uStack_4 = 0x10;
  if (in_ECX[0x20c5] == 0x10) {
    FUN_0058bd90(s_Empower_00a216e4,&uStack_4);
  }
  uStack_4 = 0x11;
  if (in_ECX[0x20c5] == 0x11) {
    FUN_0058bd90(s_Transport_00a20928,&uStack_4);
  }
  uStack_4 = 0x12;
  if (in_ECX[0x20c5] == 0x12) {
    FUN_0058bd90(s_DropoffResource_00a20fd0,&uStack_4);
  }
  uStack_4 = 0x13;
  if (in_ECX[0x20c5] == 0x13) {
    FUN_0058bd90(s_GatherRelic_00a2091c,&uStack_4);
  }
  uStack_4 = 0x14;
  if (in_ECX[0x20c5] == 0x14) {
    FUN_0058bd90(s_AttackStrategy_00a2090c,&uStack_4);
  }
  uStack_4 = 0x15;
  if (in_ECX[0x20c5] == 0x15) {
    FUN_0058bd90(s_GodPower_00a20900,&uStack_4);
  }
  uStack_4 = 0x16;
  if (in_ECX[0x20c5] == 0x16) {
    FUN_0058bd90(s_Defend_00a208f8,&uStack_4);
  }
  uStack_4 = 0x17;
  if (in_ECX[0x20c5] == 0x17) {
    FUN_0058bd90(s_Reserve_00a208f0,&uStack_4);
  }
  uStack_4 = 0x18;
  if (in_ECX[0x20c5] == 0x18) {
    FUN_0058bd90(&DAT_00a208e8,&uStack_4);
  }
  uStack_4 = 0x19;
  if (in_ECX[0x20c5] == 0x19) {
    FUN_0058bd90(s_Tower_00a1d824,&uStack_4);
  }
  uStack_4 = 0x1a;
  if (in_ECX[0x20c5] == 0x1a) {
    FUN_0058bd90(s_GatherGoal_00a208dc,&uStack_4);
  }
  uStack_4 = 0x1b;
  if (in_ECX[0x20c5] == 0x1b) {
    FUN_0058bd90(s_Repair_00a217f4,&uStack_4);
  }
  uStack_4 = 0x1c;
  if (in_ECX[0x20c5] == 0x1c) {
    FUN_0058bd90(s_Trade_00a2166c,&uStack_4);
  }
  FUN_0058ae00(0,s_Generic_00a208d4);
  FUN_005860f0(1,s_TempUnit_00a208c8);
  FUN_005860f0(2,s_Lightning_00a21750);
  FUN_005860f0(3,s_Frost_00a04040);
  FUN_005860f0(4,s_Locust_00a208c0);
  FUN_005860f0(5,s_Teleport_00a21600);
  FUN_005860f0(6,s_Meteor_00a04010);
  FUN_005860f0(7,s_Inferno_00a208b8);
  FUN_005860f0(8,s_Healing_00a208b0);
  FUN_005860f0(9,s_Enrage_00a208a8);
  FUN_005860f0(10,s_Clone_00a208a0);
  FUN_005860f0(0xb,s_DamageUnit_00a20894);
  FUN_005860f0(0xc,s_Tornado_00a04100);
  FUN_005860f0(0xd,&DAT_00a03a84);
  FUN_005860f0(0xe,s_Undermine_00a03abc);
  FUN_005860f0(0xf,s_SnowStorm_00a20888);
  FUN_005860f0(0x10,s_Bronze_00a03954);
  FUN_005860f0(0x11,s_Peace_00a20880);
  FUN_005860f0(0x12,s_Prosperity_00a0365c);
  FUN_005860f0(0x13,s_Eclipse_00a0361c);
  FUN_005860f0(0x14,s_ShowUnit_00a20874);
  FUN_005860f0(0x15,&DAT_00a035b0);
  FUN_005860f0(0x16,&DAT_00a035ac);
  FUN_005860f0(0x17,s_TechActivate_00a20864);
  FUN_005860f0(0x18,s_AnimalMagnet_00a20854);
  FUN_005860f0(0x19,s_HealingSpring_00a20844);
  FUN_005860f0(0x1a,s_SwapUnit_00a20838);
  FUN_005860f0(0x1b,s_Rebellion_00a2082c);
  FUN_005860f0(0x1c,s_Sandstorm_00a03528);
  FUN_005860f0(0x1d,s_Earthquake_00a034b4);
  FUN_005860f0(0x1e,s_Plenty_00a034f4);
  FUN_005860f0(0x1f,s_ForestFire_00a20820);
  FUN_005860f0(0x20,s_FlamingWeapons_00a20810);
  FUN_005860f0(0x21,s_DwarvenMines_00a20800);
  FUN_005860f0(0x22,s_Pestilence_00a03410);
  FUN_005860f0(0x23,s_ReverseTime_00a207f4);
  FUN_005860f0(0x24,s_Traitors_00a027b0);
  FUN_005860f0(0x25,s_Volcano_00a027a0);
  FUN_005860f0(0x26,s_Tremor_00a02760);
  FUN_005860f0(0x27,s_TartarianGate_00a207e4);
  FUN_005860f0(0x28,s_Vortex_00a02618);
  FUN_005860f0(0x29,s_Hesperides_00a025c4);
  FUN_005860f0(0x2a,s_Chaos_00a027a8);
  FUN_005860f0(0x2b,s_Spiders_00a025a4);
  FUN_005860f0(0x2c,s_Heroize_00a0259c);
  FUN_005860f0(0x2d,s_Implode_00a0257c);
  FUN_005860f0(0x2e,s_TitanGate_00a02558);
  FUN_005860f0(0x2f,s_GaiaForest_00a207d8);
  FUN_005860f0(0x30,s_Carnivora_00a207cc);
  FUN_00586230(0,s_Resource_00a20e74);
  FUN_00586230(1,s_Hitpoints_00a20ef4);
  FUN_00586230(2,s_Reward_00a207c4);
  FUN_00586230(3,s_Fatigue_00a207bc);
  FUN_00585fc0(0,s_Aggressive_00a207b0);
  FUN_00585fc0(1,s_Defensive_00a207a4);
  FUN_00585fc0(2,s_Passive_00a2079c);
  cVar1 = FUN_00586a40();
  return cVar1 != '\0';
}



/* ============================================================
 * Function: FUN_00586370 @ 0x00586370 (size=1739)
 * Strings: Building | MilitaryBuilding | EconomicBuilding | Dropsite | Resource | HuntedResource | MinedResource | LandResource | WaterResource | Projectile | Nature | SpecialPowers
 * ============================================================ */

undefined4 FUN_00586370(void)

{
  int iVar1;
  int in_ECX;
  int local_4;
  
  iVar1 = *(int *)(in_ECX + 0x296c);
  FUN_0058ab70(iVar1,&DAT_00a10b78);
  FUN_0058ab70(iVar1 + 1,&DAT_00a21b68);
  FUN_0058ab70(iVar1 + 2,s_Building_00a21b5c);
  FUN_0058ab70(iVar1 + 3,s_MilitaryBuilding_00a21b48);
  FUN_0058ab70(iVar1 + 4,s_EconomicBuilding_00a21b34);
  FUN_0058ab70(iVar1 + 5,s_Dropsite_00a21b28);
  FUN_0058ab70(iVar1 + 6,s_Resource_00a20e74);
  FUN_0058ab70(iVar1 + 7,s_HuntedResource_00a21b18);
  FUN_0058ab70(iVar1 + 8,s_MinedResource_00a21b08);
  FUN_0058ab70(iVar1 + 9,s_LandResource_00a21af8);
  FUN_0058ab70(iVar1 + 10,s_WaterResource_00a21ae8);
  FUN_0058ab70(iVar1 + 0xb,s_Projectile_00a21adc);
  FUN_0058ab70(iVar1 + 0xc,s_Nature_009ff614);
  FUN_0058ab70(iVar1 + 0xd,s_SpecialPowers_00a21acc);
  FUN_0058ab70(iVar1 + 0xe,s_Unattackable_00a21abc);
  FUN_0058ab70(iVar1 + 0xf,s_AbstractTemple_00a21aac);
  FUN_0058ab70(iVar1 + 0x10,s_Military_00a21aa0);
  FUN_0058ab70(iVar1 + 0x11,&DAT_00a21a98);
  FUN_0058ab70(iVar1 + 0x12,&DAT_00a21a90);
  FUN_0058ab70(iVar1 + 0x13,s_AbstractInfantry_00a21a7c);
  FUN_0058ab70(iVar1 + 0x14,s_AbstractCavalry_00a21a6c);
  FUN_0058ab70(iVar1 + 0x15,s_AbstractArcher_00a21a5c);
  FUN_0058ab70(iVar1 + 0x16,s_AbstractVillager_00a10b80);
  FUN_0058ab70(iVar1 + 0x17,s_AbstractFarm_00a21a4c);
  FUN_0058ab70(iVar1 + 0x18,s_AbstractDock_00a21a3c);
  FUN_0058ab70(iVar1 + 0x19,s_InventoryHolder_00a21a2c);
  FUN_0058ab70(iVar1 + 0x1a,s_InventoryItem_00a21a1c);
  FUN_0058ab70(iVar1 + 0x1b,s_UseableItem_00a21a10);
  FUN_0058ab70(iVar1 + 0x1c,s_StrengthBonus_00a21a00);
  FUN_0058ab70(iVar1 + 0x1d,s_TradeableTo_00a219f4);
  FUN_0058ab70(iVar1 + 0x1e,s_TradeableFrom_00a219e4);
  FUN_0058ab70(iVar1 + 0x1f,s_AbstractSiegeWeapon_00a219d0);
  FUN_0058ab70(iVar1 + 0x20,s_FlyingUnit_00a219c4);
  FUN_0058ab70(iVar1 + 0x21,s_MythUnit_00a219b8);
  FUN_0058ab70(iVar1 + 0x22,s_Economic_00a219ac);
  local_4 = iVar1 + 0x23;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_Ranged_00a20978,&local_4);
  }
  local_4 = iVar1 + 0x24;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_FastSpeed_00a219a0,&local_4);
  }
  local_4 = iVar1 + 0x25;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_AverageSpeed_00a21990,&local_4);
  }
  local_4 = iVar1 + 0x26;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_SlowSpeed_00a21984,&local_4);
  }
  local_4 = iVar1 + 0x27;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_Generic_00a208d4,&local_4);
  }
  local_4 = iVar1 + 0x28;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_UnitClass_00a21978,&local_4);
  }
  local_4 = iVar1 + 0x29;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_BuildingClass_00a21968,&local_4);
  }
  local_4 = iVar1 + 0x2a;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_NatureClass_00a2195c,&local_4);
  }
  local_4 = iVar1 + 0x2b;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_EmbellishmentClass_00a21948,&local_4);
  }
  local_4 = iVar1 + 0x2c;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_TestClass_00a2193c,&local_4);
  }
  local_4 = iVar1 + 0x2d;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_E3Class_00a21934,&local_4);
  }
  local_4 = iVar1 + 0x2e;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(&PTR_LAB_00a21930,&local_4);
  }
  local_4 = iVar1 + 0x2f;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_ActionGather_00a21920,&local_4);
  }
  local_4 = iVar1 + 0x30;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_ActionTrain_00a21914,&local_4);
  }
  local_4 = iVar1 + 0x31;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_ActionBuild_00a21908,&local_4);
  }
  local_4 = iVar1 + 0x32;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_ActionAttack_00a218f8,&local_4);
  }
  local_4 = iVar1 + 0x33;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_ActionTrickle_00a218e8,&local_4);
  }
  local_4 = iVar1 + 0x34;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(&DAT_009ff52c,&local_4);
  }
  local_4 = iVar1 + 0x35;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_Transport_00a20928,&local_4);
  }
  local_4 = iVar1 + 0x36;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_AbstractWall_00a218d8,&local_4);
  }
  local_4 = iVar1 + 0x37;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_Herdable_00a218cc,&local_4);
  }
  local_4 = iVar1 + 0x38;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_AbstractSettlement_00a09dd0,&local_4);
  }
  local_4 = iVar1 + 0x39;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_BuildingsThatShoot_00a218b8,&local_4);
  }
  local_4 = iVar1 + 0x3a;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_MythUnitGodPower_00a218a4,&local_4);
  }
  local_4 = iVar1 + 0x3b;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_AbstractTitan_00a21894,&local_4);
  }
  local_4 = iVar1 + 0x3c;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_AbstractTradeUnit_00a21880,&local_4);
  }
  local_4 = iVar1 + 0x3d;
  if ((-1 < local_4) && (local_4 == *(int *)(in_ECX + 0x144))) {
    FUN_0058ba10(s_LokiHero_00a21874,&local_4);
  }
  return 1;
}



/* ============================================================
 * Function: FUN_005a2920 @ 0x005a2920 (size=421)
 * Strings: D:\titan\armor.cpp
 * ============================================================ */

float10 FUN_005a2920(undefined4 param_1,undefined4 param_2,int param_3,undefined4 param_4,
                    float param_5)

{
  uint uVar1;
  char cVar2;
  int in_ECX;
  uint uVar3;
  float10 fVar4;
  
  if (param_3 == 0) {
    return (float10)0.0;
  }
  cVar2 = FUN_005a1fb0(param_1,param_2);
  if (cVar2 == '\0') {
    return (float10)0.0;
  }
  cVar2 = FUN_00444530(1);
  if (cVar2 == '\x01') {
    return (float10)0.0;
  }
  fVar4 = (float10)*(float *)(param_3 + 4);
  if (0.0 < *(float *)(param_3 + 8)) {
    fVar4 = (float10)FUN_0068f280(2,*(float *)(param_3 + 4),*(float *)(param_3 + 8),
                                  s_D__titan_armor_cpp_00a23188,0x25a);
  }
  if (1e-06 <= *(float *)(in_ECX + 4)) {
    if (fVar4 < (float10)1e-06) {
      return (float10)0.0;
    }
    uVar1 = *(uint *)(in_ECX + 8);
    uVar3 = uVar1 & 1;
    if (uVar3 == 0) {
      fVar4 = fVar4 - (float10)*(float *)(in_ECX + 4);
    }
    else {
      if (*(float *)(in_ECX + 4) <= 0.0) {
        *(undefined4 *)(in_ECX + 4) = 0;
      }
      if (1.0 <= *(float *)(in_ECX + 4)) {
        *(undefined4 *)(in_ECX + 4) = 0x3f800000;
      }
      fVar4 = ((float10)1.0 - (float10)*(float *)(in_ECX + 4)) * fVar4;
      if ((fVar4 <= (float10)*(float *)(param_3 + 4)) || ((uVar1 & 8) == 0)) {
        if ((fVar4 < (float10)1e-06) && ((uVar1 & 0x10) != 0)) {
          fVar4 = (float10)0.0;
        }
      }
      else {
        fVar4 = (float10)*(float *)(param_3 + 4);
      }
    }
    fVar4 = fVar4 * (float10)param_5;
    if ((uVar1 & 4) != 0) {
      if ((uVar3 != 0) && (fVar4 < (float10)*(float *)(*(int *)(DAT_00a9d244 + 0x140) + 0x454))) {
        return (float10)*(float *)(*(int *)(DAT_00a9d244 + 0x140) + 0x454);
      }
      if ((uVar3 == 0) && (fVar4 < (float10)*(float *)(*(int *)(DAT_00a9d244 + 0x140) + 0x450))) {
        fVar4 = (float10)*(float *)(*(int *)(DAT_00a9d244 + 0x140) + 0x450);
      }
    }
  }
  return fVar4;
}



/* ============================================================
 * Function: FUN_005cecc0 @ 0x005cecc0 (size=58)
 * Strings: Builder | Gatherer | Empower | WaterTransport | Trade | Unknown
 * ============================================================ */

char * FUN_005cecc0(undefined4 param_1)

{
  switch(param_1) {
  case 0:
    return s_Builder_00a23ccc;
  case 1:
    return s_Gatherer_00a23cd4;
  case 2:
    return s_Empower_00a23ce0;
  case 3:
    return &DAT_00a23ce8;
  case 4:
    return s_WaterTransport_00a23cf0;
  case 5:
    return s_Trade_00a23d00;
  default:
    return s_Unknown_00a23cc4;
  }
}



/* ============================================================
 * Function: FUN_006535e0 @ 0x006535e0 (size=591)
 * Strings: damagetype | percentflag
 * ============================================================ */

undefined4 FUN_006535e0(undefined4 param_1,undefined4 param_2)

{
  int iVar1;
  char cVar2;
  undefined4 uVar3;
  undefined1 *puVar4;
  int local_20;
  int local_1c;
  float local_18;
  int local_14;
  int local_10;
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00985400;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004fbd10();
  local_4 = 0;
  FUN_004fbd10();
  local_4._0_1_ = 1;
  local_18 = 0.0;
  uVar3 = FUN_004fcc40(&local_18);
  cVar2 = FUN_0067b7e0(uVar3);
  if (cVar2 != '\0') {
    cVar2 = FUN_00658c70(param_2,s_damagetype_00a27664,&local_1c);
    if (cVar2 != '\0') {
      puVar4 = &DAT_00a9d314;
      if (local_1c != 0) {
        puVar4 = *(undefined1 **)(local_1c + 8);
      }
      if (puVar4 != (undefined1 *)0x0) {
        local_14 = -1;
        uVar3 = FUN_00581ed0(puVar4);
        cVar2 = FUN_0040e510(puVar4,uVar3,&local_14);
        iVar1 = local_14;
        if ((cVar2 != '\0') && (local_14 != -1)) {
          cVar2 = FUN_00658c70(param_2,s_percentflag_00a27658,&local_20);
          if (cVar2 == '\0') {
            local_4 = (uint)local_4._1_3_ << 8;
            FUN_004f31b0();
            local_4 = 0xffffffff;
            FUN_004f31b0();
            ExceptionList = local_c;
            return 0;
          }
          local_10 = 0;
          if (local_20 == 0) {
            puVar4 = &DAT_00a9d314;
          }
          else {
            puVar4 = *(undefined1 **)(local_20 + 8);
          }
          cVar2 = FUN_0067b800(puVar4,&local_10);
          if (cVar2 == '\0') {
            local_4 = (uint)local_4._1_3_ << 8;
            FUN_004f31b0();
            local_4 = 0xffffffff;
            FUN_004f31b0();
            ExceptionList = local_c;
            return 0;
          }
          if (local_10 != 1) {
            if (0.0 <= local_18) {
              if (1.0 < local_18) {
                local_18 = 1.0;
              }
            }
            else {
              local_18 = 0.0;
            }
          }
          FUN_005a2ea0(iVar1,local_18,local_10 == 1);
          local_4 = (uint)local_4._1_3_ << 8;
          FUN_004f31b0();
          local_4 = 0xffffffff;
          FUN_004f31b0();
          ExceptionList = local_c;
          return 1;
        }
      }
      local_4 = (uint)local_4._1_3_ << 8;
      FUN_004f31b0();
      local_4 = 0xffffffff;
      FUN_004f31b0();
      ExceptionList = local_c;
      return 0;
    }
  }
  local_4 = (uint)local_4._1_3_ << 8;
  FUN_004f31b0();
  local_4 = 0xffffffff;
  FUN_004f31b0();
  ExceptionList = local_c;
  return 0;
}



/* ============================================================
 * Function: FUN_00655370 @ 0x00655370 (size=6533)
 * Strings: PortraitIcon | DisplayNameID | EditorNameID | CultureIcon | MaxHitpoints | InitialHitpoints | MaxVelocity | UnitType | UnitAIType | FormationCategory
 * ============================================================ */

undefined4 FUN_00655370(void)

{
  code *pcVar1;
  undefined1 *puVar2;
  char cVar3;
  undefined4 uVar4;
  int in_ECX;
  undefined1 *local_c;
  code *local_8;
  code *local_4;
  
  local_c = &LAB_0064f770;
  uVar4 = FUN_008776b0(&DAT_00a27db0);
  cVar3 = FUN_0040e510(&DAT_00a27db0,uVar4,0);
  if (cVar3 == '\0') {
    pcVar1 = *(code **)(in_ECX + 0x14);
    FUN_0040e320(pcVar1 + 1,0);
    FUN_004f38f0(&DAT_00a27db0);
    FUN_006590f0(&local_c);
    local_8 = pcVar1;
    FUN_006590f0(&local_8);
  }
  local_8 = (code *)&LAB_0064f7c0;
  uVar4 = FUN_008776b0(&DAT_00a27da8);
  cVar3 = FUN_0040e510(&DAT_00a27da8,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(&DAT_00a27da8);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064f7f0;
  uVar4 = FUN_008776b0(s_PortraitIcon_00a27d98);
  cVar3 = FUN_0040e510(s_PortraitIcon_00a27d98,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_PortraitIcon_00a27d98);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064f8e0;
  uVar4 = FUN_008776b0(s_DisplayNameID_00a27d88);
  cVar3 = FUN_0040e510(s_DisplayNameID_00a27d88,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_DisplayNameID_00a27d88);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064f930;
  uVar4 = FUN_008776b0(s_EditorNameID_00a27d78);
  cVar3 = FUN_0040e510(s_EditorNameID_00a27d78,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_EditorNameID_00a27d78);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064f980;
  uVar4 = FUN_008776b0(s_CultureIcon_00a27d6c);
  cVar3 = FUN_0040e510(s_CultureIcon_00a27d6c,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_CultureIcon_00a27d6c);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fa70;
  uVar4 = FUN_008776b0(s_MaxHitpoints_00a27d5c);
  cVar3 = FUN_0040e510(s_MaxHitpoints_00a27d5c,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_MaxHitpoints_00a27d5c);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fac0;
  uVar4 = FUN_008776b0(s_InitialHitpoints_00a27d48);
  cVar3 = FUN_0040e510(s_InitialHitpoints_00a27d48,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_InitialHitpoints_00a27d48);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fb10;
  uVar4 = FUN_008776b0(s_MaxVelocity_00a27d3c);
  cVar3 = FUN_0040e510(s_MaxVelocity_00a27d3c,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_MaxVelocity_00a27d3c);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fb60;
  uVar4 = FUN_008776b0(s_UnitType_00a27d30);
  cVar3 = FUN_0040e510(s_UnitType_00a27d30,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_UnitType_00a27d30);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fca0;
  uVar4 = FUN_008776b0(s_UnitAIType_00a27d24);
  cVar3 = FUN_0040e510(s_UnitAIType_00a27d24,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_UnitAIType_00a27d24);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fce0;
  uVar4 = FUN_008776b0(s_FormationCategory_00a27d10);
  cVar3 = FUN_0040e510(s_FormationCategory_00a27d10,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_FormationCategory_00a27d10);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00654230;
  uVar4 = FUN_008776b0(&DAT_00a20ee8);
  cVar3 = FUN_0040e510(&DAT_00a20ee8,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(&DAT_00a20ee8);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fdb0;
  uVar4 = FUN_008776b0(s_PopulationCount_00a20cac);
  cVar3 = FUN_0040e510(s_PopulationCount_00a20cac,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_PopulationCount_00a20cac);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00654290;
  uVar4 = FUN_008776b0(&DAT_00a20ed4);
  cVar3 = FUN_0040e510(&DAT_00a20ed4,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(&DAT_00a20ed4);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fe00;
  uVar4 = FUN_008776b0(s_TrainPoints_00a20e80);
  cVar3 = FUN_0040e510(s_TrainPoints_00a20e80,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_TrainPoints_00a20e80);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_006543b0;
  uVar4 = FUN_008776b0(s_CarryCapacity_00a20ec4);
  cVar3 = FUN_0040e510(s_CarryCapacity_00a20ec4,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_CarryCapacity_00a20ec4);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_0064fe50;
  uVar4 = FUN_008776b0(s_Bounty_00a27d08);
  cVar3 = FUN_0040e510(s_Bounty_00a27d08,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_Bounty_00a27d08);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&DAT_0064ff70;
  uVar4 = FUN_008776b0(s_BountyFactor_00a27cf8);
  cVar3 = FUN_0040e510(s_BountyFactor_00a27cf8,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_BountyFactor_00a27cf8);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = FUN_00653ca0;
  uVar4 = FUN_008776b0(s_Train_00a217e0);
  cVar3 = FUN_0040e510(s_Train_00a217e0,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_Train_00a217e0);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_006531c0;
  uVar4 = FUN_008776b0(s_SoundVariant_00a27ce8);
  cVar3 = FUN_0040e510(s_SoundVariant_00a27ce8,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_SoundVariant_00a27ce8);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650090;
  uVar4 = FUN_008776b0(s_ContainedAttack_00a27cd8);
  cVar3 = FUN_0040e510(s_ContainedAttack_00a27cd8,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_ContainedAttack_00a27cd8);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_006500e0;
  uVar4 = FUN_008776b0(s_ContainedSpeedBonus_00a27cc4);
  cVar3 = FUN_0040e510(s_ContainedSpeedBonus_00a27cc4,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_ContainedSpeedBonus_00a27cc4);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650130;
  uVar4 = FUN_008776b0(s_ObstructionRadius_00a27cb0);
  cVar3 = FUN_0040e510(s_ObstructionRadius_00a27cb0,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_ObstructionRadius_00a27cb0);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650180;
  uVar4 = FUN_008776b0(s_ObstructionRadiusX_00a27c9c);
  cVar3 = FUN_0040e510(s_ObstructionRadiusX_00a27c9c,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_ObstructionRadiusX_00a27c9c);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_006501d0;
  uVar4 = FUN_008776b0(s_ObstructionRadiusZ_00a27c88);
  cVar3 = FUN_0040e510(s_ObstructionRadiusZ_00a27c88,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_ObstructionRadiusZ_00a27c88);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650220;
  uVar4 = FUN_008776b0(&DAT_00a27c80);
  cVar3 = FUN_0040e510(&DAT_00a27c80,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(&DAT_00a27c80);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650260;
  uVar4 = FUN_008776b0(s_AllowedHeightVariance_00a27c68);
  cVar3 = FUN_0040e510(s_AllowedHeightVariance_00a27c68,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_AllowedHeightVariance_00a27c68);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_006502b0;
  uVar4 = FUN_008776b0(s_WanderDistance_00a27c58);
  cVar3 = FUN_0040e510(s_WanderDistance_00a27c58,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_WanderDistance_00a27c58);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650300;
  uVar4 = FUN_008776b0(s_BuildPoints_00a20bec);
  cVar3 = FUN_0040e510(s_BuildPoints_00a20bec,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_BuildPoints_00a20bec);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650350;
  uVar4 = FUN_008776b0(s_BuildingWorkRate_00a27c44);
  cVar3 = FUN_0040e510(s_BuildingWorkRate_00a27c44,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_BuildingWorkRate_00a27c44);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_006503a0;
  uVar4 = FUN_008776b0(s_IdleTimeout_00a27c38);
  cVar3 = FUN_0040e510(s_IdleTimeout_00a27c38,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_IdleTimeout_00a27c38);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_006503f0;
  uVar4 = FUN_008776b0(s_BoredTimeout_00a27c28);
  cVar3 = FUN_0040e510(s_BoredTimeout_00a27c28,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_BoredTimeout_00a27c28);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650440;
  uVar4 = FUN_008776b0(s_RechargeTime_00a20c1c);
  cVar3 = FUN_0040e510(s_RechargeTime_00a20c1c,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_RechargeTime_00a20c1c);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650490;
  uVar4 = FUN_008776b0(s_TurnRadius_00a27c1c);
  cVar3 = FUN_0040e510(s_TurnRadius_00a27c1c,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_TurnRadius_00a27c1c);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_006504e0;
  uVar4 = FUN_008776b0(s_MinimapShape_00a27c0c);
  cVar3 = FUN_0040e510(s_MinimapShape_00a27c0c,uVar4,0);
  if (cVar3 == '\0') {
    puVar2 = *(undefined1 **)(in_ECX + 0x14);
    FUN_0040e320(puVar2 + 1,0);
    FUN_004f38f0(s_MinimapShape_00a27c0c);
    FUN_006590f0(&local_8);
    local_c = puVar2;
    FUN_006590f0(&local_c);
  }
  local_8 = (code *)&LAB_00650530;
  FUN_00658e20(s_MinimapSize_00a27c00,&local_8);
  local_8 = (code *)&LAB_00650580;
  FUN_00658e20(s_Lifespan_00a20c2c,&local_8);
  local_8 = (code *)&LAB_006505d0;
  FUN_00658e20(s_PopulationCapAddition_00a20c48,&local_8);
  local_8 = FUN_00653a10;
  FUN_00658e20(&DAT_00a27bf8,&local_8);
  local_8 = FUN_00654eb0;
  FUN_00658e20(s_Contain_00a27bf0,&local_8);
  local_8 = (code *)&LAB_006506f0;
  FUN_00658e20(s_ExcludedBy_00a27be4,&local_8);
  local_8 = (code *)&LAB_00653290;
  FUN_00658e20(s_InitialResource_00a27bd4,&local_8);
  local_8 = (code *)&LAB_00650620;
  FUN_00658e20(s_AllowedCulture_00a27bc4,&local_8);
  local_8 = (code *)&LAB_00653420;
  FUN_00658e20(s_AllowedAge_00a20c04,&local_8);
  local_8 = (code *)&LAB_00650880;
  FUN_00658e20(s_DeadReplacement_00a27bb4,&local_8);
  local_8 = (code *)&LAB_00650950;
  FUN_00658e20(s_BirthReplacement_00a27ba0,&local_8);
  local_8 = (code *)&LAB_00650580;
  FUN_00658e20(s_Lifespan_00a20c2c,&local_8);
  local_8 = (code *)&LAB_00650af0;
  FUN_00658e20(s_BuildLimit_00a20c10,&local_8);
  local_8 = (code *)&LAB_00650b40;
  FUN_00658e20(s_MaxContained_00a27b90,&local_8);
  local_8 = (code *)&LAB_00650b90;
  FUN_00658e20(s_RolloverTextID_00a27b80,&local_8);
  local_8 = (code *)&LAB_00650be0;
  FUN_00658e20(s_RolloverAbilitiesID_00a27b6c,&local_8);
  local_8 = (code *)&LAB_00650c30;
  FUN_00658e20(s_RolloverBonusDamageID_00a27b54,&local_8);
  local_8 = (code *)&LAB_00650c80;
  FUN_00658e20(s_RolloverUseAgainstID_00a27b3c,&local_8);
  local_8 = (code *)&LAB_00650cd0;
  FUN_00658e20(s_RolloverCounterWithID_00a27b24,&local_8);
  local_8 = (code *)&LAB_00650d20;
  FUN_00658e20(s_RolloverUpgradeAtID_00a27b10,&local_8);
  local_8 = (code *)&LAB_00650d70;
  FUN_00658e20(s_ProjectileProtoUnit_00a27afc,&local_8);
  local_8 = FUN_00653470;
  FUN_00658e20(s_Decay_00a2184c,&local_8);
  local_8 = (code *)&LAB_00650e90;
  FUN_00658e20(s_SocketProtoUnit_00a27aec,&local_8);
  local_8 = FUN_006535e0;
  FUN_00658e20(s_Armor_00a20e5c,&local_8);
  local_8 = FUN_00653830;
  FUN_00658e20(s_ButtonPos_00a27ae0,&local_8);
  local_8 = FUN_00653a10;
  FUN_00658e20(&DAT_00a27bf8,&local_8);
  local_8 = FUN_00653ca0;
  FUN_00658e20(s_Train_00a217e0,&local_8);
  local_8 = FUN_00653f30;
  FUN_00658e20(s_HeightBob_00a27ad4,&local_8);
  local_8 = FUN_00654070;
  FUN_00658e20(s_MinimapColor_00a27ac4,&local_8);
  local_8 = (code *)&LAB_00650e40;
  FUN_00658e20(s_ResourceDecay_00a27ab4,&local_8);
  local_8 = FUN_00654540;
  FUN_00658e20(s_Action_00a27aac,&local_8);
  local_8 = (code *)&LAB_00650f60;
  FUN_00658e20(s_AutoAttackRange_00a27a9c,&local_8);
  local_8 = (code *)&LAB_00650fb0;
  FUN_00658e20(s_ResourceSubType_00a27a8c,&local_8);
  local_8 = (code *)&LAB_00654820;
  FUN_00658e20(s_MovementType_00a27a7c,&local_8);
  local_8 = (code *)&LAB_00650a20;
  FUN_00658e20(s_Footprint_00a27a70,&local_8);
  local_8 = (code *)&LAB_00651080;
  FUN_00658e20(s_CreationFadeTime_00a27a5c,&local_8);
  local_8 = (code *)&LAB_006510d0;
  FUN_00658e20(s_ProjectileSpinPeriod_00a27a44,&local_8);
  local_8 = (code *)&LAB_00651120;
  FUN_00658e20(s_TurnRate_00a27a38,&local_8);
  local_8 = (code *)&LAB_00654890;
  FUN_00658e20(s_InitialUnitAIStance_00a27a24,&local_8);
  local_8 = (code *)&LAB_00651170;
  FUN_00658e20(s_PartisanType_00a27a14,&local_8);
  local_8 = (code *)&LAB_00651240;
  FUN_00658e20(s_PartisanCount_00a27a04,&local_8);
  local_8 = (code *)&LAB_00651290;
  FUN_00658e20(s_CorpseDecalTime_00a279f4,&local_8);
  local_8 = (code *)&LAB_006512e0;
  FUN_00658e20(s_CorpseDecayDelay_00a279e0,&local_8);
  local_8 = (code *)&LAB_00651330;
  FUN_00658e20(s_BallisticSplashProto_00a279c8,&local_8);
  local_8 = (code *)&LAB_00651400;
  FUN_00658e20(s_BallisticBounceProto_00a279b0,&local_8);
  local_8 = (code *)&LAB_006514d0;
  FUN_00658e20(s_BallisticImpactProto_00a27998,&local_8);
  local_8 = FUN_006515a0;
  FUN_00658e20(&DAT_00a27990,&local_8);
  local_4 = FUN_00651760;
  FUN_00658e20(s_MinRate_00a27988,&local_4);
  local_4 = FUN_00651920;
  FUN_00658e20(s_AnimationRate_00a20dfc,&local_4);
  local_4 = FUN_00651a10;
  FUN_00658e20(s_MaximumRange_00a20e8c,&local_4);
  local_4 = FUN_00651b00;
  FUN_00658e20(s_MinimumRange_00a20da0,&local_4);
  local_4 = FUN_00651bf0;
  FUN_00658e20(s_Range_00a2118c,&local_4);
  local_4 = FUN_00651ce0;
  FUN_00658e20(s_TypedMaximumRange_00a27974,&local_4);
  local_4 = FUN_00651ea0;
  FUN_00658e20(s_TypedMinimumRange_00a27960,&local_4);
  local_4 = FUN_00652060;
  FUN_00658e20(s_TypedRange_00a27954,&local_4);
  local_4 = FUN_00652220;
  FUN_00658e20(s_DamageBonus_00a20ccc,&local_4);
  local_4 = FUN_006523e0;
  FUN_00658e20(s_Accuracy_00a27948,&local_4);
  local_4 = (code *)&LAB_006524d0;
  FUN_00658e20(s_Persistent_00a246c4,&local_4);
  local_4 = (code *)&LAB_006524e0;
  FUN_00658e20(s_RandomizedDamageBonus_00a27930,&local_4);
  local_4 = FUN_00654a90;
  FUN_00658e20(s_Damage_00a21184,&local_4);
  local_4 = FUN_00654cf0;
  FUN_00658e20(s_DamageMax_00a27924,&local_4);
  local_4 = (code *)&LAB_006524f0;
  FUN_00658e20(s_Active_00a246d0,&local_4);
  local_4 = (code *)&LAB_00652500;
  FUN_00658e20(s_Inactive_00a27918,&local_4);
  local_4 = (code *)&LAB_00652510;
  FUN_00658e20(s_AttackAction_00a27908,&local_4);
  local_4 = (code *)&LAB_00652520;
  FUN_00658e20(s_ChargeAction_00a278f8,&local_4);
  local_4 = (code *)&LAB_00652530;
  FUN_00658e20(s_NoWorkOnFrozenUnits_00a278e4,&local_4);
  local_4 = (code *)&LAB_00652540;
  FUN_00658e20(s_WorkOnFrozenUnits_00a278d0,&local_4);
  local_4 = (code *)&LAB_00652550;
  FUN_00658e20(s_NoWorkOnStoneUnits_00a278bc,&local_4);
  local_4 = (code *)&LAB_00652560;
  FUN_00658e20(s_WorkOnStoneUnits_00a278a8,&local_4);
  local_4 = (code *)&LAB_00652570;
  FUN_00658e20(s_NoWorkOnChaosedUnits_00a27890,&local_4);
  local_4 = (code *)&LAB_00652580;
  FUN_00658e20(s_WorkOnChaosedUnits_00a2787c,&local_4);
  local_4 = (code *)&LAB_00652590;
  FUN_00658e20(s_SingleWorker_00a2786c,&local_4);
  local_4 = (code *)&LAB_006525a0;
  FUN_00658e20(s_SingleUse_00a27860,&local_4);
  local_4 = FUN_00652690;
  FUN_00658e20(s_AccuracyReductionFactor_00a27848,&local_4);
  local_4 = FUN_00652790;
  FUN_00658e20(s_AimBonus_00a2783c,&local_4);
  local_4 = FUN_00652890;
  FUN_00658e20(s_SpreadFactor_00a2782c,&local_4);
  local_4 = FUN_00652990;
  FUN_00658e20(s_MaxSpread_00a27820,&local_4);
  local_4 = FUN_00652a90;
  FUN_00658e20(s_TrackRating_00a20bf8,&local_4);
  local_4 = FUN_00652b90;
  FUN_00658e20(s_UnintentionalDamageMultiplier_00a27800,&local_4);
  local_4 = FUN_00652c90;
  FUN_00658e20(s_HeightBonusMultiplier_00a277e8,&local_4);
  local_4 = FUN_00652d90;
  FUN_00658e20(s_NumberProjectiles_00a20bd8,&local_4);
  local_4 = FUN_00652ea0;
  FUN_00658e20(s_Bounces_00a277e0,&local_4);
  local_4 = FUN_00652fb0;
  FUN_00658e20(s_ProjectileID_00a277d0,&local_4);
  local_4 = FUN_00654a60;
  FUN_00658e20(s_VolleyMode_00a277c4,&local_4);
  local_4 = (code *)&LAB_006525b0;
  FUN_00658e20(s_AddResourcesToInventory_00a277ac,&local_4);
  local_4 = (code *)&LAB_006525c0;
  FUN_00658e20(s_AddResourcesFasterWhenOwned_00a27790,&local_4);
  local_4 = (code *)&LAB_006525d0;
  FUN_00658e20(s_UseAlternativeLightning_00a27778,&local_4);
  local_4 = (code *)&LAB_006525e0;
  FUN_00658e20(s_MuteDamage_00a2776c,&local_4);
  local_4 = (code *)&LAB_006525f0;
  FUN_00658e20(s_ConvertByEnemyOnly_00a27758,&local_4);
  local_4 = (code *)&LAB_00652600;
  FUN_00658e20(s_ReflectDamage_00a20fc0,&local_4);
  local_4 = (code *)&LAB_00652610;
  FUN_00658e20(s_GiveAttackBoost_00a27748,&local_4);
  local_4 = (code *)&LAB_00652620;
  FUN_00658e20(s_GiveSpeedBoost_00a27738,&local_4);
  local_4 = (code *)&LAB_00652630;
  FUN_00658e20(s_Poison_00a20fb8,&local_4);
  local_4 = (code *)&LAB_00652640;
  FUN_00658e20(s_NoSFX_00a27730,&local_4);
  local_4 = (code *)&LAB_00652650;
  FUN_00658e20(s_ConvertToGaia_00a27720,&local_4);
  local_4 = (code *)&LAB_00652660;
  FUN_00658e20(s_AcidAttack_00a27714,&local_4);
  local_4 = (code *)&LAB_00652670;
  FUN_00658e20(s_LinearShockwave_00a27704,&local_4);
  local_4 = (code *)&LAB_00652680;
  FUN_00658e20(s_CircularShockwave_00a276f0,&local_4);
  local_4 = FUN_006530c0;
  FUN_00658e20(s_MaxHeight_00a276e4,&local_4);
  return 1;
}



/* ============================================================
 * Function: FUN_006574d0 @ 0x006574d0 (size=6013)
 * Strings: NoUnitAI | NotPlayerPlaceable | StartEnabled | NotAlive | TieToWaterSurface | FlyingUnit | NoTieToGround | Collideable | NonCollideable | Immoveable | NoHPBar | DieAtZeroHitpoints
 * ============================================================ */

void FUN_006574d0(int param_1,char *param_2)

{
  byte *pbVar1;
  int iVar2;
  
  iVar2 = stricmp(s_NoUnitAI_00a28b14,param_2);
  if (iVar2 != 0) {
    iVar2 = stricmp(s_NotPlayerPlaceable_00a28b00,param_2);
    if (iVar2 == 0) {
      iVar2 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x308) + 0x14c);
      if (((iVar2 == -1) || (iVar2 = *(int *)(DAT_00aa1ebc + 8) + iVar2 * 0x24, iVar2 == 0)) ||
         ((*(byte *)(iVar2 + 0x18) & 8) != 0)) {
        **(byte **)(param_1 + 100) = **(byte **)(param_1 + 100) & 0xfd;
        return;
      }
    }
    else {
      iVar2 = stricmp(s_StartEnabled_00a28af0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 4);
        *pbVar1 = *pbVar1 | 0x80;
        *(undefined1 *)(param_1 + 0x150) = 1;
        return;
      }
      iVar2 = stricmp(s_NotAlive_00a28ae4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 0x70) + 1);
        *pbVar1 = *pbVar1 & 0xfe;
        return;
      }
      iVar2 = stricmp(s_TieToWaterSurface_00a28ad0,param_2);
      if (iVar2 == 0) {
        pbVar1 = *(byte **)(param_1 + 100);
        *pbVar1 = *pbVar1 | 0x40;
        pbVar1 = *(byte **)(param_1 + 100);
        *pbVar1 = *pbVar1 & 0xf7;
        return;
      }
      iVar2 = stricmp(s_FlyingUnit_00a219c4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 4);
        *pbVar1 = *pbVar1 | 1;
        pbVar1 = *(byte **)(param_1 + 100);
        *pbVar1 = *pbVar1 & 0xfb;
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 4);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_NoTieToGround_00a28ac0,param_2);
      if (iVar2 == 0) {
        **(byte **)(param_1 + 100) = **(byte **)(param_1 + 100) & 0xf7;
        return;
      }
      iVar2 = stricmp(s_Collideable_00a28ab4,param_2);
      if (iVar2 == 0) {
        **(byte **)(param_1 + 100) = **(byte **)(param_1 + 100) | 4;
        return;
      }
      iVar2 = stricmp(s_NonCollideable_00a28aa4,param_2);
      if (iVar2 == 0) {
        **(byte **)(param_1 + 100) = **(byte **)(param_1 + 100) & 0xfb;
        return;
      }
      iVar2 = stricmp(s_Immoveable_00a28a98,param_2);
      if (iVar2 == 0) {
        **(byte **)(param_1 + 100) = **(byte **)(param_1 + 100) | 0x10;
        return;
      }
      iVar2 = stricmp(s_NoHPBar_00a28a90,param_2);
      if (iVar2 == 0) {
        **(byte **)(param_1 + 100) = **(byte **)(param_1 + 100) & 0xdf;
        return;
      }
      iVar2 = stricmp(s_DieAtZeroHitpoints_00a28a7c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_DoNotDieAtZeroHitpoints_00a28a64,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 & 0xdf;
        return;
      }
      iVar2 = stricmp(s_DieAtZeroResources_00a28a50,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_DoNotDieAtZeroResources_00a28a38,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 & 0xbf;
        return;
      }
      iVar2 = stricmp(s_ValidateResourceInventory_00a28a1c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_DoNotValidateResourceInventory_00a289fc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 & 0x7f;
        return;
      }
      iVar2 = stricmp(s_NoBloodOnDeath_00a289ec,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 & 0xfd;
        return;
      }
      iVar2 = stricmp(s_BloodOnDeath_00a289dc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_DoesNotHaveGatherPoint_00a289c4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 & 0xfe;
        return;
      }
      iVar2 = stricmp(s_HasGatherPoint_00a289b4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_PlayerPlaceable_00a289a4,param_2);
      if (iVar2 == 0) {
        **(byte **)(param_1 + 100) = **(byte **)(param_1 + 100) | 2;
        return;
      }
      iVar2 = stricmp(s_NonSolid_00a28998,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_Selectable_00a2898c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_NotSelectable_00a2897c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 & 0xef;
        return;
      }
      iVar2 = stricmp(s_FlattenGround_00a2896c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_FadeInOnCreation_00a28958,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_ObscuresUnits_00a28948,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_ObscuredByUnits_00a28938,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 2);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_DoNotShowOnMinimap_00a28924,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 3);
        *pbVar1 = *pbVar1 & 0xfe;
        return;
      }
      iVar2 = stricmp(s_NonAutoFormedUnit_00a28910,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 3);
        *pbVar1 = *pbVar1 & 0xfd;
        return;
      }
      iVar2 = stricmp(s_DontRotateObstruction_00a288f8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 3);
        *pbVar1 = *pbVar1 & 0xfb;
        return;
      }
      iVar2 = stricmp(s_DoNotCreateUnitGroupAutomaticall_00a288d4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 3);
        *pbVar1 = *pbVar1 & 0xf7;
        return;
      }
      iVar2 = stricmp(s_VisibleUnderFog_00a288c4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_VisibleUnderFogIfGaia_00a288ac,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_AlphaFadeLifespan_00a28898,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 3);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_Wanders_00a28890,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 3);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_CollidesWithProjectiles_00a28878,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 3);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_Projectile_00a21adc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 1);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_DontFadeInOnBuild_00a28864,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 3);
        *pbVar1 = *pbVar1 & 0xdf;
        return;
      }
      iVar2 = stricmp(s_NotSearchable_00a28854,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 4);
        *pbVar1 = *pbVar1 & 0xfb;
        return;
      }
      iVar2 = stricmp(s_HasRuins_00a28848,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 4);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_UnlimitedSupply_00a28838,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 4);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_FaceOutwards_00a28828,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 4);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_SnapPlacement_00a28818,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 4);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_SplitAtMaxInventory_00a28804,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 5);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_FadeOutDuringDeathAnimation_00a287e8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 5);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_ForceToGaia_00a287dc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 5);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_DoNotYawDuringMovement_00a287c4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 5);
        *pbVar1 = *pbVar1 & 0xf7;
        return;
      }
      iVar2 = stricmp(s_MarketAbility_00a287b4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 5);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_GivesLOSToAll_00a287a4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 5);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_Doppled_00a2879c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 5);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_NotDeleteable_00a2878c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 5);
        *pbVar1 = *pbVar1 & 0x7f;
        return;
      }
      iVar2 = stricmp(s_GarrisonAttack_00a2877c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 6);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_GarrisonBonus_00a2876c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 6);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_GarrisonSpeedBonus_00a28758,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 8);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_DestroyProjectile_00a28744,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 6);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_OnlyInEditor_00a28734,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 6);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_StartDormant_00a28724,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 6);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_CannotAttackDisabledUnits_00a28708,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 6);
        *pbVar1 = *pbVar1 & 0xdf;
        return;
      }
      iVar2 = stricmp(s_AlwaysShowButton_00a286f4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 6);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_OrientUnitWithGround_00a286dc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 6);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_AlwaysFullColorAsCursor_00a286c4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 7);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_ConstrainOrientation_00a286ac,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 7);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_InitialGarrisonOnly_00a28698,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 7);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_WallBuild_00a2868c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 7);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_ShowGarrisonButton_00a28678,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 7);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_NotCommandable_00a28668,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 7);
        *pbVar1 = *pbVar1 & 0xbf;
        return;
      }
      iVar2 = stricmp(s_KillOnAnimLoop_00a28658,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 7);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_AlwaysCheckCollisions_00a28640,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 8);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_AreaDamageConstant_00a2862c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 8);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_NoIdleActions_00a2861c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 8);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_FireDamage_00a28610,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 8);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_FieldAbilityLimited_00a285fc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 8);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_NoProjectileDamage_00a285e8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 8);
        *pbVar1 = *pbVar1 & 0xdf;
        return;
      }
      iVar2 = stricmp(s_DestroySocket_00a285d8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 8);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_PlaceAnywhere_00a285c8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 9);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_ProjectileTerrainOnly_00a285b0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 9);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_PlayerOwnsObstruction_00a28598,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 9);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_PlaceSocketWhenPlacing_00a28580,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 9);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_PrayableTo_00a28574,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 9);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_StartOnAnimationUpdate_00a2855c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 9);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_StartOnNoUpdate_00a2854c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 9);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_DeadReplacementDuringDeathAction_00a28528,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 9);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_RequiresMaintenance_00a28514,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 10);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_AnnounceConversion_00a28500,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 10);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_SelectWithObstruction_00a284e8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 10);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_ConvertOnStartBuild_00a284d4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 10);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_PlaceAsFoundation_00a284c0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 10);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_ConvertToGaiaAtZeroHitpoints_00a284a0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 10);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_MakeUnbuiltAtZeroHitpoints_00a28484,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 10);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_ExcludeFromPlaytest_00a28470,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xb);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_SolidFoundation_00a28460,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xb);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_HideGarrisonFlag_00a2844c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xb);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_DoppleOnlyWhenDead_00a28438,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xb);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_UpgradeSocket_00a28428,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xb);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_RevertToSocketAtZeroHitpoints_00a28408,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xb);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_DirectProjectile_00a283f4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xb);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_ForceBuildingData_00a283e0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xb);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_DontDestroyAfterUsed_00a283c8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xc);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_ChargedAttacks_00a283b8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xc);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_LeftAttack_00a21500,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xc);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_RightAttack_00a214f4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xc);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_BehindAttack_00a214e4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xc);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_ResourceLimitedAttack_00a283a0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xc);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_DecalStickToWaterSurface_00a28384,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xc);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_AllowAutoGarrison_00a28370,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xc);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_Relic_00a1d850,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xd);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_OverrideInitialGarrison_00a28358,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xd);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_TownBellButton_00a28348,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xd);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_MeteredGarrison_00a28338,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xd);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_RevealFoundation_00a28324,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xd);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_ColorTransformNonGaia_00a2830c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xd);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_DamageToUpgrade_00a282fc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xd);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_ApplyHandicapTraining_00a282e4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xd);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_Tracked_00a282dc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xe);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_VisibleOwnerOnly_00a282c8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xe);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_NavalUnit_00a282bc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xe);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_HideFromHelp_00a282ac,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xe);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_HideResourceInventory_00a28294,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xe);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_NotRotateable_00a28284,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xe);
        *pbVar1 = *pbVar1 & 0xdf;
        return;
      }
      iVar2 = stricmp(s_DestroyUnderBuilding_00a2826c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 10);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_NotScalable_00a28260,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xe);
        *pbVar1 = *pbVar1 & 0xbf;
        return;
      }
      iVar2 = stricmp(s_GodPowerExclusion_00a2824c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xe);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_Invulnerable_00a2823c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xf);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_DeadReplaceOnlyOnTimeout_00a28220,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xf);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_SingleGatherer_00a28210,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xf);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_InvulnerableIfGaia_00a281fc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xf);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_CorpseDecays_00a281ec,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xf);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_NeverShowButton_00a281dc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xf);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_HideHitpointsIfGaia_00a281c8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xf);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_FlareOnFullyBuilt_00a281b4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0xf);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_AnnounceFoundationStarted_00a28198,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_VictoryBuilding_00a28188,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_PaintTextureWhenPlacing_00a28170,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 7);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_Burnable_00a28164,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_MutateDopples_00a28154,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_InvalidTownBellLocation_00a2813c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_UseObstructionOnMinimap_00a28124,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_UseAlignedObstructionOnMinimap_00a28104,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_UseObstructionOnMinimap_00a28124,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_RenderAfterWater_00a280f0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x10);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_DontSortAlphaPolys_00a280dc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x11);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_DontMarkExtraFog_00a280c8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x11);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_VisibleUnderFogOnlyAfterSeen_00a280a8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x11);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_RMCanRotate_00a2809c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x11);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_HeroDeath_00a215dc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x11);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_HealableDeath_00a2808c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x13);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_TrainOnce_00a28080,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x11);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_VariationLocked_00a28070,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x11);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_ExperienceUnit_00a28060,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x11);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_FadeOutDecalOnDeath_00a2804c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x12);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_AnnounceDestruction_00a28038,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x12);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_BattleMusicTrigger_00a28024,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x12);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_ForceRotateable_00a28014,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x12);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_AdjustPositionOnTerrainCollision_00a27ff0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x12);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_HeroName1_00a27fe4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x12);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_HeroName2_00a27fd8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x12);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_HideCostFromDetailHelp_00a27fc0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x12);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_PreventsWallBuilding_00a27fa8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x13);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_SharedGarrison_00a27f98,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x13);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_SuperDeathReplacement_00a27f80,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x13);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_HideOnGodPickerScreens_00a27f68,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x13);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_GodPowerExclusionHesperides_00a27f4c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x13);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_GatherDirectToPlayer_00a27f34,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x13);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_DiesAfterDoingPickupAction_00a27f18,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x13);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_DestroyWhenCompleted_00a27f00,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x14);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_ShowCounterForBuildProgress_00a27ee4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x14);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_DamageToBuildPercent_00a27ecc,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x14);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_KillsTargetAfterPickupAction_00a27eac,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x14);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_DoNotAutoAttack_00a27e9c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x14);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_ShakesCameraOnMoveAndAttack_00a27e80,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x14);
        *pbVar1 = *pbVar1 | 0x20;
        return;
      }
      iVar2 = stricmp(s_UseAlternateGarrisonFlag_00a27e64,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x14);
        *pbVar1 = *pbVar1 | 0x40;
        return;
      }
      iVar2 = stricmp(s_HasDummyTargetPoints_00a27e4c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x14);
        *pbVar1 = *pbVar1 | 0x80;
        return;
      }
      iVar2 = stricmp(s_ArmoredFoundation_00a27e38,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x15);
        *pbVar1 = *pbVar1 | 1;
        return;
      }
      iVar2 = stricmp(s_SummonWorkersButton_00a27e24,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x15);
        *pbVar1 = *pbVar1 | 2;
        return;
      }
      iVar2 = stricmp(s_PlaySoundOnConversion_00a27e0c,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x15);
        *pbVar1 = *pbVar1 | 4;
        return;
      }
      iVar2 = stricmp(s_ForceBattleMusic_00a27df8,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x15);
        *pbVar1 = *pbVar1 | 8;
        return;
      }
      iVar2 = stricmp(s_UseTitanGateMinimap_00a27de4,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x15);
        *pbVar1 = *pbVar1 | 0x10;
        return;
      }
      iVar2 = stricmp(s_RotateReplacement_00a27dd0,param_2);
      if (iVar2 == 0) {
        pbVar1 = (byte *)(*(int *)(param_1 + 100) + 0x15);
        *pbVar1 = *pbVar1 | 0x20;
      }
    }
  }
  return;
}



/* ============================================================
 * Function: FUN_0067f7c0 @ 0x0067f7c0 (size=6566)
 * Strings: Hitpoints | Speed
 * ============================================================ */

void FUN_0067f7c0(void)

{
  char cVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  undefined4 uVar7;
  undefined4 *puVar8;
  int in_ECX;
  uint uVar9;
  int *piVar10;
  int local_64;
  undefined1 auStack_60 [4];
  int local_5c;
  uint local_58;
  int local_54;
  int *local_50;
  undefined4 auStack_4c [7];
  int iStack_30;
  int iStack_2c;
  int iStack_1c;
  void *pvStack_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_009868f3;
  pvStack_c = ExceptionList;
  piVar10 = (int *)0x0;
  ExceptionList = &pvStack_c;
  local_5c = in_ECX;
  if (*(int *)(in_ECX + 0x164) < 0) {
    ExceptionList = &pvStack_c;
    *(undefined4 *)(in_ECX + 0x164) = 1;
    iVar2 = *(int *)(in_ECX + 0x164);
    while (iVar2 < 0) {
      iVar2 = *(int *)(in_ECX + 0x164) << 1;
      *(int *)(in_ECX + 0x164) = iVar2;
    }
    iVar2 = *(int *)(in_ECX + 0x164);
    local_50 = (int *)FUN_00401080(iVar2 * 4 + 4);
    local_4 = 0;
    if (local_50 != (int *)0x0) {
      piVar10 = local_50 + 1;
      *local_50 = iVar2;
      FUN_004ce2ba(piVar10,4,iVar2,FUN_004fbd10,thunk_FUN_004fd150);
    }
    local_4 = 0xffffffff;
    iVar2 = in_ECX;
    if (piVar10 != (int *)0x0) {
      uVar9 = (0 < (int)*(uint *)(in_ECX + 0x160)) - 1 & *(uint *)(in_ECX + 0x160);
      if (*(int *)(in_ECX + 0x15c) != 0) {
        iVar2 = 0;
        if (0 < (int)uVar9) {
          do {
            FUN_004fcf20(*(int *)(in_ECX + 0x15c) + iVar2 * 4);
            iVar2 = iVar2 + 1;
          } while (iVar2 < (int)uVar9);
        }
        if (*(int *)(in_ECX + 0x15c) != 0) {
          FUN_00401d80(3);
        }
      }
      *(int **)(in_ECX + 0x15c) = piVar10;
      goto LAB_0067f89a;
    }
  }
  else {
LAB_0067f89a:
    *(undefined4 *)(in_ECX + 0x160) = 0;
    iVar2 = local_5c;
  }
  if (*(int *)(iVar2 + 0x178) < 0) {
    *(undefined4 *)(iVar2 + 0x178) = 1;
    iVar3 = *(int *)(iVar2 + 0x178);
    while (iVar3 < 0) {
      iVar3 = *(int *)(iVar2 + 0x178) << 1;
      *(int *)(iVar2 + 0x178) = iVar3;
    }
    iVar3 = FUN_00401080(*(int *)(iVar2 + 0x178) << 2);
    if (iVar3 != 0) {
      uVar9 = (0 < (int)*(uint *)(iVar2 + 0x174)) - 1 & *(uint *)(iVar2 + 0x174);
      if (*(int *)(iVar2 + 0x170) != 0) {
        iVar4 = 0;
        if (0 < (int)uVar9) {
          do {
            *(undefined4 *)(iVar3 + iVar4 * 4) =
                 *(undefined4 *)(*(int *)(iVar2 + 0x170) + iVar4 * 4);
            iVar4 = iVar4 + 1;
          } while (iVar4 < (int)uVar9);
        }
        FUN_004010a0(*(undefined4 *)(iVar2 + 0x170));
      }
      *(int *)(iVar2 + 0x170) = iVar3;
      goto LAB_0067f916;
    }
  }
  else {
LAB_0067f916:
    *(undefined4 *)(iVar2 + 0x174) = 0;
  }
  iVar3 = local_5c;
  if (*(int *)(local_5c + 0x18c) < 0) {
    *(undefined4 *)(local_5c + 0x18c) = 1;
    iVar4 = *(int *)(local_5c + 0x18c);
    while (iVar4 < 0) {
      iVar4 = *(int *)(local_5c + 0x18c) << 1;
      *(int *)(local_5c + 0x18c) = iVar4;
    }
    iVar4 = FUN_00401080(*(int *)(local_5c + 0x18c) << 2);
    if (iVar4 != 0) {
      uVar9 = (0 < (int)*(uint *)(iVar3 + 0x188)) - 1 & *(uint *)(iVar3 + 0x188);
      if (*(int *)(iVar3 + 0x184) != 0) {
        iVar5 = 0;
        if (0 < (int)uVar9) {
          do {
            *(undefined4 *)(iVar4 + iVar5 * 4) =
                 *(undefined4 *)(*(int *)(iVar3 + 0x184) + iVar5 * 4);
            iVar5 = iVar5 + 1;
          } while (iVar5 < (int)uVar9);
        }
        FUN_004010a0(*(undefined4 *)(iVar3 + 0x184));
      }
      *(int *)(iVar3 + 0x184) = iVar4;
      goto LAB_0067f993;
    }
  }
  else {
LAB_0067f993:
    *(undefined4 *)(iVar3 + 0x188) = 0;
  }
  iVar4 = local_5c;
  if (*(int *)(local_5c + 0x1a0) < 0) {
    *(undefined4 *)(local_5c + 0x1a0) = 1;
    iVar5 = *(int *)(local_5c + 0x1a0);
    while (iVar5 < 0) {
      iVar5 = *(int *)(local_5c + 0x1a0) << 1;
      *(int *)(local_5c + 0x1a0) = iVar5;
    }
    iVar5 = FUN_00401080(*(int *)(local_5c + 0x1a0) << 2);
    if (iVar5 == 0) goto LAB_0067fa28;
    local_58 = (0 < (int)*(uint *)(local_5c + 0x19c)) - 1 & *(uint *)(local_5c + 0x19c);
    if (*(int *)(local_5c + 0x198) != 0) {
      iVar6 = 0;
      if (0 < (int)local_58) {
        do {
          *(undefined4 *)(iVar5 + iVar6 * 4) =
               *(undefined4 *)(*(int *)(local_5c + 0x198) + iVar6 * 4);
          iVar6 = iVar6 + 1;
        } while (iVar6 < (int)local_58);
      }
      puVar8 = (undefined4 *)(local_5c + 0x198);
      local_5c = iVar5;
      FUN_004010a0(*puVar8);
      iVar5 = local_5c;
    }
    local_5c = iVar5;
    *(int *)(iVar4 + 0x198) = local_5c;
  }
  *(undefined4 *)(iVar4 + 0x19c) = 0;
  iVar5 = local_5c;
LAB_0067fa28:
  local_5c = iVar5;
  local_58 = FUN_004fbd60(s_Hitpoints_00a20ef4);
  local_5c = *(int *)(in_ECX + 0x160);
  local_4 = 1;
  if (((local_5c + 1 <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_5c + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_58);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Speed_00a20adc);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 2;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 7;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(&DAT_00a20ee8);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 3;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 2;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Train_Points_00a2cd08);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 4;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 9;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Build_Points_00a2ccf8);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 5;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x31;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Max_Contained_00a2cce8);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 6;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x19;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Population_Count_00a2ccd4);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 7;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x24;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Pop_Cap_Addition_00a2ccc0);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 8;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x2a;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Lifespan_00a20c2c);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 9;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x2c;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Recharge_Time_00a2ccb0);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 10;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x2d;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  local_54 = FUN_004fbd60(s_Build_Limit_00a2cca4);
  local_58 = *(uint *)(in_ECX + 0x160);
  local_4 = 0xb;
  if ((((int)(local_58 + 1) <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_58 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(local_54);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x2e;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  FUN_004fbd60(s_Range_00a2118c);
  local_54 = *(int *)(in_ECX + 0x160);
  local_4 = 0xc;
  if (((local_54 + 1 <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_54 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(&local_5c);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 8;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0xc;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  FUN_004fbd60(s_Minimum_Range_00a2cc94);
  local_54 = *(int *)(in_ECX + 0x160);
  local_4 = 0xd;
  if (((local_54 + 1 <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_54 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(&local_5c);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x1a;
  }
  local_54 = *(int *)(iVar3 + 0x188);
  if (((local_54 + 1 <= *(int *)(iVar3 + 0x18c)) || (*(char *)(iVar3 + 0x191) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar3 + 0x184) + local_54 * 4) = 0xc;
  }
  local_54 = *(int *)(iVar4 + 0x19c);
  if (((local_54 + 1 <= *(int *)(iVar4 + 0x1a0)) || (*(char *)(iVar4 + 0x1a5) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar4 + 0x198) + local_54 * 4) = 0;
  }
  FUN_004fbd60(s_Num_Projectiles_00a2cc84);
  local_54 = *(int *)(in_ECX + 0x160);
  local_4 = 0xe;
  if (((local_54 + 1 <= *(int *)(in_ECX + 0x164)) || (*(char *)(in_ECX + 0x169) == '\0')) &&
     (cVar1 = FUN_00401b70(local_54 + 1,0), cVar1 != '\0')) {
    FUN_004fcf20(&local_5c);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = *(int *)(iVar2 + 0x174);
  if (((local_54 + 1 <= *(int *)(iVar2 + 0x178)) || (*(char *)(iVar2 + 0x17d) == '\0')) &&
     (cVar1 = FUN_004ccd90(local_54 + 1,0), cVar1 != '\0')) {
    *(undefined4 *)(*(int *)(iVar2 + 0x170) + local_54 * 4) = 0x32;
  }
  local_54 = 0xc;
  FUN_006590f0(&local_54);
  local_54 = 0;
  FUN_006590f0(&local_54);
  FUN_004fbd60(s_Healing_Rate_00a2cc74);
  local_4 = 0xf;
  FUN_004f21b0(&local_5c);
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = 3;
  FUN_006590f0(&local_54);
  local_54 = 7;
  FUN_006590f0(&local_54);
  local_54 = FUN_0041d230(s_LogicalTypeCanBeHealed_009e7e04);
  FUN_006590f0(&local_54);
  FUN_004fbd60(s_Healing_Range_00a2cc64);
  local_4 = 0x10;
  FUN_004f21b0(&local_5c);
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  local_54 = 8;
  FUN_006590f0(&local_54);
  local_54 = 7;
  FUN_006590f0(&local_54);
  local_54 = 0;
  FUN_006590f0(&local_54);
  local_64 = 0;
  if (0 < *(int *)(DAT_00a9d244[0x51] + 0x3c)) {
    do {
      FUN_004fbd10();
      local_4 = 0x11;
      uVar7 = (**(code **)(*DAT_00a9d244 + 0x140))(local_64);
      puVar8 = (undefined4 *)FUN_004fbd80(uVar7);
      local_4._0_1_ = 0x12;
      FUN_004fc010(&local_5c,u_Cost__s_00a2cc54,*puVar8);
      local_4 = CONCAT31(local_4._1_3_,0x11);
      thunk_FUN_004fd150();
      FUN_004f21b0(&local_5c);
      local_58 = 4;
      FUN_006590f0(&local_58);
      FUN_006590f0(&local_64);
      local_58 = 0;
      FUN_006590f0(&local_58);
      local_4 = 0xffffffff;
      thunk_FUN_004fd150();
      local_64 = local_64 + 1;
    } while (local_64 < *(int *)(DAT_00a9d244[0x51] + 0x3c));
  }
  local_64 = 0;
  if (0 < *(int *)(DAT_00a9d244[0x51] + 0x3c)) {
    do {
      FUN_004fbd10();
      local_4 = 0x13;
      uVar7 = (**(code **)(*DAT_00a9d244 + 0x140))(local_64);
      puVar8 = (undefined4 *)FUN_004fbd80(uVar7);
      local_4._0_1_ = 0x14;
      FUN_004fc010(&local_5c,u_Carry_Capacity__s_00a2cc30,*puVar8);
      local_4 = CONCAT31(local_4._1_3_,0x13);
      thunk_FUN_004fd150();
      FUN_004f21b0(&local_5c);
      local_58 = 5;
      FUN_006590f0(&local_58);
      FUN_006590f0(&local_64);
      local_58 = 0;
      FUN_006590f0(&local_58);
      local_4 = 0xffffffff;
      thunk_FUN_004fd150();
      local_64 = local_64 + 1;
    } while (local_64 < *(int *)(DAT_00a9d244[0x51] + 0x3c));
  }
  auStack_4c[3] = 2;
  auStack_4c[4] = 3;
  auStack_4c[5] = 0;
  FUN_004fbd40(u_Hack_00a2cc24);
  local_4 = 0x15;
  FUN_004fbd40(u_Pierce_00a2cc14);
  local_4._0_1_ = 0x16;
  FUN_004fbd40(u_Crush_00a2cc08);
  local_4._0_1_ = 0x17;
  FUN_004fbd10();
  local_4 = CONCAT31(local_4._1_3_,0x18);
  local_64 = 0;
  do {
    FUN_004fc010(auStack_60,u_Armor__s_00a2cbf4,auStack_4c[local_64]);
    FUN_004f21b0(auStack_60);
    local_54 = 0xc;
    FUN_006590f0(&local_54);
    FUN_006590f0(auStack_4c + local_64 + 3);
    local_54 = 0;
    FUN_006590f0(&local_54);
    local_64 = local_64 + 1;
  } while (local_64 < 3);
  local_64 = 0;
  do {
    FUN_004fc010(auStack_60,u_Hand_Attack__s_00a2cbd4,auStack_4c[local_64]);
    FUN_004f21b0(auStack_60);
    local_54 = 0xd;
    FUN_006590f0(&local_54);
    local_54 = 6;
    FUN_006590f0(&local_54);
    FUN_006590f0(auStack_4c + local_64 + 3);
    local_64 = local_64 + 1;
  } while (local_64 < 3);
  local_64 = 0;
  do {
    FUN_004fc010(auStack_60,u_Ranged_Attack__s_00a2cbb0,auStack_4c[local_64]);
    FUN_004f21b0(auStack_60);
    local_54 = 0xd;
    FUN_006590f0(&local_54);
    local_54 = 0xc;
    FUN_006590f0(&local_54);
    FUN_006590f0(auStack_4c + local_64 + 3);
    local_64 = local_64 + 1;
  } while (local_64 < 3);
  FUN_00573470();
  local_4._0_1_ = 0x19;
  FUN_004acc30();
  local_4._0_1_ = 0x1a;
  local_54 = FUN_0041d230(s_MythUnit_00a219b8);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Myth_00a2cba4);
  local_4._0_1_ = 0x1b;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(&DAT_00a21a98);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Hero_00a2cb98);
  local_4._0_1_ = 0x1c;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(s_AbstractCavalry_00a21a6c);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Cavalry_00a2cb88);
  local_4._0_1_ = 0x1d;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(s_AbstractInfantry_00a21a7c);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Infantry_00a2cb74);
  local_4._0_1_ = 0x1e;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(s_AbstractArcher_00a21a5c);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Archer_00a2cb64);
  local_4._0_1_ = 0x1f;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(s_AbstractSiegeWeapon_00a219d0);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Siege_00a2cb58);
  local_4._0_1_ = 0x20;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(s_Tower_00a1d824);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Tower_00a2cb4c);
  local_4._0_1_ = 0x21;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(&DAT_00a21b68);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Ship_00a2cb40);
  local_4._0_1_ = 0x22;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(s_Building_00a21b5c);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Building_00a2cb2c);
  local_4._0_1_ = 0x23;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(s_AbstractVillager_00a10b80);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Villagers_00a2cb18);
  local_4._0_1_ = 0x24;
  FUN_004f21b0(&local_5c);
  local_4._0_1_ = 0x1a;
  thunk_FUN_004fd150();
  local_54 = FUN_0041d230(s_Huntable_009e82a0);
  FUN_006590f0(&local_54);
  FUN_004fbd40(u_Huntable_Animals_00a2caf4);
  local_4._0_1_ = 0x25;
  FUN_004f21b0(&local_5c);
  local_4 = CONCAT31(local_4._1_3_,0x1a);
  thunk_FUN_004fd150();
  local_64 = 0;
  if (0 < iStack_2c) {
    do {
      FUN_004fc010(auStack_60,u_Hand_Bonus_v___s_00a2cad0,*(undefined4 *)(iStack_1c + local_64 * 4))
      ;
      FUN_004f21b0(auStack_60);
      local_54 = 0x22;
      FUN_006590f0(&local_54);
      local_54 = 6;
      FUN_006590f0(&local_54);
      FUN_006590f0(iStack_30 + local_64 * 4);
      local_64 = local_64 + 1;
    } while (local_64 < iStack_2c);
  }
  local_64 = 0;
  if (0 < iStack_2c) {
    do {
      FUN_004fc010(auStack_60,u_Ranged_Bonus_v___s_00a2caa8,
                   *(undefined4 *)(iStack_1c + local_64 * 4));
      FUN_004f21b0(auStack_60);
      local_54 = 0x22;
      FUN_006590f0(&local_54);
      local_50 = (int *)0xc;
      FUN_006590f0(&local_50);
      FUN_006590f0(iStack_30 + local_64 * 4);
      local_64 = local_64 + 1;
    } while (local_64 < iStack_2c);
  }
  local_4._0_1_ = 0x19;
  FUN_00401b40();
  local_4._0_1_ = 0x18;
  FUN_00735da0();
  local_4._0_1_ = 0x17;
  thunk_FUN_004fd150();
  local_4._0_1_ = 0x16;
  thunk_FUN_004fd150();
  local_4 = CONCAT31(local_4._1_3_,0x15);
  thunk_FUN_004fd150();
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  ExceptionList = pvStack_c;
  return;
}



/* ============================================================
 * Function: FUN_0068f930 @ 0x0068f930 (size=606)
 * Strings: Unit does not exist! | Carry capacity: | %s=%0.3f | Gather Rates:
 * ============================================================ */

void FUN_0068f930(uint param_1)

{
  int iVar1;
  int iVar2;
  undefined4 uVar3;
  int iVar4;
  undefined1 *puVar5;
  float10 fVar6;
  undefined1 local_1c [4];
  int local_18;
  void *local_14;
  undefined1 *puStack_10;
  int local_c;
  
  local_c = 0xffffffff;
  puStack_10 = &LAB_00986e90;
  local_14 = ExceptionList;
  if (*(char *)(DAT_00a9d244 + 0xe59) != '\0') {
    ExceptionList = &local_14;
    FUN_004fbd10();
    local_c = 0;
    FUN_004fbd10();
    iVar4 = *(int *)(DAT_00a9d244 + 0x144);
    local_c._0_1_ = 1;
    local_18 = iVar4;
    if ((iVar4 != 0) && (iVar2 = FUN_004ecbb0(), iVar2 != 0)) {
      if ((param_1 == 0xffffffff) && (iVar2 = FUN_004ecbb0(), 0 < *(int *)(iVar2 + 0xc))) {
        FUN_004ecbb0();
        iVar2 = FUN_00605910();
        if (*(int *)(iVar2 + 4) == 0) {
          FUN_004ecbb0();
          iVar2 = FUN_00605910();
          param_1 = *(uint *)(iVar2 + 8);
        }
      }
      if (((((int)param_1 < 0) ||
           (*(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0x10) <= (int)(param_1 & 0x3ffff))) ||
          (iVar2 = *(int *)(*(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0xc) + (param_1 & 0x3ffff) * 4
                           ), iVar2 == 0)) || ((*(uint *)(iVar2 + 4) != param_1 || (iVar2 == 0)))) {
        FUN_004f38f0();
      }
      else {
        FUN_004f3390();
        iVar2 = 0;
        do {
          if ((iVar2 < 0) || (*(int *)(iVar4 + 0x3c) <= iVar2)) {
            uVar3 = 0;
          }
          else {
            uVar3 = FUN_0072c5e0();
          }
          fVar6 = (float10)FUN_006014d0();
          FUN_004f3a10(local_1c,s__s__0_3f_00a2d0c4,uVar3,(double)fVar6);
          FUN_004f32e0();
          iVar2 = iVar2 + 1;
          iVar4 = local_18;
        } while (iVar2 < 4);
        FUN_004f3390();
        iVar4 = FUN_005f7410();
        if (iVar4 != 0) {
          FUN_004f3390();
          iVar2 = 0;
          if (0 < *(int *)(iVar4 + 0x28)) {
            do {
              iVar1 = *(int *)(*(int *)(iVar4 + 0x24) + iVar2 * 8);
              if (((iVar1 < 0) || (*(int *)(local_18 + 0x144) <= iVar1)) ||
                 (*(int *)(local_18 + 0x144) <= iVar1)) {
                puVar5 = (undefined1 *)0x0;
              }
              else {
                iVar1 = *(int *)(*(int *)(local_18 + 0x140) + iVar1 * 4);
                if (iVar1 == 0) {
                  puVar5 = &DAT_00a9d314;
                }
                else {
                  puVar5 = *(undefined1 **)(iVar1 + 8);
                }
              }
              FUN_004f3a10(local_1c,s__s__0_3f_00a2d0a8,puVar5,
                           (double)*(float *)(*(int *)(iVar4 + 0x24) + 4 + iVar2 * 8));
              FUN_004f32e0();
              iVar2 = iVar2 + 1;
            } while (iVar2 < *(int *)(iVar4 + 0x28));
          }
        }
      }
      FUN_00597e80();
    }
    local_c = (uint)local_c._1_3_ << 8;
    FUN_004f31b0();
    local_c = 0xffffffff;
    FUN_004f31b0();
  }
  ExceptionList = local_14;
  return;
}



/* ============================================================
 * Function: FUN_006c4190 @ 0x006c4190 (size=308)
 * Strings: ui\gathericon | Gather_Icon
 * ============================================================ */

void FUN_006c4190(undefined4 param_1)

{
  undefined4 uVar1;
  int iVar2;
  undefined4 *in_ECX;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0098853f;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_006c2d20(param_1);
  in_ECX[0x1f] = 0;
  in_ECX[0x20] = 0;
  in_ECX[0x21] = 0;
  *(undefined1 *)(in_ECX + 0x22) = 0;
  *(undefined1 *)((int)in_ECX + 0x89) = 0;
  in_ECX[0x1e] = &PTR_FUN_009a2304;
  in_ECX[0x24] = 0;
  in_ECX[0x25] = 0;
  in_ECX[0x26] = 0;
  *(undefined1 *)(in_ECX + 0x27) = 0;
  *(undefined1 *)((int)in_ECX + 0x9d) = 0;
  in_ECX[0x23] = &PTR_LAB_00997b78;
  in_ECX[0x29] = 0;
  in_ECX[0x2a] = 0;
  in_ECX[0x2b] = 0;
  *(undefined1 *)(in_ECX + 0x2c) = 0;
  *(undefined1 *)((int)in_ECX + 0xb1) = 0;
  in_ECX[0x28] = &PTR_LAB_00997b78;
  in_ECX[0x2d] = 0;
  in_ECX[0x31] = 0xffffffff;
  in_ECX[0x32] = 0;
  in_ECX[0x33] = 0;
  in_ECX[0x34] = 0;
  *in_ECX = &PTR_FUN_009a22d0;
  local_4 = 3;
  if (DAT_00aa3284 != 0) {
    uVar1 = FUN_00627af0(s_Gather_Icon_00a53238,s_ui_gathericon_00a53244,1);
    in_ECX[0x31] = uVar1;
    iVar2 = FUN_00627900(uVar1);
    if (iVar2 == 0) {
      in_ECX[0x31] = 0xffffffff;
    }
    else {
      FUN_006eea80(in_ECX + 0x32);
      FUN_006ee9d0(1);
    }
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_0072be80 @ 0x0072be80 (size=448)
 * Strings: CultureLogic | DamageTypeLogic | SoundSet | TargetLogic | VariationLogic
 * ============================================================ */

undefined4 * FUN_0072be80(char *param_1)

{
  int iVar1;
  undefined4 *puVar2;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0098c897;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  iVar1 = stricmp(param_1,s_CultureLogic_00a5e084);
  if (iVar1 == 0) {
    puVar2 = (undefined4 *)FUN_00401080(0x2c);
    local_4 = 0;
    if (puVar2 != (undefined4 *)0x0) {
      FUN_008cd450();
      *puVar2 = &PTR_LAB_009a3780;
      ExceptionList = local_c;
      return puVar2;
    }
  }
  else {
    iVar1 = stricmp(param_1,s_DamageTypeLogic_00a5e074);
    if (iVar1 == 0) {
      puVar2 = (undefined4 *)FUN_00401080(0x2c);
      local_4 = 1;
      if (puVar2 != (undefined4 *)0x0) {
        FUN_008cd450();
        *puVar2 = &PTR_LAB_009a3764;
        ExceptionList = local_c;
        return puVar2;
      }
    }
    else {
      iVar1 = stricmp(param_1,s_SoundSet_00a1ceb8);
      if (iVar1 == 0) {
        puVar2 = (undefined4 *)FUN_00401080(0x30);
        local_4 = 2;
        if (puVar2 != (undefined4 *)0x0) {
          FUN_008cd450();
          puVar2[0xb] = 0;
          *puVar2 = &PTR_LAB_009a3748;
          ExceptionList = local_c;
          return puVar2;
        }
      }
      else {
        iVar1 = stricmp(param_1,s_TargetLogic_00a5e068);
        if (iVar1 == 0) {
          puVar2 = (undefined4 *)FUN_00401080(0x2c);
          local_4 = 3;
          if (puVar2 != (undefined4 *)0x0) {
            FUN_008cd450();
            *puVar2 = &PTR_FUN_009a372c;
            ExceptionList = local_c;
            return puVar2;
          }
        }
        else {
          iVar1 = stricmp(param_1,s_VariationLogic_00a5e058);
          if (iVar1 == 0) {
            puVar2 = (undefined4 *)FUN_00401080(0x2c);
            local_4 = 4;
            if (puVar2 != (undefined4 *)0x0) {
              FUN_008cd450();
              *puVar2 = &PTR_LAB_009a3710;
              ExceptionList = local_c;
              return puVar2;
            }
          }
        }
      }
    }
  }
  ExceptionList = local_c;
  return (undefined4 *)0x0;
}



/* ============================================================
 * Function: FUN_00783cf0 @ 0x00783cf0 (size=249)
 * Strings: D:\titan\unitgatheraction.cpp
 * ============================================================ */

void FUN_00783cf0(void)

{
  float fVar1;
  uint uVar2;
  int in_ECX;
  float10 fVar3;
  float10 fVar4;
  
  fVar3 = (float10)FUN_006014d0(*(undefined4 *)(in_ECX + 0x6c));
  if ((*(byte *)(in_ECX + 0x91) < 2) || ((float)fVar3 < 1e-06)) {
    uVar2 = 0;
    *(undefined1 *)(in_ECX + 0x92) = 0;
  }
  else {
    fVar4 = (float10)FUN_005f28d0(*(undefined4 *)(in_ECX + 0x6c));
    fVar4 = fVar4 / (float10)(float)fVar3;
    fVar1 = 1.0 / (float)*(byte *)(in_ECX + 0x91);
    if ((float10)fVar1 <= fVar4) {
      if ((float10)fVar1 + (float10)fVar1 <= fVar4) {
        if ((float10)fVar1 * (float10)3.0 <= fVar4) {
          *(undefined1 *)(in_ECX + 0x92) = 3;
        }
        else {
          *(undefined1 *)(in_ECX + 0x92) = 2;
        }
      }
      else {
        *(undefined1 *)(in_ECX + 0x92) = 1;
      }
    }
    else {
      *(undefined1 *)(in_ECX + 0x92) = 0;
    }
    uVar2 = FUN_0068f180(2,s_D__titan_unitgatheraction_cpp_00a5effc,0x4c8);
    uVar2 = uVar2 & 0x80000003;
    if ((int)uVar2 < 0) {
      *(byte *)(in_ECX + 0x90) = ((char)uVar2 - 1U | 0xfc) + 1;
      return;
    }
  }
  *(char *)(in_ECX + 0x90) = (char)uVar2;
  return;
}



/* ============================================================
 * Function: FUN_00783df0 @ 0x00783df0 (size=566)
 * Strings: D:\titan\unitgatheraction.cpp
 * ============================================================ */

/* WARNING: Removing unreachable block (ram,0x00783f8f) */
/* WARNING: Removing unreachable block (ram,0x00783fa9) */

void FUN_00783df0(void)

{
  float *pfVar1;
  float fVar2;
  float fVar3;
  char cVar4;
  int *piVar5;
  char cVar6;
  uint uVar7;
  int in_ECX;
  int iVar8;
  float10 fVar9;
  float10 fVar10;
  float10 fVar11;
  
  uVar7 = *(uint *)(in_ECX + 0x10);
  if (((((int)uVar7 < 0) ||
       (*(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0x10) <= (int)(uVar7 & 0x3ffff))) ||
      (piVar5 = *(int **)(*(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0xc) + (uVar7 & 0x3ffff) * 4),
      piVar5 == (int *)0x0)) || ((piVar5[1] != uVar7 || (piVar5 == (int *)0x0)))) {
    *(undefined4 *)(in_ECX + 0x84) = DAT_00a5f030;
    *(undefined4 *)(in_ECX + 0x88) = DAT_00a5f034;
    *(undefined4 *)(in_ECX + 0x8c) = DAT_00a5f038;
    return;
  }
  pfVar1 = (float *)(in_ECX + 0x84);
  *pfVar1 = (float)piVar5[7];
  *(int *)(in_ECX + 0x88) = piVar5[8];
  *(int *)(in_ECX + 0x8c) = piVar5[9];
  fVar9 = (float10)(**(code **)(*piVar5 + 0x28))();
  fVar10 = (float10)(**(code **)(*piVar5 + 0x2c))();
  fVar11 = (float10)FUN_0068f280(2,0,(float)fVar9 * 0.6,s_D__titan_unitgatheraction_cpp_00a5effc,
                                 0x4dd);
  fVar2 = (float)((float10)(float)fVar9 * (float10)0.4 + fVar11);
  fVar9 = (float10)FUN_0068f280(2,0,(float)fVar10 * 0.6,s_D__titan_unitgatheraction_cpp_00a5effc,
                                0x4de);
  cVar4 = *(char *)(in_ECX + 0x90);
  fVar3 = (float)((float10)(float)fVar10 * (float10)0.4 + fVar9);
  uVar7 = FUN_0068f180(2,s_D__titan_unitgatheraction_cpp_00a5effc,0x4e3);
  uVar7 = uVar7 & 0x80000003;
  if ((int)uVar7 < 0) {
    uVar7 = (uVar7 - 1 | 0xfffffffc) + 1;
  }
  cVar6 = (char)uVar7;
  *(char *)(in_ECX + 0x90) = cVar6;
  for (iVar8 = 0; (cVar6 == cVar4 && (iVar8 < 10)); iVar8 = iVar8 + 1) {
    uVar7 = FUN_0068f180(2,s_D__titan_unitgatheraction_cpp_00a5effc,0x4e7);
    uVar7 = uVar7 & 0x80000003;
    if ((int)uVar7 < 0) {
      uVar7 = (uVar7 - 1 | 0xfffffffc) + 1;
    }
    cVar6 = (char)uVar7;
    *(char *)(in_ECX + 0x90) = cVar6;
  }
  if (*(char *)(in_ECX + 0x90) == cVar4) {
    *(byte *)(in_ECX + 0x90) = cVar4 + 1U & 3;
  }
  switch(*(byte *)(in_ECX + 0x90) & 3) {
  case 0:
    *pfVar1 = *pfVar1 - fVar2;
    *(float *)(in_ECX + 0x8c) = *(float *)(in_ECX + 0x8c) - fVar3;
    return;
  case 1:
    *pfVar1 = fVar2 + *pfVar1;
    *(float *)(in_ECX + 0x8c) = *(float *)(in_ECX + 0x8c) - fVar3;
    return;
  case 2:
    fVar2 = fVar2 + *pfVar1;
    break;
  case 3:
    fVar2 = *pfVar1 - fVar2;
    break;
  default:
    goto switchD_00783fb3_default;
  }
  *pfVar1 = fVar2;
  *(float *)(in_ECX + 0x8c) = fVar3 + *(float *)(in_ECX + 0x8c);
switchD_00783fb3_default:
  return;
}



/* ============================================================
 * Function: FUN_0078c480 @ 0x0078c480 (size=88)
 * Strings: D:\titan\unitautogatheraction.cpp
 * ============================================================ */

void FUN_0078c480(void)

{
  int iVar1;
  int iVar2;
  int in_ECX;
  
  iVar1 = *(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0x194);
  iVar2 = FUN_0068f250(2,600,0x578,s_D__titan_unitautogatheraction_cp_00a5f36c,0x124);
  *(int *)(in_ECX + 0x60) = iVar2 + iVar1;
  *(undefined4 *)(in_ECX + 100) = *(undefined4 *)(*(int *)(DAT_00a9d244 + 0x140) + 0x194);
  return;
}



/* ============================================================
 * Function: FUN_007cfcd0 @ 0x007cfcd0 (size=5757)
 * Strings: BuildupTime | soundset | ActiveTime | MinimapEventTime | SendAlertTo | ally | enemy | none | ShutdownTime | UnitAIType | DamageType | TechEffect
 * ============================================================ */

/* WARNING: Removing unreachable block (ram,0x007cfe52) */
/* WARNING: Removing unreachable block (ram,0x007cfe61) */
/* WARNING: Removing unreachable block (ram,0x007cfe6f) */
/* WARNING: Removing unreachable block (ram,0x007cfe82) */
/* WARNING: Removing unreachable block (ram,0x007cfe8c) */
/* WARNING: Removing unreachable block (ram,0x007cfe9f) */
/* WARNING: Removing unreachable block (ram,0x007cfead) */
/* WARNING: Removing unreachable block (ram,0x007cfec0) */
/* WARNING: Removing unreachable block (ram,0x007cfece) */
/* WARNING: Removing unreachable block (ram,0x007cfee5) */
/* WARNING: Removing unreachable block (ram,0x007d02a1) */
/* WARNING: Removing unreachable block (ram,0x007d02b8) */
/* WARNING: Removing unreachable block (ram,0x007d02d6) */
/* WARNING: Removing unreachable block (ram,0x007d02f4) */
/* WARNING: Removing unreachable block (ram,0x007d0312) */
/* WARNING: Removing unreachable block (ram,0x007d0330) */
/* WARNING: Removing unreachable block (ram,0x007d034b) */
/* WARNING: Removing unreachable block (ram,0x007d0366) */
/* WARNING: Removing unreachable block (ram,0x007d0381) */
/* WARNING: Removing unreachable block (ram,0x007d039c) */
/* WARNING: Removing unreachable block (ram,0x007d0395) */
/* WARNING: Removing unreachable block (ram,0x007d037a) */
/* WARNING: Removing unreachable block (ram,0x007d035f) */
/* WARNING: Removing unreachable block (ram,0x007d0344) */
/* WARNING: Removing unreachable block (ram,0x007d0326) */
/* WARNING: Removing unreachable block (ram,0x007d0308) */
/* WARNING: Removing unreachable block (ram,0x007d02ea) */
/* WARNING: Removing unreachable block (ram,0x007d02cc) */
/* WARNING: Removing unreachable block (ram,0x007d02b1) */

undefined4 FUN_007cfcd0(int param_1)

{
  char *pcVar1;
  char cVar2;
  undefined1 uVar3;
  int iVar4;
  int iVar5;
  undefined4 uVar6;
  undefined1 *puVar7;
  char *pcVar8;
  uint uVar9;
  int iVar10;
  int in_ECX;
  char *pcVar11;
  int iVar12;
  int iVar13;
  int *piVar14;
  undefined4 *puVar15;
  int *piVar16;
  undefined4 local_144;
  int local_140;
  char *local_13c;
  undefined1 local_137;
  undefined1 local_136;
  undefined1 local_135;
  int local_134;
  float local_130;
  int local_12c;
  undefined1 local_128;
  undefined1 local_127;
  int local_124;
  undefined4 local_120;
  int local_11c;
  undefined4 local_118;
  undefined1 local_114;
  undefined4 *local_110;
  char local_10c [256];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0098f625;
  local_c = ExceptionList;
  if (param_1 == 0) {
    return 0;
  }
  ExceptionList = &local_c;
  FUN_0055e1b0();
  iVar5 = *(int *)(DAT_00a9d244 + 0x144);
  iVar12 = *(int *)(DAT_00a9e5a0 + 0x5104);
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    local_140 = 0;
    if ((iVar12 != 0) && (cVar2 = FUN_0055df70(), cVar2 != '\0')) {
      FUN_004fbd20();
      local_4 = 0;
      iVar5 = FUN_006fb540();
      if (iVar5 != 0) {
        uVar6 = FUN_006fb540();
        *(undefined4 *)(in_ECX + 0x88) = uVar6;
      }
      local_4 = 0xffffffff;
      thunk_FUN_004fd150();
    }
    cVar2 = FUN_0055de50();
    if (cVar2 == '\0') {
      ExceptionList = local_c;
      return 1;
    }
    *(undefined4 *)(in_ECX + 0x30) = local_144;
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    cVar2 = FUN_0055de50();
    if (cVar2 == '\0') {
      ExceptionList = local_c;
      return 1;
    }
    *(undefined4 *)(in_ECX + 0x34) = local_144;
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    cVar2 = FUN_0055de50();
    if (cVar2 != '\0') {
      *(undefined4 *)(in_ECX + 0x3c) = local_144;
    }
    FUN_0055df70();
    ExceptionList = local_c;
    return 0;
  }
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    if (((iVar12 != 0) && (cVar2 = FUN_0055df70(), cVar2 != '\0')) &&
       (iVar5 = FUN_006fb540(), iVar5 != 0)) {
      uVar6 = FUN_006fb540();
      *(undefined4 *)(in_ECX + 0x8c) = uVar6;
    }
    cVar2 = FUN_0055de50();
    if (cVar2 == '\0') {
      ExceptionList = local_c;
      return 1;
    }
    *(undefined4 *)(in_ECX + 0x38) = local_144;
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if ((iVar4 == 0) && (iVar5 != 0)) {
    FUN_004fcc40();
    uVar6 = FUN_00583780();
    *(undefined4 *)(in_ECX + 0x20) = uVar6;
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    iVar5 = FUN_004fcc40();
    if (iVar5 != 0) {
      local_140 = -1;
      FUN_0051cd70();
      cVar2 = FUN_0040e510(iVar5);
      if (cVar2 != '\0') {
        *(int *)(in_ECX + 0x24) = local_140;
        ExceptionList = local_c;
        return 1;
      }
    }
    *(undefined4 *)(in_ECX + 0x24) = 0xffffffff;
    ExceptionList = local_c;
    return 0xffffff01;
  }
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    FUN_007d13a0();
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    FUN_0055de50();
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    FUN_0055de50();
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if (iVar4 == 0) {
    FUN_0055de50();
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if ((iVar4 == 0) && (iVar12 != 0)) {
    iVar5 = FUN_006fb540();
    if (iVar5 == 0) {
      ExceptionList = local_c;
      return 1;
    }
    uVar6 = FUN_006fb540();
    *(undefined4 *)(in_ECX + 0x80) = uVar6;
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if ((iVar4 == 0) && (iVar12 != 0)) {
    iVar5 = FUN_006fb540();
    if (iVar5 == 0) {
      ExceptionList = local_c;
      return 1;
    }
    uVar6 = FUN_006fb540();
    *(undefined4 *)(in_ECX + 0x84) = uVar6;
    ExceptionList = local_c;
    return 1;
  }
  iVar4 = FUN_004fcab0();
  if ((iVar4 == 0) && (iVar12 != 0)) {
    local_12c = 0;
    local_128 = 0;
    local_127 = 0;
    local_124 = 0;
    local_120 = 0;
    local_11c = 0;
    local_118 = 0;
    local_114 = 0;
    local_4 = 1;
    local_12c = FUN_006fb540();
    local_137 = FUN_0055dfe0();
    local_136 = FUN_0055dfe0();
    local_135 = FUN_0055dfe0();
    iVar12 = 0;
    local_140 = 0;
    cVar2 = FUN_0055e020();
    if (cVar2 == '\0') {
      local_140 = 0;
    }
    cVar2 = FUN_0055df70();
    if ((cVar2 != '\0') && (iVar5 != 0)) {
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        iVar12 = 0;
      }
      else {
        iVar5 = FUN_004fcab0();
        if (iVar5 == 0) {
          iVar12 = 1;
        }
        else {
          iVar5 = FUN_004fcab0();
          if (iVar5 == 0) {
            iVar12 = 2;
          }
          else {
            iVar5 = FUN_004fcab0();
            if (iVar5 == 0) {
              iVar12 = 3;
            }
            else {
              iVar5 = FUN_004fcab0();
              iVar12 = (-(uint)(iVar5 != 0) & 0xfffffffc) + 4;
            }
          }
        }
      }
    }
    FUN_0055df70();
    if (local_12c == 0) {
      ExceptionList = local_c;
      return 1;
    }
    iVar5 = *(int *)(in_ECX + 0x98);
    local_128 = local_137;
    local_11c = local_140;
    local_114 = local_135;
    local_127 = local_136;
    local_118 = 0;
    if ((*(int *)(in_ECX + 0x9c) < iVar5 + 1) && (*(char *)(in_ECX + 0xa1) != '\0')) {
      ExceptionList = local_c;
      return 1;
    }
    local_124 = iVar12;
    local_120 = 0;
    cVar2 = FUN_007d2780();
    if (cVar2 == '\0') {
      ExceptionList = local_c;
      return 1;
    }
    piVar14 = &local_12c;
    piVar16 = (int *)(*(int *)(in_ECX + 0x94) + iVar5 * 0x1c);
    for (iVar12 = 7; iVar12 != 0; iVar12 = iVar12 + -1) {
      *piVar16 = *piVar14;
      piVar14 = piVar14 + 1;
      piVar16 = piVar16 + 1;
    }
    ExceptionList = local_c;
    return 1;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    FUN_0055de50();
    ExceptionList = local_c;
    return 1;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    FUN_0055de50();
    ExceptionList = local_c;
    return 1;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    FUN_0055de50();
    ExceptionList = local_c;
    return 1;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    FUN_007d1350();
    ExceptionList = local_c;
    return 1;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    uVar3 = FUN_0055dfe0();
    *(undefined1 *)(in_ECX + 0x68) = uVar3;
    iVar5 = FUN_004fcab0();
    if (iVar5 == 0) {
      *(undefined4 *)(in_ECX + 100) = 1;
    }
    else {
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        *(undefined4 *)(in_ECX + 100) = 2;
      }
      else {
        iVar5 = FUN_004fcab0();
        if (iVar5 == 0) {
          *(undefined4 *)(in_ECX + 100) = 3;
          cVar2 = FUN_0055df00();
          if (cVar2 != '\0') {
            *(undefined1 *)(in_ECX + 0xac) = 1;
          }
          cVar2 = FUN_0055df00();
          if (cVar2 != '\0') {
            *(undefined1 *)(in_ECX + 0xad) = 1;
          }
          cVar2 = FUN_0055df00();
          if (cVar2 != '\0') {
            *(undefined1 *)(in_ECX + 0xae) = 1;
          }
          cVar2 = FUN_0055df00();
          if (cVar2 != '\0') {
            *(undefined1 *)(in_ECX + 0xaf) = 1;
          }
        }
        else {
          iVar5 = FUN_004fcab0();
          if (iVar5 == 0) {
            *(undefined4 *)(in_ECX + 100) = 4;
            cVar2 = FUN_0055df70();
            if (cVar2 != '\0') {
              iVar5 = FUN_004fcc40();
              if (iVar5 != 0) {
                FUN_0051cd70();
                FUN_0040e510(iVar5);
              }
              *(undefined4 *)(in_ECX + 0xa8) = 0xffffffff;
            }
            cVar2 = FUN_0055df70();
            if (((cVar2 == '\0') || (*(undefined4 *)(in_ECX + 0x6c) = 0xffffffff, DAT_00a9d244 == 0)
                ) || (*(int *)(DAT_00a9d244 + 0x144) == 0)) goto LAB_007d072d;
            iVar5 = FUN_004fcc40();
            if (iVar5 != 0) {
              FUN_0051cd70();
              FUN_0040e510(iVar5);
            }
          }
          else {
            *(undefined4 *)(in_ECX + 100) = 0;
            cVar2 = FUN_0055df70();
            if (((cVar2 == '\0') || (*(undefined4 *)(in_ECX + 0x6c) = 0xffffffff, DAT_00a9d244 == 0)
                ) || (*(int *)(DAT_00a9d244 + 0x144) == 0)) goto LAB_007d072d;
            iVar5 = FUN_004fcc40();
            if (iVar5 != 0) {
              FUN_0051cd70();
              FUN_0040e510(iVar5);
            }
          }
          *(undefined4 *)(in_ECX + 0x6c) = 0xffffffff;
        }
      }
    }
LAB_007d072d:
    cVar2 = FUN_0055df70();
    if (cVar2 == '\0') {
      ExceptionList = local_c;
      return 1;
    }
    iVar5 = FUN_004fcc40();
    if (iVar5 != 0) {
      FUN_0051cd70();
      cVar2 = FUN_0040e510(iVar5);
      if (cVar2 != '\0') {
        *(undefined4 *)(in_ECX + 0xa4) = 0xffffffff;
        ExceptionList = local_c;
        return 0xffffff01;
      }
    }
    *(undefined4 *)(in_ECX + 0xa4) = 0xffffffff;
    ExceptionList = local_c;
    return 0xffffff01;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    *(undefined1 *)(in_ECX + 0xb4) = 1;
    *(undefined4 *)(in_ECX + 0xb8) = 0xbf800000;
    cVar2 = FUN_0055de50();
    if (cVar2 == '\0') {
      ExceptionList = local_c;
      return 1;
    }
    *(char **)(in_ECX + 0xb8) = local_13c;
    ExceptionList = local_c;
    return 1;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    *(undefined4 *)(in_ECX + 0x70) = 0xffffffff;
    if (DAT_00a9d244 == 0) {
      ExceptionList = local_c;
      return 1;
    }
    if (*(int *)(DAT_00a9d244 + 0x144) == 0) {
      ExceptionList = local_c;
      return 1;
    }
    iVar5 = FUN_004fcc40();
    if (iVar5 != 0) {
      FUN_0051cd70();
      FUN_0040e510(iVar5);
    }
    *(undefined4 *)(in_ECX + 0x70) = 0xffffffff;
    ExceptionList = local_c;
    return 0xffffff01;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    FUN_004fbd10();
    local_4 = 2;
    FUN_004fcc40();
    FUN_004f3a10(&local_140);
    if (local_140 == 0) {
      puVar7 = &DAT_00a9d314;
    }
    else {
      puVar7 = *(undefined1 **)(local_140 + 8);
    }
    uVar6 = FUN_00627af0(puVar7);
    *(undefined4 *)(in_ECX + 0x74) = uVar6;
    local_4 = 0xffffffff;
    FUN_004f31b0();
    ExceptionList = local_c;
    return 1;
  }
  iVar12 = FUN_004fcab0();
  if (iVar12 == 0) {
    FUN_004fbd10();
    local_4 = 3;
    FUN_004fcc40();
    FUN_004f3a10(&local_140);
    if (local_140 == 0) {
      puVar7 = &DAT_00a9d314;
    }
    else {
      puVar7 = *(undefined1 **)(local_140 + 8);
    }
    uVar6 = FUN_00627af0(puVar7);
    *(undefined4 *)(in_ECX + 0x78) = uVar6;
    local_4 = 0xffffffff;
    FUN_004f31b0();
    ExceptionList = local_c;
    return 1;
  }
  local_130 = (float)FUN_004fcab0();
  if (local_130 != 0.0) {
    iVar12 = FUN_004fcab0();
    if (iVar12 == 0) {
      local_13c = (char *)FUN_004fcc40();
      if (local_13c != (char *)0x0) {
        iVar12 = 0;
        if (*local_13c != '\0') {
          pcVar8 = local_13c;
          do {
            if (0xff < iVar12) break;
            cVar2 = *pcVar8;
            if (('`' < cVar2) && (cVar2 < '{')) {
              cVar2 = cVar2 + -0x20;
            }
            pcVar8[(int)(local_10c + -(int)local_13c)] = cVar2;
            pcVar11 = pcVar8 + 1;
            iVar12 = iVar12 + 1;
            pcVar8 = pcVar8 + 1;
          } while (*pcVar11 != '\0');
        }
        uVar9 = (**(code **)(iVar5 + 0x2968))(local_10c);
        iVar12 = (*(uint *)(iVar5 + 0x2964) & uVar9) * 5 + 10;
        iVar4 = iVar5 + 0x13c + iVar12 * 4;
        iVar13 = 0;
        if (0 < *(int *)(iVar5 + 0x144 + iVar12 * 4)) {
          do {
            iVar12 = *(int *)(*(int *)(iVar5 + 0x140) +
                             *(int *)(*(int *)(iVar4 + 4) + iVar13 * 4) * 4);
            if (iVar12 == 0) {
              pcVar8 = &DAT_00a9d314;
            }
            else {
              pcVar8 = *(char **)(iVar12 + 8);
            }
            iVar12 = stricmp(pcVar8,local_13c);
            if (iVar12 == 0) {
              if (&stack0x00000000 == (undefined1 *)0x144) {
                local_140 = -1;
              }
              else {
                local_140 = *(int *)(*(int *)(iVar5 + 0x154) +
                                    *(int *)(*(int *)(iVar4 + 4) + iVar13 * 4) * 4);
              }
              goto LAB_007d0c55;
            }
            iVar13 = iVar13 + 1;
          } while (iVar13 < *(int *)(iVar4 + 8));
        }
      }
      local_140 = -1;
LAB_007d0c55:
      iVar12 = *(int *)(in_ECX + 0xe0);
      iVar4 = *(int *)(in_ECX + 0xe4);
      iVar5 = iVar12 + 1;
      if (iVar4 < iVar5) {
        if (*(char *)(in_ECX + 0xe9) != '\0') {
          ExceptionList = local_c;
          return 1;
        }
        if (iVar4 < iVar5) {
          if (iVar4 < 1) {
            *(undefined4 *)(in_ECX + 0xe4) = 1;
          }
          iVar4 = *(int *)(in_ECX + 0xe4);
          while (iVar4 < iVar5) {
            iVar4 = *(int *)(in_ECX + 0xe4) * 2;
            *(int *)(in_ECX + 0xe4) = iVar4;
          }
          iVar4 = FUN_00401080();
          if (iVar4 == 0) {
            ExceptionList = local_c;
            return 1;
          }
          iVar13 = *(int *)(in_ECX + 0xe0);
          if (iVar5 < *(int *)(in_ECX + 0xe0)) {
            iVar13 = iVar5;
          }
          if (*(int *)(in_ECX + 0xdc) != 0) {
            iVar10 = 0;
            if (0 < iVar13) {
              do {
                *(undefined4 *)(iVar4 + iVar10 * 4) =
                     *(undefined4 *)(*(int *)(in_ECX + 0xdc) + iVar10 * 4);
                iVar10 = iVar10 + 1;
              } while (iVar10 < iVar13);
            }
            FUN_004010a0();
          }
          *(int *)(in_ECX + 0xdc) = iVar4;
        }
      }
      *(int *)(in_ECX + 0xe0) = iVar5;
      *(int *)(*(int *)(in_ECX + 0xdc) + iVar12 * 4) = local_140;
      ExceptionList = local_c;
      return 1;
    }
    iVar12 = FUN_004fcab0();
    if (iVar12 != 0) {
      iVar12 = FUN_004fcab0();
      if (iVar12 == 0) {
        iVar5 = FUN_004fcab0();
        if (iVar5 == 0) {
          *(undefined4 *)(in_ECX + 0xbc) = 0;
          ExceptionList = local_c;
          return 1;
        }
        iVar5 = FUN_004fcab0();
        if (iVar5 == 0) {
          *(undefined4 *)(in_ECX + 0xbc) = 2;
          ExceptionList = local_c;
          return 1;
        }
        iVar5 = FUN_004fcab0();
        if (iVar5 == 0) {
          *(undefined4 *)(in_ECX + 0xbc) = 1;
          ExceptionList = local_c;
          return 1;
        }
        iVar5 = FUN_004fcab0();
        if (iVar5 != 0) {
          *(undefined4 *)(in_ECX + 0xbc) = 0xffffffff;
          ExceptionList = local_c;
          return 1;
        }
        *(undefined4 *)(in_ECX + 0xbc) = 3;
        ExceptionList = local_c;
        return 1;
      }
      iVar12 = FUN_004fcab0();
      if (iVar12 == 0) {
        iVar5 = FUN_004fcab0();
        if (iVar5 == 0) {
          *(undefined4 *)(in_ECX + 0xc0) = 0;
          ExceptionList = local_c;
          return 1;
        }
        iVar5 = FUN_004fcab0();
        if (iVar5 == 0) {
          *(undefined4 *)(in_ECX + 0xc0) = 2;
          ExceptionList = local_c;
          return 1;
        }
        iVar5 = FUN_004fcab0();
        if (iVar5 == 0) {
          *(undefined4 *)(in_ECX + 0xc0) = 1;
          ExceptionList = local_c;
          return 1;
        }
        iVar5 = FUN_004fcab0();
        if (iVar5 != 0) {
          *(undefined4 *)(in_ECX + 0xc0) = 0xffffffff;
          ExceptionList = local_c;
          return 1;
        }
        *(undefined4 *)(in_ECX + 0xc0) = 3;
        ExceptionList = local_c;
        return 1;
      }
      iVar12 = FUN_004fcab0();
      if (iVar12 == 0) {
        cVar2 = FUN_0055de50();
        if (cVar2 == '\0') {
          ExceptionList = local_c;
          return 1;
        }
        *(char **)(in_ECX + 0x100) = local_13c;
        ExceptionList = local_c;
        return 1;
      }
      iVar12 = FUN_004fcab0();
      if (iVar12 == 0) {
        *(undefined1 *)(in_ECX + 0x104) = 1;
        FUN_007d1480();
        ExceptionList = local_c;
        return 1;
      }
      iVar12 = FUN_004fcab0();
      if (iVar12 == 0) {
        cVar2 = FUN_0055de50();
        if (cVar2 == '\0') {
          ExceptionList = local_c;
          return 1;
        }
        *(char **)(in_ECX + 0x11c) = local_13c;
        ExceptionList = local_c;
        return 1;
      }
      if ((iVar5 != 0) && (iVar5 = FUN_004fcab0(), iVar5 == 0)) {
        FUN_004fcc40();
        uVar6 = FUN_005828f0();
        *(undefined4 *)(in_ECX + 0x150) = uVar6;
        *(undefined1 *)(in_ECX + 0x14c) = 1;
        FUN_0055e020();
        FUN_0055dfe0();
        FUN_0055e020();
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        *(undefined1 *)(in_ECX + 0x160) = 1;
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        *(undefined1 *)(in_ECX + 0x161) = 1;
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        *(undefined1 *)(in_ECX + 0x162) = 1;
        FUN_0055de70();
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        FUN_0055de70();
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        FUN_0055de90();
        *(int *)(in_ECX + 0x16c) = (int)local_13c * 1000;
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        FUN_0055de70();
        *(int *)(in_ECX + 0x170) = (int)local_13c * 1000;
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        FUN_0055de50();
        *(char **)(in_ECX + 0x174) = local_13c;
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        FUN_0055de70();
        *(int *)(in_ECX + 0x178) = local_134 * 1000;
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        *(undefined1 *)(in_ECX + 0x17c) = 1;
        ExceptionList = local_c;
        return 1;
      }
      iVar5 = FUN_004fcab0();
      if (iVar5 == 0) {
        *(undefined1 *)(in_ECX + 0x17d) = 0;
        ExceptionList = local_c;
        return 1;
      }
      ExceptionList = local_c;
      return 0;
    }
    local_13c = (char *)FUN_004fcc40();
    if (local_13c != (char *)0x0) {
      iVar12 = 0;
      if (*local_13c != '\0') {
        pcVar8 = local_13c;
        do {
          if (0xff < iVar12) break;
          cVar2 = *pcVar8;
          if (('`' < cVar2) && (cVar2 < '{')) {
            cVar2 = cVar2 + -0x20;
          }
          pcVar8[(int)(local_10c + -(int)local_13c)] = cVar2;
          pcVar11 = pcVar8 + 1;
          iVar12 = iVar12 + 1;
          pcVar8 = pcVar8 + 1;
        } while (*pcVar11 != '\0');
      }
      uVar9 = (**(code **)(iVar5 + 0x2968))(local_10c);
      iVar12 = (*(uint *)(iVar5 + 0x2964) & uVar9) * 5 + 10;
      iVar4 = iVar5 + 0x13c + iVar12 * 4;
      iVar13 = 0;
      if (0 < *(int *)(iVar5 + 0x144 + iVar12 * 4)) {
        do {
          iVar12 = *(int *)(*(int *)(iVar5 + 0x140) + *(int *)(*(int *)(iVar4 + 4) + iVar13 * 4) * 4
                           );
          if (iVar12 == 0) {
            pcVar8 = &DAT_00a9d314;
          }
          else {
            pcVar8 = *(char **)(iVar12 + 8);
          }
          iVar12 = stricmp(pcVar8,local_13c);
          if (iVar12 == 0) {
            if (&stack0x00000000 == (undefined1 *)0x144) {
              local_140 = -1;
            }
            else {
              local_140 = *(int *)(*(int *)(iVar5 + 0x154) +
                                  *(int *)(*(int *)(iVar4 + 4) + iVar13 * 4) * 4);
            }
            goto LAB_007d0e2a;
          }
          iVar13 = iVar13 + 1;
        } while (iVar13 < *(int *)(iVar4 + 8));
      }
    }
    local_140 = -1;
LAB_007d0e2a:
    iVar12 = *(int *)(in_ECX + 0xf4);
    iVar4 = *(int *)(in_ECX + 0xf8);
    iVar5 = iVar12 + 1;
    if (iVar4 < iVar5) {
      if (*(char *)(in_ECX + 0xfd) != '\0') {
        ExceptionList = local_c;
        return 1;
      }
      if (iVar4 < iVar5) {
        if (iVar4 < 1) {
          *(undefined4 *)(in_ECX + 0xf8) = 1;
        }
        iVar4 = *(int *)(in_ECX + 0xf8);
        while (iVar4 < iVar5) {
          iVar4 = *(int *)(in_ECX + 0xf8) * 2;
          *(int *)(in_ECX + 0xf8) = iVar4;
        }
        iVar4 = FUN_00401080();
        if (iVar4 == 0) {
          ExceptionList = local_c;
          return 1;
        }
        iVar13 = *(int *)(in_ECX + 0xf4);
        if (iVar5 < *(int *)(in_ECX + 0xf4)) {
          iVar13 = iVar5;
        }
        if (*(int *)(in_ECX + 0xf0) != 0) {
          iVar10 = 0;
          if (0 < iVar13) {
            do {
              *(undefined4 *)(iVar4 + iVar10 * 4) =
                   *(undefined4 *)(*(int *)(in_ECX + 0xf0) + iVar10 * 4);
              iVar10 = iVar10 + 1;
            } while (iVar10 < iVar13);
          }
          FUN_004010a0();
        }
        *(int *)(in_ECX + 0xf0) = iVar4;
      }
    }
    *(int *)(in_ECX + 0xf4) = iVar5;
    *(int *)(*(int *)(in_ECX + 0xf0) + iVar12 * 4) = local_140;
    ExceptionList = local_c;
    return 1;
  }
  local_134 = 0xffffffff;
  iVar5 = *(int *)(DAT_00a9d244 + 0x144);
  local_4 = 4;
  pcVar8 = (char *)FUN_004fcc40();
  if (pcVar8 != (char *)0x0) {
    iVar12 = 0;
    local_140 = -1;
    if (*pcVar8 != '\0') {
      pcVar11 = pcVar8;
      do {
        if (0xff < iVar12) break;
        cVar2 = *pcVar11;
        if (('`' < cVar2) && (cVar2 < '{')) {
          cVar2 = cVar2 + -0x20;
        }
        pcVar11[(int)(local_10c + -(int)pcVar8)] = cVar2;
        pcVar1 = pcVar11 + 1;
        iVar12 = iVar12 + 1;
        pcVar11 = pcVar11 + 1;
      } while (*pcVar1 != '\0');
    }
    (**(code **)(iVar5 + 0x2968))(local_10c);
    cVar2 = FUN_0040e510(pcVar8);
    local_134 = local_140;
    if (cVar2 != '\0') goto LAB_007d0a28;
  }
  local_134 = -1;
LAB_007d0a28:
  FUN_0055e020();
  if ((local_134 == -1) || (local_130 <= 1e-06)) {
    ExceptionList = local_c;
    return 1;
  }
  local_13c = *(char **)(in_ECX + 0xcc);
  iVar12 = *(int *)(in_ECX + 0xd0);
  iVar5 = (int)local_13c + 1;
  if (iVar12 < iVar5) {
    if (*(char *)(in_ECX + 0xd5) != '\0') {
      ExceptionList = local_c;
      return 1;
    }
    if (iVar12 < iVar5) {
      if (iVar12 < 1) {
        *(undefined4 *)(in_ECX + 0xd0) = 1;
      }
      iVar12 = *(int *)(in_ECX + 0xd0);
      while (iVar12 < iVar5) {
        iVar12 = *(int *)(in_ECX + 0xd0) * 2;
        *(int *)(in_ECX + 0xd0) = iVar12;
      }
      uVar6 = *(undefined4 *)(in_ECX + 0xd0);
      local_110 = (undefined4 *)FUN_00401080();
      local_4._0_1_ = 5;
      if (local_110 == (undefined4 *)0x0) {
        puVar15 = (undefined4 *)0x0;
      }
      else {
        puVar15 = local_110 + 1;
        *local_110 = uVar6;
        FUN_004ce2ba(puVar15,8,uVar6);
      }
      local_4 = CONCAT31(local_4._1_3_,4);
      if (puVar15 == (undefined4 *)0x0) {
        ExceptionList = local_c;
        return 1;
      }
      iVar12 = *(int *)(in_ECX + 0xcc);
      if (iVar5 < *(int *)(in_ECX + 0xcc)) {
        iVar12 = iVar5;
      }
      if (*(int *)(in_ECX + 200) != 0) {
        iVar4 = 0;
        if (0 < iVar12) {
          do {
            iVar13 = *(int *)(in_ECX + 200);
            puVar15[iVar4 * 2] = *(undefined4 *)(iVar13 + iVar4 * 8);
            puVar15[iVar4 * 2 + 1] = *(undefined4 *)(iVar13 + 4 + iVar4 * 8);
            iVar4 = iVar4 + 1;
          } while (iVar4 < iVar12);
        }
        if (*(int *)(in_ECX + 200) != 0) {
          FUN_00477dc0();
        }
      }
      *(undefined4 **)(in_ECX + 200) = puVar15;
    }
  }
  iVar12 = *(int *)(in_ECX + 200);
  *(int *)(in_ECX + 0xcc) = iVar5;
  *(int *)(iVar12 + (int)local_13c * 8) = local_134;
  *(float *)(iVar12 + 4 + (int)local_13c * 8) = local_130;
  ExceptionList = local_c;
  return 1;
}



/* ============================================================
 * Function: FUN_007d1480 @ 0x007d1480 (size=1127)
 * Strings: PlayerRelation | enemy | ally | gaia | BaseDamagePercentUnit | BaseDamagePercentVillager | BaseDamagePercentBuilding | MinHPDamageUnit | MinHPDamageVillager | MinHPDamageBuilding | MaxHPDamageUnit | MaxHPDamageVillager
 * ============================================================ */

void FUN_007d1480(int param_1)

{
  void **ppvVar1;
  int iVar2;
  int iVar3;
  int *piVar4;
  int in_ECX;
  int iVar5;
  int iVar6;
  int *piVar7;
  undefined4 *puVar8;
  undefined4 local_34;
  float local_30;
  float local_2c;
  float local_28;
  undefined4 local_24;
  undefined4 local_20;
  undefined4 local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined4 local_10;
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  puStack_8 = &LAB_0098f643;
  local_c = ExceptionList;
  iVar5 = 0;
  if (((DAT_00a9d244 != 0) && (param_1 != 0)) && (*(int *)(DAT_00a9d244 + 0x144) != 0)) {
    local_34 = 2;
    local_30 = 0.0;
    local_2c = 0.0;
    local_28 = 0.0;
    local_24 = 0;
    local_20 = 0;
    local_1c = 0;
    local_18 = 0;
    local_14 = 0;
    local_10 = 0;
    local_4 = 0;
    ExceptionList = &local_c;
    ppvVar1 = &local_c;
    if (0 < *(int *)(param_1 + 0x10)) {
      do {
        iVar2 = FUN_0055e060(iVar5);
        if (iVar2 != 0) {
          FUN_0055e1b0();
          iVar2 = FUN_004fcab0(u_PlayerRelation_00a68f48,0);
          if (iVar2 == 0) {
            iVar2 = FUN_004fcab0(u_mplayer_00a1c47e + 1,0);
            if (iVar2 == 0) {
              local_34 = 0;
            }
            else {
              iVar2 = FUN_004fcab0(u_enemy_00a68d34,0);
              if (iVar2 == 0) {
                local_34 = 2;
              }
              else {
                iVar2 = FUN_004fcab0(u_ally_00a68d48,0);
                if (iVar2 == 0) {
                  local_34 = 1;
                }
                else {
                  iVar2 = FUN_004fcab0(u_gaia_00a68874,0);
                  if (iVar2 == 0) {
                    local_34 = 3;
                  }
                }
              }
            }
          }
          else {
            iVar2 = FUN_004fcab0(u_BaseDamagePercentUnit_00a68f1c,0);
            if (iVar2 == 0) {
              FUN_0055de50(&local_30);
              if (0.0 <= local_30) {
                if (1.0 < local_30) {
                  local_30 = 1.0;
                }
              }
              else {
                local_30 = 0.0;
              }
            }
            else {
              iVar2 = FUN_004fcab0(u_BaseDamagePercentVillager_00a68ee8,0);
              if (iVar2 == 0) {
                FUN_0055de50(&local_2c);
                if (0.0 <= local_2c) {
                  if (1.0 < local_2c) {
                    local_2c = 1.0;
                  }
                }
                else {
                  local_2c = 0.0;
                }
              }
              else {
                iVar2 = FUN_004fcab0(u_BaseDamagePercentBuilding_00a68eb4,0);
                if (iVar2 == 0) {
                  FUN_0055de50(&local_28);
                  if (0.0 <= local_28) {
                    if (1.0 < local_28) {
                      local_28 = 1.0;
                    }
                  }
                  else {
                    local_28 = 0.0;
                  }
                }
                else {
                  iVar2 = FUN_004fcab0(u_MinHPDamageUnit_00a68e94,0);
                  if (iVar2 == 0) {
                    puVar8 = &local_24;
                  }
                  else {
                    iVar2 = FUN_004fcab0(u_MinHPDamageVillager_00a68e6c,0);
                    if (iVar2 == 0) {
                      puVar8 = &local_20;
                    }
                    else {
                      iVar2 = FUN_004fcab0(u_MinHPDamageBuilding_00a68e44,0);
                      if (iVar2 == 0) {
                        puVar8 = &local_1c;
                      }
                      else {
                        iVar2 = FUN_004fcab0(u_MaxHPDamageUnit_00a68e24,0);
                        if (iVar2 == 0) {
                          puVar8 = &local_18;
                        }
                        else {
                          iVar2 = FUN_004fcab0(u_MaxHPDamageVillager_00a68dfc,0);
                          if (iVar2 == 0) {
                            puVar8 = &local_14;
                          }
                          else {
                            iVar2 = FUN_004fcab0(u_MaxHPDamageBuilding_00a68dd4,0);
                            if (iVar2 != 0) goto LAB_007d1761;
                            puVar8 = &local_10;
                          }
                        }
                      }
                    }
                  }
                  FUN_0055de50(puVar8);
                }
              }
            }
          }
        }
LAB_007d1761:
        iVar5 = iVar5 + 1;
        ppvVar1 = ExceptionList;
      } while (iVar5 < *(int *)(param_1 + 0x10));
    }
    ExceptionList = ppvVar1;
    iVar2 = *(int *)(in_ECX + 0x110);
    iVar3 = *(int *)(in_ECX + 0x114);
    iVar5 = iVar2 + 1;
    if (iVar3 < iVar5) {
      if (*(char *)(in_ECX + 0x119) != '\0') {
        ExceptionList = local_c;
        return;
      }
      if (iVar3 < iVar5) {
        if (iVar3 < 1) {
          *(undefined4 *)(in_ECX + 0x114) = 1;
        }
        iVar3 = *(int *)(in_ECX + 0x114);
        while (iVar3 < iVar5) {
          iVar3 = *(int *)(in_ECX + 0x114) * 2;
          *(int *)(in_ECX + 0x114) = iVar3;
        }
        iVar3 = *(int *)(in_ECX + 0x114);
        piVar4 = (int *)FUN_00401080(iVar3 * 0x28 + 4);
        local_4._0_1_ = 1;
        if (piVar4 == (int *)0x0) {
          piVar7 = (int *)0x0;
        }
        else {
          piVar7 = piVar4 + 1;
          *piVar4 = iVar3;
          FUN_004ce2ba(piVar7,0x28,iVar3,&LAB_007d18f0,FUN_004268f0);
        }
        local_4 = (uint)local_4._1_3_ << 8;
        if (piVar7 == (int *)0x0) {
          ExceptionList = local_c;
          return;
        }
        iVar3 = *(int *)(in_ECX + 0x110);
        if (iVar5 < *(int *)(in_ECX + 0x110)) {
          iVar3 = iVar5;
        }
        if (*(int *)(in_ECX + 0x10c) != 0) {
          if (0 < iVar3) {
            iVar6 = 0;
            do {
              FUN_007d1920(iVar6 + *(int *)(in_ECX + 0x10c));
              iVar6 = iVar6 + 0x28;
              iVar3 = iVar3 + -1;
            } while (iVar3 != 0);
          }
          if (*(int *)(in_ECX + 0x10c) != 0) {
            FUN_0053bd80(3);
          }
        }
        *(int **)(in_ECX + 0x10c) = piVar7;
      }
    }
    *(int *)(in_ECX + 0x110) = iVar5;
    puVar8 = (undefined4 *)(*(int *)(in_ECX + 0x10c) + iVar2 * 0x28);
    *puVar8 = local_34;
    puVar8[1] = local_30;
    puVar8[2] = local_2c;
    puVar8[3] = local_28;
    puVar8[4] = local_24;
    puVar8[5] = local_20;
    puVar8[6] = local_1c;
    puVar8[7] = local_18;
    puVar8[8] = local_14;
    puVar8[9] = local_10;
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_007e9de0 @ 0x007e9de0 (size=862)
 * Strings: AbstractType | ArmorType | percent | Texture
 * ============================================================ */

void FUN_007e9de0(int param_1)

{
  int *piVar1;
  char cVar2;
  int iVar3;
  undefined4 uVar4;
  float fVar5;
  undefined4 uVar6;
  undefined4 *puVar7;
  undefined4 *puVar8;
  int iVar9;
  undefined4 *puVar10;
  undefined4 uVar11;
  float local_48;
  undefined4 local_44;
  int local_40;
  int local_3c;
  int local_38;
  float local_34;
  uint local_30;
  undefined4 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  undefined **local_20;
  int local_1c;
  int local_18;
  int local_14;
  char local_10;
  char local_f;
  void *local_c;
  undefined1 *puStack_8;
  uint local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00990100;
  local_c = ExceptionList;
  local_40 = *(int *)(DAT_00aa3284 + 0x10c);
  iVar9 = 0;
  if (((param_1 != 0) && (local_40 != 0)) && (*(int *)(DAT_00a9d244 + 0x144) != 0)) {
    local_2c = 0xffffffff;
    local_28 = 0xffffffff;
    local_24 = 0xffffffff;
    ExceptionList = &local_c;
    FUN_007ea140();
    local_4 = 0;
    if (0 < *(int *)(param_1 + 0x10)) {
      do {
        FUN_0055e060(iVar9);
        FUN_0055e1b0();
        iVar3 = FUN_004fcab0(u_AbstractType_00a6ac30,0);
        if (iVar3 == 0) {
          uVar4 = FUN_004fcc40();
          local_28 = FUN_0041d230(uVar4);
        }
        else {
          fVar5 = (float)FUN_004fcab0(u_ArmorType_00a6c0bc,0);
          if (fVar5 == 0.0) {
            local_48 = fVar5;
            FUN_0055e020(s_percent_00a6c0b4,&local_48);
            if (local_48 <= 1.0) {
              if (local_48 < -1.0) {
                local_48 = -1.0;
              }
            }
            else {
              local_48 = 1.0;
            }
            FUN_005a28f0();
            local_4 = CONCAT31(local_4._1_3_,1);
            uVar4 = FUN_004fcc40();
            local_38 = FUN_004c2110(uVar4);
            iVar3 = local_18;
            if (-1 < local_38) {
              local_30 = local_30 | 1;
              local_34 = local_48;
              if (((local_18 + 1 <= local_14) || (local_f == '\0')) &&
                 (cVar2 = FUN_007ea200(local_18 + 1,0), cVar2 != '\0')) {
                piVar1 = (int *)(local_1c + iVar3 * 0xc);
                *piVar1 = local_38;
                piVar1[1] = (int)local_34;
                piVar1[2] = local_30;
              }
            }
            local_4 = local_4 & 0xffffff00;
            FUN_00679b10();
          }
          else {
            iVar3 = FUN_004fcab0(&PTR_LAB_00a6bf14,0);
            if (iVar3 == 0) {
              iVar3 = FUN_004fcc40();
              if (iVar3 != 0) {
                local_44 = 0xffffffff;
                cVar2 = FUN_0041d330(iVar3,&local_44);
                if (cVar2 != '\0') {
                  local_24 = local_44;
                  goto LAB_007ea028;
                }
              }
              local_24 = 0xffffffff;
            }
            else {
              iVar3 = FUN_004fcab0(u_Texture_00a22df0,0);
              if (iVar3 == 0) {
                uVar4 = FUN_004fcc40();
                uVar11 = 0;
                uVar6 = FUN_004fcc40(0);
                local_2c = FUN_006ed7c0(uVar4,uVar6,uVar11);
              }
            }
          }
        }
LAB_007ea028:
        iVar9 = iVar9 + 1;
      } while (iVar9 < *(int *)(param_1 + 0x10));
    }
    iVar3 = *(int *)(local_3c + 0x188);
    iVar9 = iVar3 + 1;
    local_10 = '\x01';
    if (((iVar9 <= *(int *)(local_3c + 0x18c)) || (*(char *)(local_3c + 0x191) == '\0')) &&
       (cVar2 = FUN_007ea360(iVar9,0), cVar2 != '\0')) {
      puVar10 = (undefined4 *)(iVar3 * 0x20 + *(int *)(local_3c + 0x184));
      *puVar10 = local_2c;
      puVar10[1] = local_28;
      puVar10[2] = local_24;
      if (((undefined ***)(puVar10 + 3) != &local_20) && (local_10 != '\0')) {
        FUN_007ea200(local_18,0);
        iVar9 = 0;
        if (0 < local_18) {
          iVar3 = 0;
          do {
            puVar7 = (undefined4 *)FUN_007ea570(iVar9);
            puVar8 = (undefined4 *)(iVar3 + puVar10[4]);
            *puVar8 = *puVar7;
            puVar8[1] = puVar7[1];
            iVar9 = iVar9 + 1;
            iVar3 = iVar3 + 0xc;
            puVar8[2] = puVar7[2];
          } while (iVar9 < local_18);
        }
        *(char *)(puVar10 + 7) = local_10;
        *(char *)((int)puVar10 + 0x1d) = local_f;
      }
    }
    local_4 = 0xffffffff;
    local_20 = &PTR_FUN_009a6d74;
    if (local_1c != 0) {
      FUN_004ce1c6(local_1c,0xc,*(undefined4 *)(local_1c + -4),FUN_00679b10);
      FUN_004010a0(local_1c + -4);
    }
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_007eabf0 @ 0x007eabf0 (size=862)
 * Strings: AbstractType | ArmorType | percent | Texture
 * ============================================================ */

void FUN_007eabf0(int param_1)

{
  int *piVar1;
  char cVar2;
  int iVar3;
  undefined4 uVar4;
  float fVar5;
  undefined4 uVar6;
  undefined4 *puVar7;
  undefined4 *puVar8;
  int iVar9;
  undefined4 *puVar10;
  undefined4 uVar11;
  float local_48;
  undefined4 local_44;
  int local_40;
  int local_3c;
  int local_38;
  float local_34;
  uint local_30;
  undefined4 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  undefined **local_20;
  int local_1c;
  int local_18;
  int local_14;
  char local_10;
  char local_f;
  void *local_c;
  undefined1 *puStack_8;
  uint local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_009901a0;
  local_c = ExceptionList;
  local_40 = *(int *)(DAT_00aa3284 + 0x10c);
  iVar9 = 0;
  if (((param_1 != 0) && (local_40 != 0)) && (*(int *)(DAT_00a9d244 + 0x144) != 0)) {
    local_2c = 0xffffffff;
    local_28 = 0xffffffff;
    local_24 = 0xffffffff;
    ExceptionList = &local_c;
    FUN_007ea140();
    local_4 = 0;
    if (0 < *(int *)(param_1 + 0x10)) {
      do {
        FUN_0055e060(iVar9);
        FUN_0055e1b0();
        iVar3 = FUN_004fcab0(u_AbstractType_00a6ac30,0);
        if (iVar3 == 0) {
          uVar4 = FUN_004fcc40();
          local_28 = FUN_0041d230(uVar4);
        }
        else {
          fVar5 = (float)FUN_004fcab0(u_ArmorType_00a6c0bc,0);
          if (fVar5 == 0.0) {
            local_48 = fVar5;
            FUN_0055e020(s_percent_00a6c0b4,&local_48);
            if (local_48 <= 1.0) {
              if (local_48 < -1.0) {
                local_48 = -1.0;
              }
            }
            else {
              local_48 = 1.0;
            }
            FUN_005a28f0();
            local_4 = CONCAT31(local_4._1_3_,1);
            uVar4 = FUN_004fcc40();
            local_38 = FUN_004c2110(uVar4);
            iVar3 = local_18;
            if (-1 < local_38) {
              local_30 = local_30 | 1;
              local_34 = local_48;
              if (((local_18 + 1 <= local_14) || (local_f == '\0')) &&
                 (cVar2 = FUN_007ea200(local_18 + 1,0), cVar2 != '\0')) {
                piVar1 = (int *)(local_1c + iVar3 * 0xc);
                *piVar1 = local_38;
                piVar1[1] = (int)local_34;
                piVar1[2] = local_30;
              }
            }
            local_4 = local_4 & 0xffffff00;
            FUN_00679b10();
          }
          else {
            iVar3 = FUN_004fcab0(&PTR_LAB_00a6bf14,0);
            if (iVar3 == 0) {
              iVar3 = FUN_004fcc40();
              if (iVar3 != 0) {
                local_44 = 0xffffffff;
                cVar2 = FUN_0041d330(iVar3,&local_44);
                if (cVar2 != '\0') {
                  local_24 = local_44;
                  goto LAB_007eae38;
                }
              }
              local_24 = 0xffffffff;
            }
            else {
              iVar3 = FUN_004fcab0(u_Texture_00a22df0,0);
              if (iVar3 == 0) {
                uVar4 = FUN_004fcc40();
                uVar11 = 0;
                uVar6 = FUN_004fcc40(0);
                local_2c = FUN_006ed7c0(uVar4,uVar6,uVar11);
              }
            }
          }
        }
LAB_007eae38:
        iVar9 = iVar9 + 1;
      } while (iVar9 < *(int *)(param_1 + 0x10));
    }
    iVar3 = *(int *)(local_3c + 0x1ac);
    iVar9 = iVar3 + 1;
    local_10 = '\x01';
    if (((iVar9 <= *(int *)(local_3c + 0x1b0)) || (*(char *)(local_3c + 0x1b5) == '\0')) &&
       (cVar2 = FUN_007eafa0(iVar9,0), cVar2 != '\0')) {
      puVar10 = (undefined4 *)(iVar3 * 0x20 + *(int *)(local_3c + 0x1a8));
      *puVar10 = local_2c;
      puVar10[1] = local_28;
      puVar10[2] = local_24;
      if (((undefined ***)(puVar10 + 3) != &local_20) && (local_10 != '\0')) {
        FUN_007ea200(local_18,0);
        iVar9 = 0;
        if (0 < local_18) {
          iVar3 = 0;
          do {
            puVar7 = (undefined4 *)FUN_007ea570(iVar9);
            puVar8 = (undefined4 *)(iVar3 + puVar10[4]);
            *puVar8 = *puVar7;
            puVar8[1] = puVar7[1];
            iVar9 = iVar9 + 1;
            iVar3 = iVar3 + 0xc;
            puVar8[2] = puVar7[2];
          } while (iVar9 < local_18);
        }
        *(char *)(puVar10 + 7) = local_10;
        *(char *)((int)puVar10 + 0x1d) = local_f;
      }
    }
    local_4 = 0xffffffff;
    local_20 = &PTR_FUN_009a6d74;
    if (local_1c != 0) {
      FUN_004ce1c6(local_1c,0xc,*(undefined4 *)(local_1c + -4),FUN_00679b10);
      FUN_004010a0(local_1c + -4);
    }
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_008033b0 @ 0x008033b0 (size=853)
 * Strings: SmallSFX | RainSpotProto | SmallRainSpotProto | RainSound | GatherRate | BonusModifierAlly
 * ============================================================ */

undefined4 FUN_008033b0(int param_1)

{
  int *piVar1;
  int *piVar2;
  undefined4 *puVar3;
  char cVar4;
  int iVar5;
  undefined4 uVar6;
  int iVar7;
  int iVar8;
  int in_ECX;
  int local_18;
  int local_14;
  float local_10;
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  iVar7 = param_1;
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00991198;
  local_c = ExceptionList;
  if (((param_1 == 0) || (DAT_00a9d244 == 0)) || (*(int *)(DAT_00a9d244 + 0x144) == 0)) {
    uVar6 = 0;
  }
  else {
    ExceptionList = &local_c;
    FUN_0055e1b0();
    iVar8 = *(int *)(DAT_00a9e5a0 + 0x5104);
    iVar5 = FUN_004fcab0(&PTR_LAB_00a6bf14,0);
    if (iVar5 == 0) {
      uVar6 = FUN_004fcc40();
      uVar6 = FUN_0041d230(uVar6);
      *(undefined4 *)(in_ECX + 0x180) = uVar6;
      uVar6 = 1;
    }
    else {
      iVar5 = FUN_004fcab0(u_SmallSFX_00a6dcb4,0);
      if (iVar5 == 0) {
        iVar7 = FUN_004fcc40();
        if (iVar7 == 0) {
          *(undefined4 *)(in_ECX + 0x184) = 0xffffffff;
          uVar6 = 1;
        }
        else {
          param_1 = 0xffffffff;
          cVar4 = FUN_0041d330(iVar7,&param_1);
          uVar6 = 0xffffffff;
          if (cVar4 != '\0') {
            uVar6 = param_1;
          }
          *(undefined4 *)(in_ECX + 0x184) = uVar6;
          uVar6 = 1;
        }
      }
      else {
        iVar5 = FUN_004fcab0(u_RainSpotProto_00a6dc98,0);
        if (iVar5 == 0) {
          iVar7 = FUN_004fcc40();
          if (iVar7 == 0) {
            *(undefined4 *)(in_ECX + 0x188) = 0xffffffff;
            uVar6 = 1;
          }
          else {
            param_1 = 0xffffffff;
            cVar4 = FUN_0041d330(iVar7,&param_1);
            uVar6 = 0xffffffff;
            if (cVar4 != '\0') {
              uVar6 = param_1;
            }
            *(undefined4 *)(in_ECX + 0x188) = uVar6;
            uVar6 = 1;
          }
        }
        else {
          iVar5 = FUN_004fcab0(u_SmallRainSpotProto_00a6dc70,0);
          if (iVar5 == 0) {
            iVar7 = FUN_004fcc40();
            if (iVar7 == 0) {
              *(undefined4 *)(in_ECX + 0x18c) = 0xffffffff;
              uVar6 = 1;
            }
            else {
              param_1 = 0xffffffff;
              cVar4 = FUN_0041d330(iVar7,&param_1);
              uVar6 = 0xffffffff;
              if (cVar4 != '\0') {
                uVar6 = param_1;
              }
              *(undefined4 *)(in_ECX + 0x18c) = uVar6;
              uVar6 = 1;
            }
          }
          else {
            iVar5 = FUN_004fcab0(u_RainSound_00a6dc5c,0);
            if ((iVar5 == 0) && (iVar8 != 0)) {
              iVar7 = iVar7 + 0x1c;
              iVar8 = FUN_006fb540(iVar7);
              if (iVar8 != 0) {
                uVar6 = FUN_006fb540(iVar7);
                *(undefined4 *)(in_ECX + 400) = uVar6;
                ExceptionList = local_c;
                return 1;
              }
            }
            else {
              iVar8 = FUN_004fcab0(u_GatherRate_00a6ce18,0);
              if (iVar8 == 0) {
                local_14 = 0xffffffff;
                local_10 = 1.0;
                local_4 = iVar8;
                iVar8 = FUN_004fcc40();
                iVar7 = -1;
                if (iVar8 != 0) {
                  local_18 = -1;
                  uVar6 = FUN_0051cd70(iVar8);
                  cVar4 = FUN_0040e510(iVar8,uVar6,&local_18);
                  if (cVar4 != '\0') {
                    iVar7 = local_18;
                  }
                }
                local_14 = iVar7;
                FUN_0055e020(&DAT_00a6ce10,&local_10);
                if (local_10 < 0.0) {
                  local_10 = 1.0;
                }
                piVar1 = (int *)(in_ECX + 0x198);
                if ((*(int *)(in_ECX + 0x1ac) == 0) &&
                   (FUN_00802020(*(undefined4 *)(in_ECX + 0x19c)), *(char *)(in_ECX + 0x1a4) != '\0'
                   )) {
                  *(int *)(in_ECX + 0x19c) = *(int *)(in_ECX + 0x19c) << 1;
                }
                piVar2 = *(int **)(in_ECX + 0x1ac);
                if (piVar2 != (int *)0x0) {
                  puVar3 = (undefined4 *)piVar2[1];
                  *(undefined4 **)(in_ECX + 0x1ac) = puVar3;
                  if (puVar3 != (undefined4 *)0x0) {
                    *puVar3 = 0;
                  }
                  piVar2[1] = 0;
                  piVar2[2] = local_14;
                  piVar2[3] = (int)local_10;
                  if (*(int *)(in_ECX + 0x1b4) == 0) {
                    *(int **)(in_ECX + 0x1b0) = piVar2;
                    *(int **)(in_ECX + 0x1b4) = piVar2;
                    *piVar2 = 0;
                    piVar2[1] = 0;
                    *piVar1 = *piVar1 + 1;
                    ExceptionList = local_c;
                    return 1;
                  }
                  *piVar2 = *(int *)(in_ECX + 0x1b4);
                  piVar2[1] = 0;
                  *(int **)(*(int *)(in_ECX + 0x1b4) + 4) = piVar2;
                  *(int **)(in_ECX + 0x1b4) = piVar2;
                  *piVar1 = *piVar1 + 1;
                  ExceptionList = local_c;
                  return 1;
                }
              }
              else {
                iVar8 = FUN_004fcab0(u_BonusModifierAlly_00a6dc38,0);
                if (iVar8 != 0) {
                  uVar6 = FUN_007cfcd0(iVar7);
                  ExceptionList = local_c;
                  return uVar6;
                }
                FUN_0055de50(in_ECX + 0x194);
              }
            }
            uVar6 = 1;
          }
        }
      }
    }
  }
  ExceptionList = local_c;
  return uVar6;
}



/* ============================================================
 * Function: FUN_0088aa60 @ 0x0088aa60 (size=26491)
 * Strings: editMode | Syscall config error - Unable to add the '%s' syscall. | Syscall config error - Unable to add string parm %s for syscall '%s'. | editMode(<symbolModeName>) : changes the edit mode | uiBuildAtPointer | uiBuildWallAtPointer | Syscall config error - Unable to add integer parm %d for syscall '%s'. | uiSetGatherPointAtPointer | uiSetGatherPointAtPointer : Sets the gather points for the selected unit(s) to the pointer position. | uiClearGatherPoint | uiClearGatherPoint: Clears the gather point for the selected unit(s), returning it to a default state. | uiTransformSelectedUnit
 * ============================================================ */

undefined4 FUN_0088aa60(int param_1)

{
  char cVar1;
  undefined4 uVar2;
  
  if (param_1 == 0) {
    return 0;
  }
  cVar1 = FUN_0059be80(s_editMode_00a7c428,FUN_00883b10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_editMode_00a7c428);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_editMode_<symbolModeName>____cha_00a7c3f4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiBuildAtPointer_00a7c3e0,&LAB_00883b40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiBuildAtPointer_00a7c3e0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiBuildAtPointer______instructs_t_00a7c350);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiBuildWallAtPointer_00a7c338,&LAB_00883d90,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiBuildWallAtPointer_00a7c338
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiBuildWallAtPointer___instructs_00a7c288);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetGatherPointAtPointer_00a7c26c,&LAB_00883db0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSetGatherPointAtPointer_00a7c26c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetGatherPointAtPointer___Sets_00a7c204);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiClearGatherPoint_00a7c1f0,&LAB_00883dc0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiClearGatherPoint_00a7c1f0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiClearGatherPoint__Clears_the_g_00a7c188);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiTransformSelectedUnit_00a7c170,&LAB_00883fc0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiTransformSelectedUnit_00a7c170);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiTransformSelectedUnit__transfo_00a7c118);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiFlareAtPointer_00a7c104,FUN_008841a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiFlareAtPointer_00a7c104);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiFlareAtPointer___Sends_out_a_f_00a7c0c4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiHelpAtPointer_00a7c0b4,&LAB_00884260,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiHelpAtPointer_00a7c0b4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiHelpAtPointer___Sends_out_a_He_00a7c078);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiGarrisonToPointer_00a7c064,&LAB_008845e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiGarrisonToPointer_00a7c064)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiGarrisonToPointer__Commands_th_00a7bffc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRepairAtPointer_00a7bfe8,&LAB_008845f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRepairAtPointer_00a7bfe8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRepairAtPointer__Commands_the_s_00a7bf80);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiEmpowerAtPointer_00a7bf6c,&LAB_00884600,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiEmpowerAtPointer_00a7bf6c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiEmpowerAtPointer__Commands_the_00a7bf00);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetProtoCursor_00a7beec,&LAB_00884630,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetProtoCursor_00a7beec);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetProtoCursor_<stringProtoNam_00a7be94);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetProtoCursorID_00a7be80,FUN_00884610,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetProtoCursorID_00a7be80);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetProtoCursorID_<integerProto_00a7be38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiEnterContext_00a7be28,&LAB_00884700,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiEnterContext_00a7be28);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiEnterContext_<stringContext>____00a7bde4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLeaveContext_00a7bdd4,&LAB_00884720,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLeaveContext_00a7bdd4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLeaveContext_<stringContext>____00a7bd90);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiClearCursor_00a7bd80,&LAB_00884740,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiClearCursor_00a7bd80);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiClearCursor___resets_the_curso_00a7bd48);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiYawUnitRight_00a7bd38,&LAB_00884780,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiYawUnitRight_00a7bd38);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiYawUnitRight__integerKeyState__00a7bcc0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiYawUnitLeft_00a7bcb0,&LAB_008847d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiYawUnitLeft_00a7bcb0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiYawUnitLeft__integerKeyState___00a7bc38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPitchUnitUp_00a7bc28,&LAB_00884820,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPitchUnitUp_00a7bc28);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPitchUnitUp__integerKeyState___00a7bbb0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPitchUnitDown_00a7bba0,&LAB_00884870,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPitchUnitDown_00a7bba0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPitchUnitDown__integerKeyState_00a7bb24);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRollUnitRight_00a7bb14,&LAB_008848c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRollUnitRight_00a7bb14);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRollUnitRight__integerKeyState_00a7ba98);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRollUnitLeft_00a7ba88,&LAB_00884910,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRollUnitLeft_00a7ba88);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRollUnitLeft__integerKeyState__00a7ba10);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveUnitForward_00a7b9fc,&LAB_00884960,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiMoveUnitForward_00a7b9fc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveUnitForward__integerKeySta_00a7b97c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveUnitBackward_00a7b968,&LAB_008849b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiMoveUnitBackward_00a7b968);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveUnitBackward__integerKeySt_00a7b8e8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveUnitRight_00a7b8d8,&LAB_00884af0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiMoveUnitRight_00a7b8d8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveUnitRight__integerKeyState_00a7b85c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveUnitLeft_00a7b84c,&LAB_00884aa0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiMoveUnitLeft_00a7b84c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveUnitLeft__integerKeyState__00a7b7d4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveUnitUp_00a7b7c4,&LAB_00884a00,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiMoveUnitUp_00a7b7c4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveUnitUp__integerKeyState_____00a7b750);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveUnitDown_00a7b740,&LAB_00884a50,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiMoveUnitDown_00a7b740);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveUnitDown__integerKeyState__00a7b6c8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiWheelRotatePlacedUnit_00a7b6b0,&LAB_00884b40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiWheelRotatePlacedUnit_00a7b6b0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiWheelRotatePlacedUnit__intende_00a7b634);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSelectWaterAtPointer_00a7b61c,&LAB_00885290,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSelectWaterAtPointer_00a7b61c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSelectWaterAtPointer__intended_00a7b5c4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiUnSelectWater_00a7b5b4,&LAB_008852b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiUnSelectWater_00a7b5b4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiUnSelectWater__intended_for_ui_00a7b564);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPaintWaterObjects_00a7b550,&LAB_008852d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPaintWaterObjects_00a7b550)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPaintWaterObjects__Paint_objec_00a7b50c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRaiseWater_00a7b4fc,FUN_00679b10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRaiseWater_00a7b4fc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRaiseWater__integerKeyState_____00a7b484);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLowerWater_00a7b474,FUN_00679b10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLowerWater_00a7b474);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLowerWater__integerKeyState_____00a7b3fc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRotateWaterLeft_00a7b3e8,&LAB_00885310,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRotateWaterLeft_00a7b3e8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_rotateWaterLeft__integerKeyState_00a7b368);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRotateWaterRight_00a7b354,&LAB_00885350,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRotateWaterRight_00a7b354);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_rotateWaterRight__integerKeyStat_00a7b2d4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSelectionButtonDown_00a7b2bc,&LAB_00885480,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSelectionButtonDown_00a7b2bc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSelectionButtonDown___intended_00a7b254);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSelectionButtonUp_00a7b240,&LAB_008854a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSelectionButtonUp_00a7b240)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSelectionButtonUp___intended_f_00a7b1dc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiCreateNumberGroup_00a7b1c8,&LAB_008854c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiCreateNumberGroup_00a7b1c8)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiCreateNumberGroup__integerGrou_00a7b168);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiClearNumberGroup_00a7b154,&LAB_00885530,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiClearNumberGroup_00a7b154);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiClearNumberGroup__integerGroup_00a7b110);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSelectNumberGroup_00a7b0fc,&LAB_00885590,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSelectNumberGroup_00a7b0fc)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSelectNumberGroup__integerGrou_00a7b0a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiAddSelectNumberGroup_00a7b090,&LAB_00885620,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiAddSelectNumberGroup_00a7b090);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiAddSelectNumberGroup__integerG_00a7b028);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRemoveFromAnyNumberGroup_00a7b00c,&LAB_008856d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiRemoveFromAnyNumberGroup_00a7b00c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRemoveFromAnyNumberGroup__remo_00a7afc4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiDoubleClickSelect_00a7afb0,&LAB_00888580,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiDoubleClickSelect_00a7afb0)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiDoubleClickSelect__integerAdd__00a7af38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiAddSelectionButtonDown_00a7af1c,&LAB_008885c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiAddSelectionButtonDown_00a7af1c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiAddSelectionButtonDown___inten_00a7aeac);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiAddSelectionButtonUp_00a7ae94,&LAB_008885e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiAddSelectionButtonUp_00a7ae94);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiAddSelectionButtonUp___intende_00a7ae24);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiToggleSelectionButton_00a7ae0c,&LAB_00888600,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiToggleSelectionButton_00a7ae0c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiToggleSelectionButton___intend_00a7add4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRotateSelection_00a7adc0,&LAB_00885450,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRotateSelection_00a7adc0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRotateSelection___intended_for_00a7ad74);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveSelectionButtonDown_00a7ad58,&LAB_00885390,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiMoveSelectionButtonDown_00a7ad58);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveSelectionButtonDown___inte_00a7acec);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveSelectionButtonUp_00a7acd4,&LAB_008853c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiMoveSelectionButtonUp_00a7acd4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveSelectionButtonUp___intend_00a7ac6c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveSelectionAddButtonDown_00a7ac4c,&LAB_008853f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiMoveSelectionAddButtonDown_00a7ac4c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveSelectionAddButtonDown___i_00a7abe0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMoveSelectionAddButtonUp_00a7abc4,&LAB_00885420,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiMoveSelectionAddButtonUp_00a7abc4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMoveSelectionAddButtonUp___int_00a7ab58);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiWorkAtPointer_00a7ab48,&LAB_008886e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiWorkAtPointer_00a7ab48);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiWorkAtPointer__intended_for_ui_00a7aaf8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiWheelRotate_00a7aae8,&LAB_00887140,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiWheelRotate_00a7aae8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiWheelRotate__intended_for_ui_u_00a7aa84);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiIncreaseTextureDensity_00a7aa68,&LAB_008862c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiIncreaseTextureDensity_00a7aa68);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiIncreaseTextureDensity__intege_00a7a9d8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiDecreaseTextureDensity_00a7a9bc,&LAB_00886300,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiDecreaseTextureDensity_00a7a9bc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiDecreaseTextureDensity__intege_00a7a92c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiChangeElevationToSample_00a7a910,&LAB_00886340,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiChangeElevationToSample_00a7a910);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiChangeElevationToSample__integ_00a7a87c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSampleElevationAtPointer_00a7a860,&LAB_008864f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSampleElevationAtPointer_00a7a860);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSampleElevationAtPointer___int_00a7a800);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSampleCliffElevationAtPointer_00a7a7e0,&LAB_00886510,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSampleCliffElevationAtPointer_00a7a7e0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSampleCliffElevationAtPointer___00a7a778);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPaintTerrainToSample_00a7a760,&LAB_00886550,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiPaintTerrainToSample_00a7a760);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPaintTerrainToSample__integerK_00a7a6dc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSampleTerrainAtPointer_00a7a6c0,&LAB_00886740,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSampleTerrainAtPointer_00a7a6c0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSampleTerrainAtPointer___inten_00a7a668);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiDeleteSelectedUnit_00a7a650,&LAB_00886760,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiDeleteSelectedUnit_00a7a650
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiDeleteSelectedUnit___deletes_s_00a7a620);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRemoveSelectedUnit_00a7a608,&LAB_008867b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRemoveSelectedUnit_00a7a608
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRemoveSelectedUnit__unitID_____00a7a5a4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiStopSelectedUnits_00a7a590,&LAB_008861a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiStopSelectedUnits_00a7a590)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiStopSelectedUnits___stop_selec_00a7a564);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiUnbuildSelectedUnit_00a7a54c,&LAB_008861b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiUnbuildSelectedUnit_00a7a54c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiUnbuildSelectedUnit__enter_unb_00a7a508);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiUnbuildSelectedUnitAtPointer_00a7a4e8,&LAB_00886250,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiUnbuildSelectedUnitAtPointer_00a7a4e8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiUnbuildSelectedUnitAtPointer__a_00a7a4a4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiScaleUnitDown_00a7a494,&LAB_00886900,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiScaleUnitDown_00a7a494);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiScaleUnitDown__integerKeyState_00a7a418);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiScaleUnitUp_00a7a408,&LAB_00886960,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiScaleUnitUp_00a7a408);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiScaleUnitUp__integerKeyState___00a7a390);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRaiseElevation_00a7a37c,&LAB_008869c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRaiseElevation_00a7a37c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRaiseElevation__integerKeyStat_00a7a2fc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLowerElevation_00a7a2e8,&LAB_00886b80,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLowerElevation_00a7a2e8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLowerElevation__integerKeyStat_00a7a268);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiUniformRaiseElevation_00a7a250,&LAB_00886d40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiUniformRaiseElevation_00a7a250);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiUniformRaiseElevation___raises_00a7a1fc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiUniformLowerElevation_00a7a1e4,&LAB_00886d90,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiUniformLowerElevation_00a7a1e4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiUniformLowerElevation___lowers_00a7a190);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSmooth_00a7a184,&LAB_00886de0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSmooth_00a7a184);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSmooth__integerKeyState_____in_00a7a118);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPaintWater_00a7a108,&LAB_00886fb0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPaintWater_00a7a108);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPaintWater__integerKeyState_____00a7a090);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPaintWaterArea_00a7a07c,&LAB_00886fe0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPaintWaterArea_00a7a07c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPaintWaterArea__integerKeyStat_00a7a024);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPaintCliff_00a7a014,&LAB_00887010,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPaintCliff_00a7a014);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPaintCliff__integerKeyState_____00a79f9c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiTerrainSelection_00a79f88,&LAB_00887040,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiTerrainSelection_00a79f88);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiTerrainSelection__integerKeySt_00a79f04);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRaiseTerrainSelection_00a79eec,&LAB_00887080,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiRaiseTerrainSelection_00a79eec);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRaiseTerrainSelection__integer_00a79e60);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLowerTerrainSelection_00a79e48,&LAB_008870c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiLowerTerrainSelection_00a79e48);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLowerTerrainSelection__integer_00a79dbc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiFlattenTerrainSelection_00a79da0,&LAB_00887100,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiFlattenTerrainSelection_00a79da0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiFlattenTerrainSelection___flat_00a79d5c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiFilterTerrainSelection_00a79d40,&LAB_00887120,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiFilterTerrainSelection_00a79d40);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiFilterTerrainSelection___filte_00a79cfc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiOpenScenarioBrowser_00a79ce4,FUN_00887170,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiOpenScenarioBrowser_00a79ce4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiOpenScenarioBrowser__open_a_sc_00a79ca0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSaveScenarioBrowser_00a76628,&LAB_00887470,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSaveScenarioBrowser_00a76628);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSaveScenarioBrowser__save_a_sc_00a79c5c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSaveAsScenarioBrowser_00a79c44,FUN_00887300,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSaveAsScenarioBrowser_00a79c44);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiAsSaveScenarioBrowser__save_a_s_00a79c00);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiScenarioLoad_00a79bf0,&LAB_00888fd0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiScenarioLoad_00a79bf0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiScenarioLoad__load_a_scenario__00a79bb0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiStartScenarioTest_00a79b9c,&LAB_00887560,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiStartScenarioTest_00a79b9c)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiStartScenarioTest__test_a_scen_00a79b74);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiStopScenarioTest_009fd140,&LAB_00887590,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiStopScenarioTest_009fd140);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiStopScenarioTest__test_a_scena_00a79b4c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiStartBuildCinematic_00a0a970,&LAB_008875c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiStartBuildCinematic_00a0a970);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiStartBuildCinematic__test_a_sc_00a79b24);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiStopBuildCinematic_00a0fd34,&LAB_00887610,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiStopBuildCinematic_00a0fd34
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiStopBuildCinematic__test_a_sce_00a79afc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiClearCinematicInfo_00a79ae4,&LAB_00887640,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiClearCinematicInfo_00a79ae4
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiClearCinematicInfo__clears_cin_00a79aac);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiClearAllCinematicInfo_00a79a94,&LAB_00887690,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiClearAllCinematicInfo_00a79a94);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiClearAllCinematicInfo__clears_a_00a79a38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiOpenCameraTrackBrowser_00a79a1c,&LAB_008876e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiOpenCameraTrackBrowser_00a79a1c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiOpenCameraTrackBrowser__open_a_00a799d4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSaveCameraTrackBrowser_00a799b8,&LAB_00887820,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSaveCameraTrackBrowser_00a799b8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSaveCameraTrackBrowser__save_a_00a79974);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiOpenSavedGameBrowser_00a7995c,&LAB_00887960,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiOpenSavedGameBrowser_00a7995c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiOpenSavedGameBrowser__open_a_g_00a79918);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSaveSavedGameBrowser_00a79900,&LAB_00887aa0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSaveSavedGameBrowser_00a79900);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSaveSavedGameBrowser__save_a_g_00a798c0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiZoomToProto_00a798b0,&LAB_00887be0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiZoomToProto_00a798b0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiZoomToProto__stringProto_____z_00a79848);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiOpenRecordGameBrowser_00a79830,&LAB_00887d50,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiOpenRecordGameBrowser_00a79830);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiOpenRecordGameBrowser__open_a_r_00a797e4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLookAtSelection_00a797d0,&LAB_00887e40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLookAtSelection_00a797d0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLookAtSelection___moves_the_ca_00a79788);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLookAtUnit_00a79778,&LAB_00887e90,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLookAtUnit_00a79778);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLookAtUnit___moves_the_camera_t_00a7973c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLookAtUnitByName_00a79728,&LAB_00887f00,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLookAtUnitByName_00a79728);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009feae4);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009feae4,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLookAtUnitByName_scenarioName__00a796d8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLookAtProto_00a796c8,&LAB_00887fa0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLookAtProto_00a796c8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLookAtProto___moves_the_camera_00a79660);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLookAtNumberGroup_00a7964c,&LAB_008880b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLookAtNumberGroup_00a7964c)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLookAtNumberGroup__integerGrou_00a795f4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRoughen_00a795e8,&LAB_00888110,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRoughen_00a795e8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRoughen__integerKeyState_____i_00a79578);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiDeleteUnits_00a79568,&LAB_00888150,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiDeleteUnits_00a79568);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiDeleteUnits__integerKeyState___00a794f0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPaint_00a794e8,&LAB_00888190,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPaint_00a794e8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPaint__integerKeyState_____int_00a7947c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPaintTerrainOverlay_00a79464,&LAB_00888350,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiPaintTerrainOverlay_00a79464);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPaintTerrainOverlay__integerKe_00a793dc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRemoveTerrainOverlay_00a793c4,FUN_00679b10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiRemoveTerrainOverlay_00a793c4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRemoveTerrainOverlay___intende_00a7934c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetTerrainOverlayColor_00a79330,FUN_00679b10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSetTerrainOverlayColor_00a79330);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetTerrainOverlayColor__float__00a792a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPlaceAtPointer_00a79294,&LAB_00884f40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPlaceAtPointer_00a79294);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPlaceAtPointer__boolChangeVari_00a7922c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetProtoID_00a7921c,FUN_008846b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetProtoID_00a7921c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetProtoID__integerType_____se_00a791e0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiIncPlaceVariation_00a791cc,&LAB_008846e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiIncPlaceVariation_00a791cc)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiIncPlaceVariation___increments_00a79190);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiDecPlaceVariation_00a7917c,&LAB_008846e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiDecPlaceVariation_00a7917c)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiDecPlaceVariation___decrements_00a79140);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiBuildMode_00a79134,&LAB_008858b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiBuildMode_00a79134);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiBuildMode__integerType_____doe_00a790b8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiFindIdleType_00a790a8,FUN_00885980,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiFindIdleType_00a790a8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiFindIdleType___typeName_____fi_00a7900c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiHandleIdleBanner_00a78ff8,&LAB_00885bb0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiHandleIdleBanner_00a78ff8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiHandleIdleBanner___typeName_____00a78fc0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiFindTownBellTC_00a78fac,&LAB_00885cf0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiFindTownBellTC_00a78fac);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiFindTownBellTC______finds_the_n_00a78f2c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiFindType_00a78f20,&LAB_008858c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiFindType_00a78f20);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiFindType___typeName_____finds_t_00a78e80);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiCycleGadget_00a78e70,&LAB_00885e90,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiCycleGadget_00a78e70);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiCycleGadget__integerDelta_____c_00a78e10);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiCloseFieldSet_00a78e00,FUN_00885ea0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiCloseFieldSet_00a78e00);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiCloseFieldSet___closes__as_if_c_00a78dac);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiCloseDialog_00a78d9c,FUN_00885f80,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiCloseDialog_00a78d9c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiCloseDialog__closes__as_if_cli_00a78d50);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiMessageBox_00a78d40,&LAB_00886060,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiMessageBox_00a78d40);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiMessageBox__stringText___strin_00a78cc0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiCopyToClipboard_00a78cac,&LAB_00886100,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiCopyToClipboard_00a78cac);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiCopyToClipboard_____copies_the_00a78c68);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPasteFromClipboard_00a78c50,&LAB_00886120,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPasteFromClipboard_00a78c50
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPasteFromClipboard_____pastes_t_00a78bf8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetClipboardRotation_00a78be0,&LAB_00886140,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSetClipboardRotation_00a78be0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetClipboardRotation_degrees____00a78b98);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRotateClipboard_00a78b84,&LAB_00886160,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRotateClipboard_00a78b84);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRotateClipboard_degrees____rot_00a78b44);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiEjectGarrisonedUnits_00a0bfe0,&LAB_00884da0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiEjectGarrisonedUnits_00a0bfe0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiEjectGarrisonedUnits__intended_00a78ae0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiEjectAtPointer_00a78acc,&LAB_00884bd0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiEjectAtPointer_00a78acc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiEjectAtPointer__intended_for_U_00a78a60);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiPatrolAtPointer_00a78a4c,&LAB_00884f60,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiPatrolAtPointer_00a78a4c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiPatrolAtPointer__intended_for_U_00a78a04);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiGuardAtPointer_00a789f0,&LAB_008886e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiGuardAtPointer_00a789f0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiGuardAtPointer__intended_for_U_00a789ac);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetCurrentMix_00a7899c,&LAB_00888390,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetCurrentMix_00a7899c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetCurrentMix__integerIndex_____00a78944);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiApplyLightingSet_00a78930,&LAB_008883c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiApplyLightingSet_00a78930);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiApplyLightingSet__integerIndex_00a788d8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetCurrentWorldEditor_00a788c0,&LAB_008883d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSetCurrentWorldEditor_00a788c0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetCurrentWorldEditor__integer_00a78858);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiCreateNewWorldEditor_00a78840,&LAB_00888520,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiCreateNewWorldEditor_00a78840);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Unnamed_00a78838);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,s_Unnamed_00a78838,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiCreateNewWorldEditor__creates_a_00a787e4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiApplyWorldEditor_00a787d0,FUN_00888400,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiApplyWorldEditor_00a787d0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiApplyWorldEditor_____intended_f_00a78754);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiEditCurrentWorldEditor_00a78738,&LAB_008884f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiEditCurrentWorldEditor_00a78738);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiEditCurrentWorldEditor___inten_00a786cc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetBrushType_00a786bc,FUN_008886f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetBrushType_00a786bc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetBrushType___name___p1___p2__00a78650);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiChangeBrushType_00a7863c,FUN_00888760,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiChangeBrushType_00a7863c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiChangeBrushType___name_____cha_00a785f8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiChangeBrushSize_00a785e4,&LAB_008887b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiChangeBrushSize_00a785e4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiChangeBrushSize__p1___p2___p3__00a78594);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiScrollBrushSize_00a78580,&LAB_008887e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiScrollBrushSize_00a78580);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiScrollBrushSize__intended_for_u_00a78520);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiIgnoreNextKey_00a78510,&LAB_00888d20,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiIgnoreNextKey_00a78510);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiIgnoreNextKey___used_when_acti_00a784a0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiCycleCurrentActivate_00a78488,&LAB_00888da0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiCycleCurrentActivate_00a78488);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiCycleCurrentActivate___acts_li_00a78438);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiClearMenu_00a7842c,&LAB_00888db0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiClearMenu_00a7842c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiClearMenu___removes_any_dangli_00a783e4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiClearSelection_00a783d0,&LAB_00888e20,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiClearSelection_00a783d0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiClearSelection___deselects_all_00a783a0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiDumpKeyMappings_00a7838c,FUN_00888e50,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiDumpKeyMappings_00a7838c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiDumpKeyMappings___stringContex_00a7833c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiDumpAllUnitHotKeyMappings_00a78320,&LAB_00888ea0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiDumpAllUnitHotKeyMappings_00a78320);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiDumpAllUnitHotKeyMappings____s_00a782c4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiDumpUnmappedKeys_00a782b0,&LAB_00888f70,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiDumpUnmappedKeys_00a782b0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiDumpUnmappedKeys___stringConte_00a78260);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiFindKeyMapping_00a7824c,&LAB_00888fb0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiFindKeyMapping_00a7824c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiFindKeyMapping___stringKeyname_00a78200);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiHandleUserTab_00a781f0,&LAB_00886270,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiHandleUserTab_00a781f0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiHandleUserTab___listSel__paren_00a781a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiCoverTerrainWithWater_00a78190,&LAB_00889080,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiCoverTerrainWithWater_00a78190);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x40400000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x40080000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x40400000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x40080000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a78188);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a78188,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiCoverTerrainWithWater_floatWat_00a7810c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetCliffType_00a780fc,&LAB_00889130,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetCliffType_00a780fc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a78188);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a78188,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetCliffType_stringCliffName____00a780bc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetCliffTypeNum_00a780a8,&LAB_00889170,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetCliffTypeNum_00a780a8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetCliffTypeNum_longCliffType__00a78064);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetWaterType_00a78054,&LAB_008891a0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetWaterType_00a78054);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a78188);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a78188,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetWaterType_stringWaterName____00a78014);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetWaterTypeNum_00a78000,&LAB_008891e0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetWaterTypeNum_00a78000);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetWaterTypeNum_longWaterType__00a77fbc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetForestType_00a77fac,&LAB_00889210,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetForestType_00a77fac);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a78188);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a78188,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetForestType_stringForestName_00a77f68);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetForestTypeNum_00a77f54,&LAB_00889250,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetForestTypeNum_00a77f54);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetForestType_longForestType____00a77f10);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetScrollUp_00a77f00,&LAB_00888820,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetScrollUp_00a77f00);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetScrollUp___scrolls_the_gad_00a77ed0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetScrollDown_00a77ebc,&LAB_00888880,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetScrollDown_00a77ebc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetScrollDown___scrolls_the_g_00a77e88);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetScrollLeft_00a77e74,&LAB_008888e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetScrollLeft_00a77e74);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetScrollLeft___scrolls_the_g_00a77e38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetScrollRight_00a77e24,&LAB_00888940,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetScrollRight_00a77e24);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetScrollRight___scrolls_the_g_00a77de4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetWheelScroll_00a77dd0,FUN_00679b10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetWheelScroll_00a77dd0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetWheelScroll__ui_use__Scrol_00a77d78);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetReal_00a77d6c,&LAB_008889a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetReal_00a77d6c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetReal_<stringName>____makes_00a77d34);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetUnreal_00a77d24,&LAB_008889e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetUnreal_00a77d24);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetUnreal_<stringName>____mak_00a77ce4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetRealIfNotMP_00a77cd0,&LAB_008889a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetRealIfNotMP_00a77cd0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetRealIfNotMP_<stringName>____00a77c90);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetToggle_00a77c80,FUN_00888a20,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetToggle_00a77c80);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetToggle_<stringName>____tog_00a77c38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetToggleIfNotMP_00a77c24,&LAB_00888a60,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetToggleIfNotMP_00a77c24)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetToggle_<stringName>____tog_00a77c38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetRefresh_00a77c14,&LAB_00888a80,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetRefresh_00a77c14);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetRefresh_<stringName>____re_00a77bcc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_gadgetFlash_00a77bc0,&LAB_00888ad0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_gadgetFlash_00a77bc0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_gadgetFlash_<stringName>_<flash>_00a77b7c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_techFlash_00a77b70,&LAB_00888b40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_techFlash_00a77b70);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_techFlash_<techID>_<flash>____tu_00a77b34);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trainFlash_00a77b28,&LAB_00888b70,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trainFlash_00a77b28);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trainFlash_<protoID>_<flash>____t_00a77ae8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_categoryFlash_00a77ad8,&LAB_00888ba0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_categoryFlash_00a77ad8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_categoryFlash_<ID>_<flash>____tu_00a77a9c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_fadeToColor_00a77a90,&LAB_00888bd0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_fadeToColor_00a77a90);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,1000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_fadeToColor_<r>_<g>_<b>_<duratio_00a77a38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_setGameFadeIn_00a77a28,&LAB_00888c80,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_setGameFadeIn_00a77a28);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,1000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_setGameFadeIn_<r>_<g>_<b>_<durat_00a779c8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiRepairBuilding_00a779b4,&LAB_00889040,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiRepairBuilding_00a779b4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiRepairBuilding__repairs_the_se_00a77968);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLoadTriggers_00a77958,&LAB_00889280,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLoadTriggers_00a77958);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLoadTriggers__load_some_trigge_00a77934);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSaveTriggers_00a76658,&LAB_008892f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSaveTriggers_00a76658);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSaveTriggers__save_some_trigge_00a77910);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiImportTriggers_00a778fc,&LAB_00889480,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiImportTriggers_00a778fc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiImportTriggers__load_some_trig_00a778d4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_doTriggerImport_00a76670,&LAB_008895f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_doTriggerImport_00a76670);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_doTriggerImport__load_some_trigg_00a778ac);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiExportTriggers_00a77898,&LAB_00889310,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiExportTriggers_00a77898);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_009fe994,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiExportTriggers__save_some_trig_00a77870);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiTriggerSelectLocation_00a77858,&LAB_00889660,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiTriggerSelectLocation_00a77858);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiTriggerSelectLocation_00a77858);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiTriggerResetParameters_00a7783c,&LAB_008896c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiTriggerResetParameters_00a7783c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiTriggerResetParameters_00a7783c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiTriggerResetSounds_00a77824,&LAB_008896e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiTriggerResetSounds_00a77824
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiTriggerResetSounds_00a77824);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiHideCursor_00a77814,&LAB_00889720,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiHideCursor_00a77814);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiHideCursor__testing_only_00a777f8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLeaveModeOnUnshift_00a777e0,&LAB_00889700,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLeaveModeOnUnshift_00a777e0
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLeaveModeOnUnshift___causes_ga_00a77784);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiToggleBrushMask_00a77770,&LAB_00889740,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiToggleBrushMask_00a77770);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiToggleBrushMask__This_is_not_w_00a77734);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiToggleTerrainPasteMode_00a77718,&LAB_008897a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiToggleTerrainPasteMode_00a77718);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiToggleTerrainPasteMode__This_i_00a776d8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiUnitDetailHelp_00a776c4,&LAB_008897e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiUnitDetailHelp_00a776c4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiUnitDetailHelp_protoID__civID__00a77644);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiTechDetailHelp_00a77630,FUN_008899e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiTechDetailHelp_00a77630);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiTechDetailHelp_techID____bring_00a775dc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiTechCivDetailHelp_00a775c8,FUN_00889a30,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiTechCivDetailHelp_00a775c8)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiTechDetailHelp_techID__civ____b_00a77570);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiTopicDetailHelp_00a7755c,&LAB_00889a80,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiTopicDetailHelp_00a7755c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiTopicDetailHelp_topicName____b_00a77504);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiAgeUpDialog_00a774f4,&LAB_00889b00,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiAgeUpDialog_00a774f4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea9c,&DAT_00a9a164,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiAgeUpDialog_techname___brings_u_00a7748c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiLastDetailHelp_00a77478,&LAB_00889ac0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiLastDetailHelp_00a77478);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiLastDetailHelp___goes_back_to_t_00a7743c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_AIDebugInfoRefresh_00a77428,&LAB_00889bd0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_AIDebugInfoRefresh_00a77428);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_AIDebugInfoRefresh___shows_the_a_00a773ec);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_AIDebugInfoToggle_00a773d8,&LAB_00889bf0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_AIDebugInfoToggle_00a773d8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_AIDebugInfoToggle__toggles_wheth_00a7737c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_AIDebugOutputToggle_00a77368,&LAB_00889cc0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_AIDebugOutputToggle_00a77368)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_AIDebugOutputToggle__toggles_whe_00a77308);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_AIDebugGathererToggle_00a772f0,&LAB_00889d30,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_AIDebugGathererToggle_00a772f0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_AIDebugGathererToggle__toggles_w_00a77280);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_AIDebugPopToggle_00a7726c,&LAB_00889da0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_AIDebugPopToggle_00a7726c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_AIDebugPopToggle__toggles_whethe_00a77204);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_AIDebugPastResourceNeedToggle_00a771e4,&LAB_00889e10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_AIDebugPastResourceNeedToggle_00a771e4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_AIDebugPastResourceNeedToggle__t_00a7716c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_AIDebugTimedStatsToggle_00a77154,&LAB_00889e80,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_AIDebugTimedStatsToggle_00a77154);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_AIDebugTimedStatsToggle__toggles_00a770ec);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_AIDebugToggleBPText_00a770d8,&LAB_00889ef0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_AIDebugToggleBPText_00a770d8)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_AIDebugToggleBPText__toggles_the_00a7708c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoPlan_00a77074,&LAB_00889f40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoPlan_00a77074);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoPlan___brings_u_00a77028);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoPlacement_00a7700c,FUN_00889fc0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoPlacement_00a7700c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoPlacement___bri_00a76fb8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoProgression_00a76f98,&LAB_0088a000,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoProgression_00a76f98);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoProgression___b_00a76f48);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoKBUnit_00a76f30,&LAB_0088a020,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoKBUnit_00a76f30);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoKBUnit___brings_00a76ee8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoBase_00a76ed0,&LAB_0088a070,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoBase_00a76ed0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoBase___brings_u_00a76e8c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoArea_00a76e74,&LAB_0088a090,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoArea_00a76e74);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoArea___brings_u_00a76e30);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoAreaGroup_00a76e14,&LAB_0088a0d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoAreaGroup_00a76e14);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoAreaGroup___bri_00a76dcc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetKBAttackRouteRender_00a76db0,FUN_0088a120,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSetKBAttackRouteRender_00a76db0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetKBAttackRouteRender__render_00a76d68);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoAttackRoute_00a76d48,&LAB_0088a1c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoAttackRoute_00a76d48);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoAttackRoute___b_00a76cf8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetKBResourceRender_00a76ce0,FUN_0088a200,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSetKBResourceRender_00a76ce0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetKBResourceRender__resID___s_00a76c5c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoKBResource_00a76c40,&LAB_0088a260,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoKBResource_00a76c40);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoKBResource___br_00a76bf0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetKBArmyRender_00a76bdc,FUN_0088a2a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSetKBArmyRender_00a76bdc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetKBArmyRender__int_id__bool___00a76b60);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoKBArmy_00a76b48,&LAB_0088a300,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoKBArmy_00a76b48);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoKBArmy___brings_00a76b00);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoKBUnitPick_00a76ae4,&LAB_0088a340,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoKBUnitPick_00a76ae4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoKBUnitPick___br_00a76a94);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowAIDebugInfoEscrow_00a76a7c,&LAB_0088a360,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowAIDebugInfoEscrow_00a76a7c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowAIDebugInfoEscrow___brings_00a76a34);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSetBuildingPlacementRender_00a76a14,FUN_00889f60,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSetBuildingPlacementRender_00a76a14);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,1,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSetBuildingPlacementRender_id__00a769a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiChatScroll_00a76998,&LAB_0088a380,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiChatScroll_00a76998);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiChatScroll_back____navigates_t_00a76948);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiReleaseDownKeys_00a76934,&LAB_0088a3a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiReleaseDownKeys_00a76934);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiReleaseDownKeys__pops_up_all_d_00a76908);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSpewDownKeys_00a768f8,&LAB_0088a3c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSpewDownKeys_00a768f8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSpewDownKeys__spews_all_down_k_00a768d0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowFakeTechTree_00a768bc,&LAB_00889ae0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiShowFakeTechTree_00a768bc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowFakeTechTree__shows_the_fa_00a76878);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiAIChatSelectLocation_00a76860,&LAB_0088a3e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiAIChatSelectLocation_00a76860);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiAIChatSelectLocation__passes_t_00a76808);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowVoteDialog_00a767f4,&LAB_0088a440,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiShowVoteDialog_00a767f4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowVoteDialog_00a767f4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSendIngameChat_00a767e0,&LAB_0088a480,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_uiSendIngameChat_00a767e0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSendIngameChat__used_direcly_b_00a767b8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_enterAttackMoveMode_00a767a4,&LAB_0088a4e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_enterAttackMoveMode_00a767a4)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_enterAttackMoveMode_00a767a4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiShowObjectivesDialog_00a7678c,&LAB_0088a570,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiShowObjectivesDialog_00a7678c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiShowObjectivesDialog_00a7678c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiToggleBuildingQueue_00a76774,&LAB_0088a5c0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiToggleBuildingQueue_00a76774);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiToggleBuildingQueue___toggles_w_00a7670c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_uiSummonWorkersToSelectedUnit_00a766ec,&LAB_0088a6a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_uiSummonWorkersToSelectedUnit_00a766ec);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_uiSummonWorkersToSelectedUnit___i_00a76680);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  return 1;
}



/* ============================================================
 * Function: FUN_008a0710 @ 0x008a0710 (size=592)
 * Strings: <none> | Culture | Damage | Target
 * ============================================================ */

undefined4 FUN_008a0710(void)

{
  undefined4 uVar1;
  char cVar2;
  int iVar3;
  int *piVar4;
  int in_ECX;
  undefined1 local_24 [4];
  undefined **local_20;
  int local_1c;
  int local_18;
  int local_14;
  undefined1 local_10;
  char local_f;
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_009944d8;
  local_c = ExceptionList;
  uVar1 = *(undefined4 *)(in_ECX + 0x17c);
  ExceptionList = &local_c;
  iVar3 = FUN_004e43d0(uVar1);
  if (iVar3 != 0) {
    FUN_004d58b0(uVar1);
    local_1c = 0;
    local_18 = 0;
    local_14 = 0;
    local_10 = 0;
    local_f = '\0';
    local_20 = &PTR_FUN_00997774;
    local_4 = 0;
    FUN_004fbd40(u_<none>_00a24d04);
    local_4._0_1_ = 1;
    if ((local_18 + 1 <= local_14) || (local_f == '\0')) {
      cVar2 = FUN_00401b70(local_18 + 1,0);
      if (cVar2 != '\0') {
        FUN_004fcf20(local_24);
      }
    }
    local_4._0_1_ = 0;
    thunk_FUN_004fd150();
    FUN_004fbd40(u_Culture_00a22dd0);
    local_4._0_1_ = 2;
    if ((local_18 + 1 <= local_14) || (local_f == '\0')) {
      cVar2 = FUN_00401b70(local_18 + 1,0);
      if (cVar2 != '\0') {
        FUN_004fcf20(local_24);
      }
    }
    local_4._0_1_ = 0;
    thunk_FUN_004fd150();
    FUN_004fbd40(u_Damage_00a7eb50);
    local_4._0_1_ = 3;
    if ((local_18 + 1 <= local_14) || (local_f == '\0')) {
      cVar2 = FUN_00401b70(local_18 + 1,0);
      if (cVar2 != '\0') {
        FUN_004fcf20(local_24);
      }
    }
    local_4._0_1_ = 0;
    thunk_FUN_004fd150();
    FUN_004fbd40(u_Target_00a7eb40);
    local_4._0_1_ = 4;
    if ((local_18 + 1 <= local_14) || (local_f == '\0')) {
      cVar2 = FUN_00401b70(local_18 + 1,0);
      if (cVar2 != '\0') {
        FUN_004fcf20(local_24);
      }
    }
    local_4 = (uint)local_4._1_3_ << 8;
    thunk_FUN_004fd150();
    FUN_004e2470();
    uVar1 = *(undefined4 *)(iVar3 + 0x170);
    piVar4 = (int *)FUN_0050c7b0(uVar1);
    if (piVar4 != (int *)0x0) {
      FUN_004d58b0(uVar1);
      FUN_004e22c0(&local_20);
      (**(code **)(*piVar4 + 0xdc))(0,1);
    }
    local_4 = 0xffffffff;
    local_20 = &PTR_FUN_00997774;
    if (local_1c != 0) {
      iVar3 = local_1c + -4;
      FUN_004ce1c6(local_1c,4,*(undefined4 *)(local_1c + -4),thunk_FUN_004fd150);
      FUN_004010a0(iVar3);
    }
    ExceptionList = local_c;
    return 1;
  }
  ExceptionList = local_c;
  return 0;
}



/* ============================================================
 * Function: FUN_008a1040 @ 0x008a1040 (size=199)
 * Strings: SoundSet | DamageTypeLogic | CultureLogic | TargetLogic
 * ============================================================ */

undefined4 FUN_008a1040(void)

{
  int iVar1;
  int iVar2;
  int *piVar3;
  int iVar4;
  int in_ECX;
  char *pcVar5;
  
  if (*(int *)(DAT_00a9d244 + 0xd54) == 0) {
    return 0;
  }
  if (*(int *)(*(int *)(DAT_00a9d244 + 0xd54) + 8) == 0) {
    return 0;
  }
  iVar2 = FUN_008a1e80();
  if (iVar2 == 0) {
    return 0;
  }
  iVar4 = *(int *)(in_ECX + 0x150);
  if (-1 < iVar4) {
    if (0xd < iVar4) {
      return 0;
    }
    piVar3 = (int *)FUN_008a1240(iVar4);
    iVar4 = -1;
    if (piVar3 != (int *)0x0) {
      iVar4 = (**(code **)(*piVar3 + 4))();
    }
    iVar1 = *(int *)(in_ECX + 0x158);
    if (iVar1 == 0) {
      if (iVar4 == 1) {
        return 1;
      }
      pcVar5 = s_SoundSet_00a1ceb8;
    }
    else if (iVar1 == 2) {
      if (iVar4 == 4) {
        return 1;
      }
      pcVar5 = s_DamageTypeLogic_00a5e074;
    }
    else if (iVar1 == 1) {
      if (iVar4 == 3) {
        return 1;
      }
      pcVar5 = s_CultureLogic_00a5e084;
    }
    else {
      if (iVar1 != 3) {
        return 1;
      }
      if (iVar4 == 5) {
        return 1;
      }
      pcVar5 = s_TargetLogic_00a5e068;
    }
    FUN_0072c090(*(undefined4 *)(*(int *)(iVar2 + 0x68) + 4),*(undefined4 *)(in_ECX + 0x150),pcVar5)
    ;
  }
  return 1;
}



/* ============================================================
 * Function: FUN_008ce1e0 @ 0x008ce1e0 (size=347)
 * Strings: DamageTypeLogic | name
 * ============================================================ */

undefined4 FUN_008ce1e0(undefined4 param_1,undefined4 param_2)

{
  int iVar1;
  int iVar2;
  int iVar3;
  char cVar4;
  int iVar5;
  int iVar6;
  undefined1 *puVar7;
  undefined4 uVar8;
  int in_ECX;
  int iVar9;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00994f38;
  local_c = ExceptionList;
  iVar1 = *(int *)(DAT_00a9d244 + 0x144);
  iVar9 = 0;
  if (iVar1 == 0) {
    uVar8 = 0;
  }
  else if (*(char *)(iVar1 + 4) == '\0') {
    uVar8 = 0;
  }
  else {
    ExceptionList = &local_c;
    iVar5 = FUN_0055eaa0(u_DamageTypeLogic_00a8502c,param_2);
    if (iVar5 == 0) {
      uVar8 = 0;
    }
    else {
      iVar2 = *(int *)(in_ECX + 0x20);
      FUN_004fbd10();
      local_4 = 0;
      if (0 < iVar2) {
        do {
          iVar6 = FUN_0055eaa0(u_PChoice_00a84ffe + 1,iVar5);
          if (iVar6 == 0) {
LAB_008ce326:
            local_4 = 0xffffffff;
            thunk_FUN_004fd150();
            ExceptionList = local_c;
            return 0;
          }
          iVar3 = *(int *)(*(int *)(in_ECX + 0x1c) + iVar9 * 4);
          if (((iVar3 < 0) || (*(int *)(iVar1 + 0x4e88) <= iVar3)) ||
             (*(int *)(iVar1 + 0x4e88) <= iVar3)) {
            puVar7 = (undefined1 *)0x0;
          }
          else {
            iVar3 = *(int *)(*(int *)(iVar1 + 0x4e84) + iVar3 * 4);
            if (iVar3 == 0) {
              puVar7 = &DAT_00a9d314;
            }
            else {
              puVar7 = *(undefined1 **)(iVar3 + 8);
            }
          }
          FUN_004fbf10(puVar7);
          uVar8 = FUN_004fcc30();
          FUN_0055e2f0(u_name_00a0b668,uVar8);
          cVar4 = (**(code **)(**(int **)(*(int *)(in_ECX + 8) + iVar9 * 4) + 0x18))(param_1,iVar6);
          if (cVar4 == '\0') goto LAB_008ce326;
          iVar9 = iVar9 + 1;
        } while (iVar9 < iVar2);
      }
      local_4 = 0xffffffff;
      thunk_FUN_004fd150();
      uVar8 = 1;
    }
  }
  ExceptionList = local_c;
  return uVar8;
}



/* ============================================================
 * Function: FUN_00918210 @ 0x00918210 (size=133)
 * Strings: D:\titan\powerdamageunit.cpp
 * ============================================================ */

void FUN_00918210(float param_1)

{
  int iVar1;
  int in_ECX;
  float10 fVar2;
  
  iVar1 = FUN_006b93e0();
  if (iVar1 != 0) {
    if ((*(int *)(in_ECX + 0x34) == 1) && (*(float *)(in_ECX + 0xac) < param_1)) {
      FUN_009182a0(iVar1);
      fVar2 = (float10)FUN_0068f280(2,*(undefined4 *)(iVar1 + 0x54),*(undefined4 *)(iVar1 + 0x50),
                                    s_D__titan_powerdamageunit_cpp_00a86588,0x45);
      if (fVar2 < (float10)1e-06) {
        fVar2 = (float10)1.0;
      }
      *(float *)(in_ECX + 0xac) = (float)(fVar2 + (float10)param_1);
    }
    FUN_006b9160(param_1);
  }
  return;
}



/* ============================================================
 * Function: FUN_009182a0 @ 0x009182a0 (size=246)
 * Strings: D:\titan\powerdamageunit.cpp
 * ============================================================ */

void FUN_009182a0(int param_1)

{
  float fVar1;
  int iVar2;
  uint uVar3;
  int in_ECX;
  float10 fVar4;
  
  if (((param_1 != 0) && (*(int *)(DAT_00a9d244 + 0x140) != 0)) && (*(int *)(in_ECX + 0x34) != 2)) {
    fVar1 = *(float *)(param_1 + 0x48);
    fVar4 = (float10)FUN_0068f210(2,s_D__titan_powerdamageunit_cpp_00a86588,0x62);
    if (fVar4 < (float10)fVar1) {
      uVar3 = FUN_006ba0b0(param_1,param_1 + 0x180);
      if (-1 < (int)uVar3) {
        if ((((int)(uVar3 & 0x3ffff) < *(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0x10)) &&
            (iVar2 = *(int *)(*(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0xc) + (uVar3 & 0x3ffff) * 4
                             ), iVar2 != 0)) && ((*(uint *)(iVar2 + 4) == uVar3 && (iVar2 != 0)))) {
          FUN_005f6a40(*(undefined4 *)(in_ECX + 0x30),*(undefined4 *)(param_1 + 0x194),6,0xffffffff,
                       0x3f800000,0,0,0,1);
          iVar2 = *(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0xf8);
          if ((iVar2 != 0) && (1e-06 < *(float *)(param_1 + 0x58))) {
            FUN_006bb0a0(iVar2,param_1);
          }
        }
      }
    }
  }
  return;
}



