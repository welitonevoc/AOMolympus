// Auto-decompiled by Ghidra 12.1.4 ARM64 | Program: aomxnocd.exe | Subsystem: ai_kb

/* ============================================================
 * Function: FUN_00414dc0 @ 0x00414dc0 (size=1521)
 * Strings: KBUnitPick %d is invalid. | %s: %d | EnemyPlayerID=%d. | MovementType=%d. | Desired Number Types=%d. | Desired Number Buildings[%02d]=%d. | NumberUnits:  Min=%d, Max=%d. | Pop:  Min=%d, Max=%d. | Attack Unit Type=%d (%s). | Weights: | Preference Weight: %.2f. | Cost Weight: %.2f.
 * ============================================================ */

undefined4 FUN_00414dc0(int *param_1)

{
  int iVar1;
  int iVar2;
  int iVar3;
  undefined4 uVar4;
  int iVar5;
  undefined4 uVar6;
  undefined1 *puVar7;
  int iVar8;
  undefined1 local_20 [8];
  int local_18;
  void *local_14;
  undefined1 *puStack_10;
  uint local_c;
  
  local_c = 0xffffffff;
  puStack_10 = &LAB_00969040;
  local_14 = ExceptionList;
  if (*param_1 == 3) {
    iVar5 = *(int *)(DAT_00a9d244 + 0x144);
    ExceptionList = &local_14;
    iVar3 = FUN_004e9a30();
    if ((((iVar3 != 0) && (*(int *)(iVar3 + 0x44) != 0)) && (iVar5 != 0)) &&
       (*(int *)(DAT_00a9d244 + 0x140) != 0)) {
      uVar4 = FUN_0040e6f0();
      iVar5 = FUN_005b8110();
      FUN_004fbd10();
      local_c = 0;
      if (iVar5 == 0) {
        FUN_004f3a10();
      }
      else {
        FUN_004fbd10();
        local_c = CONCAT31(local_c._1_3_,1);
        FUN_004f3a10(local_20,s__s___d_00a011a8,*(undefined4 *)(iVar5 + 4),uVar4);
        FUN_004f32e0();
        FUN_004f3a10();
        FUN_004f32e0();
        FUN_004f3a10();
        FUN_004f32e0();
        FUN_004f3a10();
        FUN_004f32e0();
        iVar3 = 0;
        if (0 < *(int *)(iVar5 + 0x88)) {
          do {
            uVar4 = FUN_005e9480();
            FUN_004f3a10(local_20,s_Desired_Number_Buildings__02d____00a0113c,iVar3,uVar4);
            FUN_004f32e0();
            iVar3 = iVar3 + 1;
          } while (iVar3 < *(int *)(iVar5 + 0x88));
        }
        FUN_004f3a10(local_20,s_NumberUnits__Min__d__Max__d__00a0111c,*(undefined4 *)(iVar5 + 0xa0),
                     *(undefined4 *)(iVar5 + 0xa4));
        FUN_004f32e0();
        FUN_004f3a10(local_20,s_Pop__Min__d__Max__d__00a01104,*(undefined4 *)(iVar5 + 0xa8),
                     *(undefined4 *)(iVar5 + 0xac));
        FUN_004f32e0();
        uVar4 = *(undefined4 *)(iVar5 + 0xb0);
        uVar6 = FUN_00419120();
        FUN_004f3a10(local_20,s_Attack_Unit_Type__d___s___00a010e8,uVar4,uVar6);
        FUN_004f32e0();
        FUN_004f3a10(local_20,s_Weights__00a010dc);
        FUN_004f32e0();
        FUN_004f3a10(local_20,s_Preference_Weight____2f__00a010c0,(double)*(float *)(iVar5 + 0x4c));
        FUN_004f32e0();
        FUN_004f3a10(local_20,s_Cost_Weight____2f__00a010a8,(double)*(float *)(iVar5 + 0x80));
        FUN_004f32e0();
        FUN_004f3a10(local_20,s_CombatEfficiency_Weight____2f__00a01084,
                     (double)*(float *)(iVar5 + 0x54));
        FUN_004f32e0();
        FUN_004f3a10();
        FUN_004f32e0();
        iVar3 = 0;
        if (0 < *(int *)(iVar5 + 0x60)) {
          do {
            iVar8 = *(int *)(iVar5 + 0x70);
            uVar4 = FUN_00419120();
            FUN_004f3a10(local_20,s_UnitType__d___s___Weight__5_2f__00a01040,
                         *(undefined4 *)(*(int *)(iVar5 + 0x5c) + iVar3 * 4),uVar4,
                         (double)*(float *)(iVar8 + iVar3 * 4));
            FUN_004f32e0();
            iVar3 = iVar3 + 1;
          } while (iVar3 < *(int *)(iVar5 + 0x60));
        }
        FUN_004f3a10();
        FUN_004f32e0();
        iVar3 = 0;
        local_18 = 0;
        if (0 < *(int *)(iVar5 + 0x18)) {
          do {
            iVar8 = *(int *)(iVar5 + 0x14);
            if ((*(int *)(iVar3 + iVar8) < 0) ||
               (*(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x144) <= *(int *)(iVar3 + iVar8))) {
              uVar4 = 0;
            }
            else {
              uVar4 = FUN_0072c5e0();
            }
            FUN_004f3a10(local_20,s_UnitType__d___s___PrefF___2f__Co_00a00fe8,
                         *(undefined4 *)(iVar3 + *(int *)(iVar5 + 0x14)),uVar4,
                         (double)*(float *)(iVar3 + 4 + iVar8),
                         (double)*(float *)(iVar3 + 0xc + iVar8),
                         (double)*(float *)(iVar3 + 8 + iVar8),
                         (double)*(float *)(iVar3 + 0x10 + iVar8));
            FUN_004f32e0();
            local_18 = local_18 + 1;
            iVar3 = iVar3 + 0x14;
          } while (local_18 < *(int *)(iVar5 + 0x18));
        }
        FUN_004f3a10();
        FUN_004f32e0();
        iVar3 = 0;
        local_18 = 0;
        if (0 < *(int *)(iVar5 + 0x2c)) {
          do {
            iVar8 = *(int *)(iVar5 + 0x28);
            iVar1 = *(int *)(iVar3 + iVar8);
            if ((iVar1 < 0) ||
               (iVar2 = *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x144), iVar2 <= iVar1)) {
              uVar4 = 0;
            }
            else if (iVar1 < iVar2) {
              uVar4 = FUN_0061f4b0();
            }
            else {
              uVar4 = 0;
            }
            FUN_004f3a10(local_20,s_UnitType__d___s___OverallFactor__00a00fa4,
                         *(undefined4 *)(iVar3 + *(int *)(iVar5 + 0x28)),uVar4,
                         (double)*(float *)(iVar3 + 0x10 + iVar8));
            FUN_004f32e0();
            local_18 = local_18 + 1;
            iVar3 = iVar3 + 0x14;
          } while (local_18 < *(int *)(iVar5 + 0x2c));
        }
        FUN_004f3a10();
        FUN_004f32e0();
        iVar3 = 0;
        if (0 < *(int *)(iVar5 + 0x40)) {
          iVar8 = 0;
          do {
            iVar1 = *(int *)(iVar5 + 0x3c);
            iVar2 = *(int *)(iVar8 + iVar1);
            if ((iVar2 < 0) || (*(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x144) <= iVar2)) {
              puVar7 = (undefined1 *)0x0;
            }
            else {
              iVar2 = *(int *)(*(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x140) + iVar2 * 4);
              if (iVar2 == 0) {
                puVar7 = &DAT_00a9d314;
              }
              else {
                puVar7 = *(undefined1 **)(iVar2 + 8);
              }
            }
            FUN_004f3a10(local_20,s_UnitType__d___s___OverallFactor__00a00fa4,
                         *(undefined4 *)(iVar8 + iVar1),puVar7,
                         (double)*(float *)(iVar8 + 0x10 + iVar1));
            FUN_004f32e0();
            iVar3 = iVar3 + 1;
            iVar8 = iVar8 + 0x14;
          } while (iVar3 < *(int *)(iVar5 + 0x40));
        }
        local_c = local_c & 0xffffff00;
        FUN_004f31b0();
      }
      FUN_004fcf60();
      local_c = 0xffffffff;
      FUN_004f31b0();
      ExceptionList = local_14;
      return 1;
    }
  }
  ExceptionList = local_14;
  return 0;
}



/* ============================================================
 * Function: FUN_0057beb0 @ 0x0057beb0 (size=465)
 * Strings: AIDebugInfo-KBUnitDialog-%d | {kbunitDebugText(%d)} | Debug Info for KbUnit ID %d | AIDebugInfo-KBUnitDialog | Debug Info for Selected KbUnit ID %d
 * ============================================================ */

void FUN_0057beb0(undefined4 param_1,int param_2)

{
  undefined4 uVar1;
  undefined1 *puVar2;
  undefined4 *puVar3;
  int in_ECX;
  undefined1 *puVar4;
  undefined1 *puVar5;
  int local_18;
  int local_14;
  int local_10;
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097c588;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004fbd10();
  local_4 = 0;
  FUN_004fbd10();
  local_4._0_1_ = 1;
  FUN_004fbd10();
  uVar1 = param_1;
  local_4 = CONCAT31(local_4._1_3_,2);
  if (param_2 == 0) {
    FUN_004f3a10(&local_18,s_AIDebugInfo_KBUnitDialog__d_00a1fdb8,param_1);
    FUN_004f3a10(&local_10,s__kbunitDebugText__d___00a1fda0,uVar1);
    FUN_004f3a10(&local_14,s_Debug_Info_for_KbUnit_ID__d_00a1fd84,uVar1);
    puVar5 = &DAT_00a9d314;
    if (local_14 != 0) {
      puVar5 = *(undefined1 **)(local_14 + 8);
    }
    puVar4 = &DAT_00a9d314;
    if (local_10 != 0) {
      puVar4 = *(undefined1 **)(local_10 + 8);
    }
    if (local_18 == 0) {
      FUN_0057f6a0(&DAT_00a9d314,puVar4,puVar5,0,1);
    }
    else {
      FUN_0057f6a0(*(undefined4 *)(local_18 + 8),puVar4,puVar5,0,1);
    }
  }
  else {
    FUN_004f3a10(&local_18,s_AIDebugInfo_KBUnitDialog_00a1fd68,param_1);
    FUN_004f3a10(&local_10,s__kbunitDebugText__d___00a1fda0,uVar1);
    FUN_004f3a10(&local_14,s_Debug_Info_for_Selected_KbUnit_I_00a1fd40,uVar1);
    puVar5 = &DAT_00a9d314;
    if (local_14 != 0) {
      puVar5 = *(undefined1 **)(local_14 + 8);
    }
    puVar4 = &DAT_00a9d314;
    if (local_10 != 0) {
      puVar4 = *(undefined1 **)(local_10 + 8);
    }
    if (local_18 == 0) {
      puVar2 = &DAT_00a9d314;
    }
    else {
      puVar2 = *(undefined1 **)(local_18 + 8);
    }
    FUN_0057f6a0(puVar2,puVar4,puVar5,0,1);
    if (local_18 == 0) {
      puVar5 = &DAT_00a9d314;
    }
    else {
      puVar5 = *(undefined1 **)(local_18 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d9ec0(&param_1,puVar5);
    *(undefined4 *)(in_ECX + 0x9c) = *puVar3;
  }
  local_4._0_1_ = 1;
  FUN_004f31b0();
  local_4 = (uint)local_4._1_3_ << 8;
  FUN_004f31b0();
  local_4 = 0xffffffff;
  FUN_004f31b0();
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_0057e980 @ 0x0057e980 (size=1298)
 * Strings: UnitPicks | AIDebugInfosubmenu_UnitPicks | (none) | UnitPicks (%d - %d)... | %S - (id:%d) | uiShowAIDebugInfoKBUnitPick(%d)
 * ============================================================ */

void FUN_0057e980(int param_1)

{
  char cVar1;
  int iVar2;
  int iVar3;
  undefined4 uVar4;
  undefined1 *puVar5;
  int iVar6;
  int in_ECX;
  int iVar7;
  undefined4 uVar8;
  undefined1 local_68 [4];
  undefined1 local_64 [4];
  undefined1 local_60 [4];
  undefined1 local_5c [4];
  int local_58;
  undefined4 local_54;
  int local_50;
  int local_4c;
  int local_48;
  int local_44;
  int local_40;
  int local_3c;
  int *local_38;
  undefined **local_34;
  int local_30;
  int local_2c;
  int local_28;
  undefined1 local_24;
  char local_23;
  undefined **local_20;
  int local_1c;
  int local_18;
  int local_14;
  undefined1 local_10;
  char local_f;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097c94b;
  local_c = ExceptionList;
  uVar4 = *(undefined4 *)(in_ECX + 0x90);
  ExceptionList = &local_c;
  local_38 = (int *)FUN_00616f10(uVar4);
  if (local_38 != (int *)0x0) {
    FUN_004d58b0(uVar4);
    iVar2 = FUN_004e9a30();
    if ((iVar2 != 0) && (local_44 = *(int *)(iVar2 + 0x44), local_44 != 0)) {
      iVar2 = *(int *)(local_44 + 0x164);
      if (((char)param_1 != '\0') || (iVar2 != *(int *)(in_ECX + 0x1b8))) {
        FUN_004fbd60(s_UnitPicks_00a1f948);
        local_4 = 0;
        iVar3 = FUN_00616e60(&param_1);
        local_4 = 0xffffffff;
        local_40 = iVar3;
        thunk_FUN_004fd150();
        if (iVar3 != 0) {
          local_54 = *(undefined4 *)(iVar3 + 0x154);
          FUN_006162e0();
          FUN_004fbd10();
          local_4 = 1;
          FUN_004fbd10();
          local_4._0_1_ = 2;
          FUN_004fbd10();
          local_30 = 0;
          local_2c = 0;
          local_28 = 0;
          local_24 = 0;
          local_23 = '\0';
          local_34 = &PTR_FUN_00997bd4;
          local_4._0_1_ = 4;
          FUN_004f3220(s_AIDebugInfosubmenu_UnitPicks_00a20494);
          iVar3 = local_2c;
          local_4._0_1_ = 5;
          if ((((local_2c + 1 <= local_28) || (local_23 == '\0')) &&
              (cVar1 = FUN_0040e320(local_2c + 1,0), cVar1 != '\0')) &&
             ((undefined1 *)(local_30 + iVar3 * 4) != local_68)) {
            FUN_004f3260(local_68);
          }
          param_1 = in_ECX + 0x1b0;
          FUN_004ccd90(0,0);
          if (iVar2 == 0) {
            FUN_004fbd60(s__none__00a1fa98);
            local_4._0_1_ = 6;
            uVar4 = FUN_00613c40(&param_1,1,&DAT_00a9a164,0);
            local_4._0_1_ = 5;
            thunk_FUN_004fd150();
            FUN_00616200(uVar4,0);
          }
          else {
            local_3c = iVar2 / 0x19 + 1;
            iVar3 = -1;
            local_4c = 0;
            if (0 < local_3c) {
              local_48 = iVar2 + -1;
              do {
                iVar2 = iVar3 + 1;
                iVar3 = iVar3 + 0x19;
                if (local_48 <= iVar3) {
                  iVar3 = local_48;
                }
                local_58 = iVar3;
                FUN_004fc010(local_60,u_UnitPicks___d____d_____00a20464,iVar2,iVar3);
                local_50 = FUN_00401080(0x20);
                local_4._0_1_ = 7;
                if (local_50 == 0) {
                  iVar2 = 0;
                }
                else {
                  iVar2 = FUN_00613b40();
                }
                local_4._0_1_ = 5;
                if (iVar2 == 0) {
                  local_4._0_1_ = 4;
                  FUN_004f31b0();
                  local_4._0_1_ = 3;
                  local_34 = &PTR_FUN_00997bd4;
                  if (local_30 != 0) {
                    FUN_00401cd0(3);
                  }
                  goto LAB_0057ee50;
                }
                FUN_00613d70(local_54);
                local_50 = 0;
                do {
                  iVar7 = local_50;
                  iVar6 = FUN_005b8110(local_50);
                  if (iVar6 != 0) {
                    iVar7 = *(int *)(param_1 + 8);
                    uVar4 = *(undefined4 *)(iVar6 + 0xc);
                    iVar3 = iVar7 + 1;
                    if (((iVar3 <= *(int *)(param_1 + 0xc)) || (*(char *)(param_1 + 0x11) == '\0'))
                       && (cVar1 = FUN_004ccd90(iVar3,0), cVar1 != '\0')) {
                      *(undefined4 *)(*(int *)(param_1 + 4) + iVar7 * 4) = uVar4;
                    }
                    FUN_004fc010(local_5c,u__S____id__d__00a1fa7c,*(undefined4 *)(iVar6 + 4),
                                 *(undefined4 *)(iVar6 + 0xc));
                    FUN_004fc010(local_64,u_uiShowAIDebugInfoKBUnitPick__d__00a20424,
                                 *(undefined4 *)(iVar6 + 0xc));
                    uVar8 = 0;
                    uVar4 = FUN_004fcc40(0);
                    FUN_00613c40(local_5c,1,uVar4,uVar8);
                    iVar7 = local_50;
                    iVar3 = local_58;
                  }
                  local_50 = iVar7 + 1;
                } while (local_50 < 0x19);
                uVar4 = FUN_00613c40(local_60,1,0,iVar2);
                FUN_00616200(uVar4,0);
                local_4c = local_4c + 1;
              } while (local_4c < local_3c);
            }
          }
          local_1c = 0;
          local_18 = 0;
          local_14 = 0;
          local_10 = 0;
          local_f = '\0';
          local_20 = &PTR_FUN_009977e8;
          iVar2 = 0;
          local_4 = CONCAT31(local_4._1_3_,8);
          if (0 < local_2c) {
            do {
              iVar3 = *(int *)(local_30 + iVar2 * 4);
              if (iVar3 == 0) {
                puVar5 = &DAT_00a9d314;
              }
              else {
                puVar5 = *(undefined1 **)(iVar3 + 8);
              }
              FUN_004d9ec0(&local_4c,puVar5);
              cVar1 = FUN_004da0e0(local_4c);
              iVar3 = local_18;
              if (((cVar1 != '\0') && ((local_18 + 1 <= local_14 || (local_f == '\0')))) &&
                 (cVar1 = FUN_00425280(local_18 + 1,0), cVar1 != '\0')) {
                *(int *)(local_1c + iVar3 * 4) = local_4c;
              }
              iVar2 = iVar2 + 1;
            } while (iVar2 < local_2c);
          }
          (**(code **)(*local_38 + 0x48))();
          iVar2 = 0;
          if (0 < local_18) {
            do {
              FUN_004da010(*(undefined4 *)(local_1c + iVar2 * 4));
              iVar2 = iVar2 + 1;
            } while (iVar2 < local_18);
          }
          local_20 = &PTR_FUN_009977e8;
          if (local_1c != 0) {
            FUN_004010a0(local_1c);
          }
          local_4._0_1_ = 4;
          FUN_004f31b0();
          local_4._0_1_ = 3;
          local_34 = &PTR_FUN_00997bd4;
          if (local_30 != 0) {
            iVar2 = local_30 + -4;
            FUN_004ce1c6(local_30,4,*(undefined4 *)(local_30 + -4),FUN_004f31b0);
            FUN_004010a0(iVar2);
          }
LAB_0057ee50:
          local_4._0_1_ = 2;
          thunk_FUN_004fd150();
          local_4 = CONCAT31(local_4._1_3_,1);
          thunk_FUN_004fd150();
          local_4 = 0xffffffff;
          thunk_FUN_004fd150();
        }
      }
    }
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_0057eea0 @ 0x0057eea0 (size=262)
 * Strings: AIDebugInfo-KBUnitPickDialog-%d | {kbUnitPickDebugText(%d)} | Debug Info for KBUnitPickID %d
 * ============================================================ */

void FUN_0057eea0(undefined4 param_1)

{
  undefined1 *puVar1;
  undefined1 *puVar2;
  undefined1 *puVar3;
  int local_18;
  int local_14;
  int local_10;
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097c978;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004fbd10();
  local_4 = 0;
  FUN_004f3a10(&local_10,s_AIDebugInfo_KBUnitPickDialog__d_00a204f0,param_1);
  FUN_004fbd10();
  local_4._0_1_ = 1;
  FUN_004f3a10(&local_14,s__kbUnitPickDebugText__d___00a204d4,param_1);
  FUN_004fbd10();
  local_4._0_1_ = 2;
  FUN_004f3a10(&local_18,s_Debug_Info_for_KBUnitPickID__d_00a204b4,param_1);
  puVar3 = &DAT_00a9d314;
  if (local_18 != 0) {
    puVar3 = *(undefined1 **)(local_18 + 8);
  }
  puVar2 = &DAT_00a9d314;
  if (local_14 != 0) {
    puVar2 = *(undefined1 **)(local_14 + 8);
  }
  if (local_10 == 0) {
    puVar1 = &DAT_00a9d314;
  }
  else {
    puVar1 = *(undefined1 **)(local_10 + 8);
  }
  FUN_0057f6a0(puVar1,puVar2,puVar3,0,0);
  local_4._0_1_ = 1;
  FUN_004f31b0();
  local_4 = (uint)local_4._1_3_ << 8;
  FUN_004f31b0();
  local_4 = 0xffffffff;
  FUN_004f31b0();
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_0057f5a0 @ 0x0057f5a0 (size=251)
 * Strings: {kbunitDebugText(%d)}
 * ============================================================ */

void FUN_0057f5a0(void)

{
  int iVar1;
  int *piVar2;
  undefined4 uVar3;
  int in_ECX;
  undefined1 local_10 [4];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097ca38;
  local_c = ExceptionList;
  if (((*(int *)(DAT_00a9e5a0 + 0x50c4) != 0) && (*(int *)(in_ECX + 0x90) != DAT_00a9d068)) &&
     (*(int *)(in_ECX + 0x9c) != DAT_00a9d068)) {
    ExceptionList = &local_c;
    iVar1 = FUN_004ecbb0();
    if (iVar1 != 0) {
      uVar3 = *(undefined4 *)(in_ECX + 0x9c);
      piVar2 = (int *)FUN_00634850(uVar3);
      if (piVar2 != (int *)0x0) {
        FUN_004d58b0(uVar3);
        FUN_004ecbb0();
        uVar3 = FUN_00608040();
        FUN_004fbd10();
        local_4 = 0;
        FUN_004fc010(local_10,u__kbunitDebugText__d___00a205b8,uVar3);
        (**(code **)(*piVar2 + 0x68))(local_10);
        FUN_004da130(*(undefined4 *)(in_ECX + 0x9c));
        local_4 = 0xffffffff;
        thunk_FUN_004fd150();
      }
    }
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_0083fdf0 @ 0x0083fdf0 (size=1815)
 * Strings: D:\titan\aiplanattack.cpp
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

uint FUN_0083fdf0(undefined4 param_1)

{
  byte *pbVar1;
  byte bVar2;
  char cVar3;
  undefined4 uVar4;
  int iVar5;
  int iVar6;
  int *piVar7;
  int *piVar8;
  float fVar9;
  undefined *puVar10;
  float *pfVar11;
  uint uVar12;
  uint *puVar13;
  int in_ECX;
  char *pcVar14;
  int iVar15;
  float *pfVar16;
  float10 fVar17;
  undefined4 uVar18;
  float local_9c;
  int local_94;
  int local_90;
  int local_88;
  float local_84;
  float local_80;
  float local_7c;
  undefined **local_78;
  int *local_74;
  int local_70;
  int local_6c;
  undefined1 local_68;
  undefined1 local_67;
  float local_64;
  float local_60;
  float local_5c;
  int local_58;
  int local_54;
  int local_50;
  undefined4 local_4c;
  undefined4 local_48;
  undefined4 local_44;
  uint local_40;
  undefined4 local_3c;
  undefined4 local_38;
  undefined4 local_34;
  undefined4 local_30;
  undefined4 local_2c;
  undefined4 local_28;
  undefined4 local_24;
  undefined4 local_20;
  undefined4 local_1c;
  undefined1 local_18 [12];
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00992156;
  local_c = ExceptionList;
  iVar6 = *(int *)(*(int *)(in_ECX + 8) + 8);
  if (iVar6 != 0) {
    ExceptionList = &local_c;
    uVar4 = FUN_00841c20(4,0);
    iVar5 = FUN_005b4df0(uVar4);
    local_50 = *(int *)(iVar6 + 0xb8);
    if ((iVar5 != 0) && (local_50 != 0)) {
      if ((DAT_00af4a14 & 1) == 0) {
        DAT_00af4a14 = DAT_00af4a14 | 1;
        DAT_00af4a04 = (undefined4 *)0x0;
        DAT_00af4a08 = 0;
        _DAT_00af4a0c = 0;
        DAT_00af4a10 = 0;
        DAT_00af4a11 = 0;
        _DAT_00af4a00 = &PTR_LAB_00997b78;
        FUN_004ce1a7(&LAB_00840570);
      }
      FUN_007f1040(&DAT_00af4a00,0);
      if ((0 < DAT_00af4a08) && (local_54 = FUN_005b1100(*DAT_00af4a04), local_54 != 0)) {
        local_88 = 3;
        iVar6 = FUN_00841bb0(5);
        if (0 < iVar6) {
          local_88 = FUN_00841c20(5,0);
        }
        iVar6 = *(int *)(iVar5 + 0x34);
        local_74 = (int *)0x0;
        local_70 = 0;
        local_6c = 0;
        local_68 = 0;
        local_67 = 0;
        local_78 = &PTR_FUN_009a89f8;
        local_4 = 0;
        piVar8 = local_74;
        iVar5 = iVar6;
        local_58 = iVar6;
        if (0 < iVar6) {
          iVar15 = 1;
          local_6c = 1;
          if (1 < iVar6) {
            do {
              iVar15 = iVar15 * 2;
              local_6c = iVar15;
            } while (iVar15 < iVar6);
          }
          iVar15 = local_6c;
          piVar7 = (int *)FUN_00401080(local_6c * 0x38 + 4);
          local_4._0_1_ = 1;
          if (piVar7 == (int *)0x0) {
            piVar8 = (int *)0x0;
          }
          else {
            piVar8 = piVar7 + 1;
            *piVar7 = iVar15;
            FUN_004ce2ba(piVar8,0x38,iVar15,&LAB_00840510,FUN_004268f0);
          }
          local_4 = (uint)local_4._1_3_ << 8;
          if (piVar8 == (int *)0x0) {
            piVar8 = local_74;
            iVar5 = local_70;
          }
        }
        local_70 = iVar5;
        local_74 = piVar8;
        local_94 = 0;
        if (0 < iVar6) {
          pfVar16 = (float *)(local_74 + 7);
          do {
            uVar4 = FUN_005e5240(local_94);
            fVar9 = (float)FUN_005b4290(uVar4);
            if ((fVar9 != 0.0) && (1 < *(int *)((int)fVar9 + 0x10))) {
              pfVar16[4] = fVar9;
              iVar6 = FUN_005b1190(param_1);
              if (iVar6 != 0) {
                FUN_007f1970(local_18,1);
                local_34 = *(undefined4 *)(iVar6 + 8);
                local_3c = *(undefined4 *)(iVar6 + 4);
                local_38 = 0;
                local_2c = 0;
                local_30 = local_3c;
                local_28 = local_34;
                fVar17 = (float10)FUN_0063e370(local_18);
                pfVar16[-1] = (float)fVar17;
                fVar17 = (float10)FUN_005e45c0(1);
                *pfVar16 = (float)fVar17;
                if (*(int *)((int)fVar9 + 0x10) < 2) {
                  puVar10 = &DAT_00af4c10;
                }
                else {
                  puVar10 = *(undefined **)((int)fVar9 + 0xc);
                }
                fVar17 = (float10)FUN_0063e370(puVar10);
                *pfVar16 = (float)(fVar17 + (float10)*pfVar16);
                if (*(int *)((int)fVar9 + 0x10) < 2) {
                  puVar10 = &DAT_00af4c10;
                }
                else {
                  puVar10 = (undefined *)
                            (*(int *)((int)fVar9 + 0xc) + -0xc + *(int *)((int)fVar9 + 0x10) * 0xc);
                }
                local_4c = *(undefined4 *)(iVar6 + 4);
                local_44 = *(undefined4 *)(iVar6 + 8);
                local_48 = 0;
                local_20 = 0;
                local_24 = local_4c;
                local_1c = local_44;
                fVar17 = (float10)FUN_0063e370(puVar10);
                *pfVar16 = (float)(fVar17 + (float10)*pfVar16);
              }
              pfVar16[1] = *(float *)((int)fVar9 + 0x3c);
              pbVar1 = (byte *)(*(int *)((int)fVar9 + 0x24) + 1);
              *pbVar1 = *pbVar1 | 2;
              *(undefined1 *)(pfVar16 + 3) = 1;
              local_90 = 0;
              if (0 < *(int *)((int)fVar9 + 0x10)) {
                do {
                  pfVar11 = (float *)FUN_005e42f0(local_90);
                  local_84 = *pfVar11;
                  local_80 = pfVar11[1];
                  local_7c = pfVar11[2];
                  iVar6 = FUN_005dca40(&local_84);
                  if (iVar6 != 0) {
                    if (((2 < *(uint *)(iVar6 + 0x7c)) &&
                        (local_40 = **(byte **)(iVar6 + 0x78) & 4,
                        (**(byte **)(iVar6 + 0x78) & 4) != 0)) &&
                       (pfVar16[5] != (float)(int)*(short *)(iVar6 + 0xc6))) {
                      *(undefined1 *)((int)pfVar16 + 0xd) = 1;
                      pbVar1 = (byte *)(*(int *)((int)fVar9 + 0x24) + 1);
                      *pbVar1 = *pbVar1 | 1;
                      pfVar16[5] = (float)(int)*(short *)(iVar6 + 0xc6);
                      FUN_005b0510(1);
                      uVar18 = 1;
                      uVar4 = FUN_007f04a0(1);
                      FUN_005b06a0(1,uVar4,uVar18);
                      iVar6 = FUN_005ccd60(4,0);
                      if (-1 < iVar6) {
                        FUN_005b0700(1,iVar6);
                        FUN_005b0740(1,2);
                        FUN_005b0830(1,pfVar16[5]);
                        FUN_005b08d0(1);
                        iVar6 = FUN_005b0650(1);
                        if (0 < iVar6) {
                          *(undefined1 *)(pfVar16 + 6) = 1;
                        }
                      }
                    }
                    if (local_90 == 0) {
                      pfVar11 = (float *)FUN_005e42f0(0);
                      local_64 = *pfVar11;
                      local_60 = pfVar11[1];
                      local_5c = pfVar11[2];
                    }
                    else {
                      cVar3 = FUN_005b43c0(&local_64,&local_84,(int)*(short *)(local_54 + 0x10),
                                           param_1,0x3f800000,0,0);
                      if (cVar3 == '\0') {
                        if (*(char *)(pfVar16 + 3) == '\x01') {
                          pfVar16[-7] = local_84;
                          pfVar16[-6] = local_80;
                          pfVar16[-5] = local_7c;
                          pfVar16[-4] = local_64;
                          pfVar16[-3] = local_60;
                          pfVar16[-2] = local_5c;
                        }
                        *(undefined1 *)(pfVar16 + 3) = 0;
                        pbVar1 = (byte *)(*(int *)((int)fVar9 + 0x24) + 1);
                        *pbVar1 = *pbVar1 & 0xfd;
                      }
                      local_64 = local_84;
                      local_60 = local_80;
                      local_5c = local_7c;
                    }
                  }
                  local_90 = local_90 + 1;
                } while (local_90 < *(int *)((int)fVar9 + 0x10));
              }
            }
            local_94 = local_94 + 1;
            pfVar16 = pfVar16 + 0xe;
            iVar6 = local_58;
          } while (local_94 < local_58);
        }
        if (local_88 == 2) {
          iVar5 = FUN_0068f180(7,s_D__titan_aiplanattack_cpp_00a713f4,0x74d);
          uVar4 = FUN_005e5240(iVar5 % iVar6);
          uVar12 = FUN_005b4290(uVar4);
        }
        else {
          if (local_88 == 3) {
            local_9c = -3.4028235e+38;
            if (0 < iVar6) {
              uVar12 = 0;
              pcVar14 = (char *)((int)local_74 + 0x29);
              do {
                if (*(uint *)(pcVar14 + 3) != 0) {
                  fVar9 = (float)*(int *)(pcVar14 + -5) * -5.0;
                  if ((*pcVar14 == '\x01') && (fVar9 = fVar9 - 1.0, pcVar14[0xb] == '\0')) {
                    fVar9 = fVar9 - 5.0;
                  }
                  if (pcVar14[-1] == '\x01') {
                    fVar9 = fVar9 + 9.0;
                  }
                  if (*(float *)(pcVar14 + -0xd) * 0.5 <= *(float *)(pcVar14 + -0x11)) {
                    fVar9 = fVar9 - 1.0;
                  }
                  else {
                    fVar9 = fVar9 + 1.0;
                  }
                  if (local_9c < fVar9) {
                    uVar12 = *(uint *)(pcVar14 + 3);
                    local_9c = fVar9;
                  }
                }
                pcVar14 = pcVar14 + 0x38;
                iVar6 = iVar6 + -1;
              } while (iVar6 != 0);
              goto LAB_00840436;
            }
          }
          else if (0 < iVar6) {
            uVar12 = 0;
            puVar13 = (uint *)(local_74 + 8);
            do {
              if (puVar13[3] == 0) goto LAB_0084042a;
              if (uVar12 == 0) {
LAB_00840428:
                uVar12 = puVar13[3];
              }
              else if (local_88 == 0) {
                if ((*puVar13 <= *(uint *)(uVar12 + 0x3c)) &&
                   ((*(uint *)(uVar12 + 0x3c) != *puVar13 ||
                    ((int)puVar13[1] < *(int *)(uVar12 + 0x38))))) goto LAB_00840428;
              }
              else if ((local_88 == 1) &&
                      ((*(uint *)(uVar12 + 0x3c) <= *puVar13 &&
                       ((*(uint *)(uVar12 + 0x3c) != *puVar13 ||
                        ((int)puVar13[1] < *(int *)(uVar12 + 0x38))))))) goto LAB_00840428;
LAB_0084042a:
              puVar13 = puVar13 + 0xe;
              iVar6 = iVar6 + -1;
            } while (iVar6 != 0);
            goto LAB_00840436;
          }
          uVar12 = 0;
        }
LAB_00840436:
        if (((((*(char *)(*(int *)(in_ECX + 8) + 0x1c1) == '\0') && (uVar12 != 0)) &&
             (8 < *(uint *)(uVar12 + 0x28))) &&
            ((bVar2 = *(byte *)(*(int *)(uVar12 + 0x24) + 1), local_40 = bVar2 & 1, (bVar2 & 1) != 0
             && (iVar6 = FUN_005d3af0(), iVar6 != 2)))) && (iVar6 = 0, 0 < local_70)) {
          pcVar14 = (char *)((int)local_74 + 0x29);
          do {
            if (*pcVar14 == '\0') {
              uVar12 = local_74[iVar6 * 0xe + 0xb];
              if (local_74 == (int *)0x0) {
                ExceptionList = local_c;
                return uVar12;
              }
              iVar6 = local_74[-1];
              goto LAB_008404d5;
            }
            iVar6 = iVar6 + 1;
            pcVar14 = pcVar14 + 0x38;
          } while (iVar6 < local_70);
        }
        if (local_74 == (int *)0x0) {
          ExceptionList = local_c;
          return uVar12;
        }
        iVar6 = local_74[-1];
LAB_008404d5:
        local_4 = 0xffffffff;
        piVar8 = local_74 + -1;
        FUN_004ce1c6(local_74,0x38,iVar6,FUN_004268f0);
        FUN_004010a0(piVar8);
        ExceptionList = local_c;
        return uVar12;
      }
    }
  }
  ExceptionList = local_c;
  return 0;
}



