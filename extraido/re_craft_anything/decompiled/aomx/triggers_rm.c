// Auto-decompiled by Ghidra 12.1.4 ARM64 | Program: aomxnocd.exe | Subsystem: triggers_rm

/* ============================================================
 * Function: FUN_0041fed0 @ 0x0041fed0 (size=233)
 * Strings: D:\rts3\aeditorscreen.cpp | ATriggerGadget | ATrigGroupEditor | ATriggerArmyGadget
 * ============================================================ */

void FUN_0041fed0(void)

{
  undefined4 uVar1;
  undefined4 *puVar2;
  int *piVar3;
  int in_ECX;
  undefined1 local_4 [4];
  
  puVar2 = (undefined4 *)
           FUN_0061c160(local_4,s_ATriggerGadget_00a054d0,DAT_00a9d068,
                        s_D__rts3_aeditorscreen_cpp_00a0548c,0x1a9);
  *(undefined4 *)(in_ECX + 0x44) = *puVar2;
  puVar2 = (undefined4 *)
           FUN_00619590(local_4,s_ATrigGroupEditor_00a054bc,DAT_00a9d068,
                        s_D__rts3_aeditorscreen_cpp_00a0548c,0x1aa);
  *(undefined4 *)(in_ECX + 0x48) = *puVar2;
  puVar2 = (undefined4 *)
           FUN_00617f20(local_4,s_ATriggerArmyGadget_00a054a8,DAT_00a9d068,
                        s_D__rts3_aeditorscreen_cpp_00a0548c,0x1ab);
  uVar1 = *(undefined4 *)(in_ECX + 0x44);
  *(undefined4 *)(in_ECX + 0x4c) = *puVar2;
  piVar3 = (int *)FUN_00424750(uVar1);
  if (piVar3 != (int *)0x0) {
    FUN_004d58b0(uVar1);
    if (piVar3 != (int *)0x0) {
      (**(code **)(*piVar3 + 4))();
    }
  }
  uVar1 = *(undefined4 *)(in_ECX + 0x48);
  piVar3 = (int *)FUN_00424750(uVar1);
  if (piVar3 != (int *)0x0) {
    FUN_004d58b0(uVar1);
    if (piVar3 != (int *)0x0) {
      (**(code **)(*piVar3 + 4))();
    }
  }
  uVar1 = *(undefined4 *)(in_ECX + 0x4c);
  piVar3 = (int *)FUN_00424750(uVar1);
  if (piVar3 != (int *)0x0) {
    FUN_004d58b0(uVar1);
    if (piVar3 != (int *)0x0) {
      (**(code **)(*piVar3 + 4))();
    }
  }
  return;
}



/* ============================================================
 * Function: FUN_004e5630 @ 0x004e5630 (size=1125)
 * Strings: Initializing database | Initializing technologies | Initializing terrain types | Initializing protounits | Initializing tech tree | Initializing random map generator | Initializing trigger system | Loading player colors | Creating inventory manager | Loading skies | Creating help manager | Generating Proto Anim Extents
 * ============================================================ */

undefined4 FUN_004e5630(void)

{
  char cVar1;
  void *pvVar2;
  undefined4 uVar3;
  int iVar4;
  int *in_ECX;
  void *pvStack_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097492d;
  pvStack_c = ExceptionList;
  ExceptionList = &pvStack_c;
  pvVar2 = (void *)FUN_00401080(0x3c);
  local_4 = 0;
  if (pvVar2 == (void *)0x0) {
    DAT_00aa1ecc = 0;
  }
  else {
    DAT_00aa1ecc = FUN_005976d0();
  }
  local_4 = 0xffffffff;
  if (DAT_00aa1ecc == 0) {
    (**(code **)(*in_ECX + 0xc))();
    ExceptionList = pvStack_c;
    return 0;
  }
  FUN_004268f0(DAT_00aa3284,0,s_Initializing_database_00a1c11c);
  iVar4 = *(int *)in_ECX[0x51];
  uVar3 = FUN_004fcc40();
  cVar1 = (**(code **)(iVar4 + 4))(uVar3);
  if (cVar1 != '\0') {
    iVar4 = FUN_00401080(0x30);
    puStack_8 = (undefined1 *)0x1;
    if (iVar4 == 0) {
      iVar4 = 0;
    }
    else {
      iVar4 = FUN_006f8cf0();
    }
    puStack_8 = (undefined1 *)0xffffffff;
    in_ECX[0x353] = iVar4;
    if (iVar4 == 0) {
      (**(code **)(*in_ECX + 0xc))();
      ExceptionList = pvVar2;
      return 0;
    }
    FUN_005a74c0();
    FUN_0062a6f0(0x569c);
    cVar1 = FUN_004ee2b0();
    if (cVar1 == '\0') {
      ExceptionList = pvVar2;
      return 0;
    }
    FUN_004268f0(DAT_00aa3284,0,s_Initializing_technologies_00a1c100);
    cVar1 = FUN_004e5e50();
    if (cVar1 != '\0') {
      FUN_004268f0(DAT_00aa3284,0,s_Initializing_terrain_types_00a1c0e4);
      cVar1 = FUN_004e5d30();
      if (cVar1 != '\0') {
        FUN_004268f0(DAT_00aa3284,0,s_Initializing_protounits_00a1c0cc);
        FUN_0062a6f0(0x569d);
        cVar1 = (**(code **)(*in_ECX + 0x14))(in_ECX + 0x134,in_ECX + 0x175,0);
        if (cVar1 != '\0') {
          FUN_004268f0(DAT_00aa3284,0,s_Initializing_tech_tree_00a1c0b4);
          FUN_004e5e60();
          if ((int *)in_ECX[0x345] != (int *)0x0) {
            (**(code **)(*(int *)in_ECX[0x345] + 0x18))();
          }
          FUN_004268f0(DAT_00aa3284,0,s_Initializing_random_map_generato_00a1c090);
          iVar4 = FUN_00401080(0x2b68);
          puStack_8 = (undefined1 *)0x2;
          if (iVar4 == 0) {
            iVar4 = 0;
          }
          else {
            iVar4 = FUN_0065cc70();
          }
          puStack_8 = (undefined1 *)0xffffffff;
          in_ECX[0x349] = iVar4;
          if ((iVar4 != 0) && (cVar1 = FUN_0065d300(), cVar1 != '\0')) {
            FUN_004f0060();
            FUN_004f0440();
            FUN_004268f0(DAT_00aa3284,0,s_Initializing_trigger_system_00a1c074);
            iVar4 = FUN_00401080(0x24c);
            puStack_8 = (undefined1 *)0x3;
            if (iVar4 == 0) {
              iVar4 = 0;
            }
            else {
              iVar4 = FUN_0067dd80();
            }
            puStack_8 = (undefined1 *)0xffffffff;
            in_ECX[0x35e] = iVar4;
            if (iVar4 != 0) {
              FUN_0067e580();
              FUN_004268f0(DAT_00aa3284,0,s_Loading_player_colors_00a1c05c);
              FUN_004ee960();
              FUN_004268f0(DAT_00aa3284,0,s_Creating_inventory_manager_00a1c040);
              iVar4 = DAT_00ad1ac4;
              if (DAT_00ad1ac4 != 0) {
                FUN_006f8a70();
                FUN_004010a0(iVar4);
              }
              iVar4 = FUN_00401080(0x3c);
              puStack_8 = (undefined1 *)0x4;
              if (iVar4 == 0) {
                DAT_00ad1ac4 = 0;
              }
              else {
                DAT_00ad1ac4 = FUN_006f88d0();
              }
              puStack_8 = (undefined1 *)0xffffffff;
              if (DAT_00ad1ac4 != 0) {
                FUN_006f8b70();
                FUN_004268f0(DAT_00aa3284,0,s_Loading_skies_00a1c030);
                FUN_004f1610();
                FUN_004268f0(DAT_00aa3284,0,s_Creating_help_manager_00a1c018);
                iVar4 = FUN_00401080(0x14);
                puStack_8 = (undefined1 *)0x5;
                if (iVar4 == 0) {
                  iVar4 = 0;
                }
                else {
                  iVar4 = FUN_006ad230();
                }
                puStack_8 = (undefined1 *)0xffffffff;
                in_ECX[0x36f] = iVar4;
                if (iVar4 != 0) {
                  FUN_006ad280();
                  cVar1 = (**(code **)(*in_ECX + 300))();
                  if (cVar1 != '\0') {
                    FUN_004268f0(DAT_00aa3284,0,s_Generating_Proto_Anim_Extents_00a1bff8);
                    cVar1 = FUN_006f2eb0();
                    if (cVar1 != '\0') {
                      FUN_004268f0(DAT_00aa3284,0,s_Finished_BGame__initializeDepend_00a1bfd4);
                      iVar4 = in_ECX[0x393];
                      if (iVar4 != 0) {
                        FUN_00580dc0();
                        FUN_004010a0(iVar4);
                        in_ECX[0x393] = 0;
                      }
                      iVar4 = FUN_00401080(0x14);
                      puStack_8 = (undefined1 *)0x6;
                      if (iVar4 == 0) {
                        iVar4 = 0;
                      }
                      else {
                        iVar4 = FUN_00580da0();
                      }
                      puStack_8 = (undefined1 *)0xffffffff;
                      in_ECX[0x393] = iVar4;
                      if (iVar4 != 0) {
                        FUN_00580e70();
                      }
                      ExceptionList = pvVar2;
                      return 1;
                    }
                  }
                }
              }
            }
          }
        }
      }
    }
  }
  (**(code **)(*in_ECX + 0xc))();
  ExceptionList = pvVar2;
  return 0;
}



/* ============================================================
 * Function: FUN_00618470 @ 0x00618470 (size=576)
 * Strings: uitriggroupeditor.xml | TGEditor-list | TGEditor-insbtn | TGEditor-delbtn | TGEditor-RadioButtons | TGEditor-Groups | TGEditor-Groups-name | TGEditor-Groups-list | TGEditor-Triggers | TGEditor-Triggers-list1 | TGEditor-Triggers-insbtn | TGEditor-Triggers-delbtn
 * ============================================================ */

void FUN_00618470(void)

{
  char *pcVar1;
  undefined4 uVar2;
  undefined4 *puVar3;
  int *piVar4;
  int in_ECX;
  undefined1 **ppuVar5;
  char *pcStack_24;
  undefined1 local_14 [4];
  undefined1 *local_10;
  void *pvStack_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_009820b8;
  pvStack_c = ExceptionList;
  pcStack_24 = (char *)0x618496;
  ExceptionList = &pvStack_c;
  FUN_004fbd10();
  pcStack_24 = s_uitriggroupeditor_xml_00a252bc;
  local_4 = 0;
  uVar2 = FUN_004fcc40();
  FUN_004f3a10(local_14,&DAT_00a052bc,uVar2);
  local_10 = (undefined1 *)&pcStack_24;
  FUN_004d7470(in_ECX);
  uVar2 = FUN_0061f4b0();
  ppuVar5 = &local_10;
  FUN_00406c70(ppuVar5,uVar2);
  FUN_00406c60();
  puVar3 = (undefined4 *)FUN_004fad40(ppuVar5,uVar2);
  pcVar1 = (char *)*puVar3;
  *(char **)(in_ECX + 0x17c) = pcVar1;
  pcStack_24 = pcVar1;
  piVar4 = (int *)FUN_00424750();
  if (piVar4 != (int *)0x0) {
    pcStack_24 = pcVar1;
    FUN_004d58b0();
    pcStack_24 = (char *)0x0;
    (**(code **)(*piVar4 + 0x4c))();
    pcStack_24 = (char *)0x1;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_list_00a252ac);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x148) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_insbtn_00a2529c);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x14c) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_delbtn_00a2528c);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x150) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_RadioButtons_00a25274);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x154) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Groups_00a25264);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x158) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Groups_name_00a2524c);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x15c) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Groups_list_00a25234);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x160) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Triggers_00a25220);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x164) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Triggers_list1_00a25208);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x168) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Triggers_insbtn_00a251ec);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x16c) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Triggers_delbtn_00a251d0);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x170) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Triggers_group2_00a251b4);
    pcStack_24 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x174) = *puVar3;
    puVar3 = (undefined4 *)FUN_004d76a0(&local_10,s_TGEditor_Triggers_list2_00a2519c);
    *(undefined4 *)(in_ECX + 0x178) = *puVar3;
    pcStack_24 = (char *)0x61868d;
    FUN_004d2960();
  }
  local_4 = 0xffffffff;
  pcStack_24 = (char *)0x61869e;
  FUN_004f31b0();
  ExceptionList = pvStack_c;
  return;
}



/* ============================================================
 * Function: FUN_00619b30 @ 0x00619b30 (size=1270)
 * Strings: uitriggereditor.xml | trEdit-Triggers | trEdit-Trigger-group | trEdit-CondEffPanel | trEdit-Trigger-list | trEdit-Trigger-insbtn | trEdit-Trigger-copybtn | trEdit-Trigger-delbtn | trEdit-Trigger-RadioButtons | trEdit-Trigger-activebtn | trEdit-Trigger-runimmediatelybtn | trEdit-Trigger-loopbtn
 * ============================================================ */

void FUN_00619b30(void)

{
  char *pcVar1;
  undefined4 *puVar2;
  int *piVar3;
  int iVar4;
  undefined1 *puVar5;
  undefined4 uVar6;
  int in_ECX;
  undefined1 **extraout_ECX;
  char *pcVar7;
  undefined1 **ppuStack_40;
  char *pcStack_3c;
  char *pcStack_38;
  undefined1 local_24 [4];
  undefined1 *puStack_20;
  undefined4 *puStack_1c;
  undefined1 *local_18;
  undefined1 *puStack_14;
  undefined1 auStack_10 [4];
  void *pvStack_c;
  undefined1 *puStack_8;
  uint local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00982290;
  pvStack_c = ExceptionList;
  pcStack_38 = (char *)0x619b57;
  ExceptionList = &pvStack_c;
  FUN_004fbd10();
  pcStack_38 = s_uitriggereditor_xml_00a25588;
  local_4 = 0;
  pcStack_3c = (char *)0x619b74;
  pcStack_3c = (char *)FUN_004fcc40();
  ppuStack_40 = (undefined1 **)&DAT_00a052bc;
  FUN_004f3a10(local_24);
  ppuStack_40 = (undefined1 **)0x619b93;
  local_18 = (undefined1 *)&pcStack_38;
  FUN_004d7470();
  pcStack_3c = (char *)0x619b9c;
  pcStack_3c = (char *)FUN_0061f4b0();
  ppuStack_40 = &local_18;
  FUN_00406c70();
  FUN_00406c60();
  puVar2 = (undefined4 *)FUN_004fad40();
  pcVar7 = (char *)*puVar2;
  *(char **)(in_ECX + 0x1c4) = pcVar7;
  pcStack_3c = (char *)0x619bc9;
  pcStack_38 = pcVar7;
  piVar3 = (int *)FUN_00424750();
  if (piVar3 != (int *)0x0) {
    pcStack_3c = (char *)0x619bdc;
    pcStack_38 = pcVar7;
    FUN_004d58b0();
    pcStack_38 = (char *)0x0;
    pcStack_3c = (char *)0x619be8;
    (**(code **)(*piVar3 + 0x4c))();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Triggers_00a25578;
    ppuStack_40 = &local_18;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_group_00a25560;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x148) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_00a2554c;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x14c) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_list_00a25538;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x150) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_insbtn_00a25520;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x184) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_copybtn_00a25508;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x160) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_delbtn_00a254f0;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x164) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_RadioButtons_00a254d4;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x168) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_activebtn_00a254b8;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x180) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x154) = *puVar2;
    pcStack_3c = s_trEdit_Trigger_runimmediatelybtn_00a25494;
    ppuStack_40 = &local_18;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_loopbtn_00a2547c;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x158) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_name_00a25468;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x15c) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Trigger_priority_00a25450;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x194) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Condition_list_00a25438;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x198) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_Effect_list_00a25424;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x188) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_list_00a25408;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x18c) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_insbtn_00a253ec;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 400) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_copybtn_00a253d0;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x16c) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_delbtn_00a253b4;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x170) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    *(undefined4 *)(in_ECX + 0x174) = *puVar2;
    pcStack_3c = s_trEdit_CondEffPanel_type_00a25398;
    ppuStack_40 = &local_18;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_custom_00a2537c;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x1a0) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_name_00a25360;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x1a4) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_orbox_00a25344;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x19c) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcStack_38 = (char *)0x1;
    pcStack_3c = s_trEdit_CondEffPanel_notbox_00a25328;
    ppuStack_40 = &local_18;
    *(undefined4 *)(in_ECX + 0x17c) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d76a0();
    pcVar7 = *(char **)(in_ECX + 0x1a4);
    *(undefined4 *)(in_ECX + 0x178) = *puVar2;
    pcStack_3c = (char *)0x619e7c;
    pcStack_38 = pcVar7;
    piVar3 = (int *)FUN_00424750();
    if (piVar3 != (int *)0x0) {
      pcStack_3c = (char *)0x619e8b;
      pcStack_38 = pcVar7;
      FUN_004d58b0();
      pcStack_38 = (char *)0x0;
      pcStack_3c = (char *)0x619e97;
      (**(code **)(*piVar3 + 0x4c))();
    }
    pcVar7 = *(char **)(in_ECX + 0x1a0);
    pcStack_3c = (char *)0x619ea3;
    pcStack_38 = pcVar7;
    iVar4 = FUN_004e43d0();
    if (iVar4 != 0) {
      pcStack_3c = (char *)0x619eb2;
      pcStack_38 = pcVar7;
      FUN_004d58b0();
      pcVar7 = *(char **)(iVar4 + 0x170);
      ppuStack_40 = (undefined1 **)0x619ebe;
      pcStack_3c = pcVar7;
      piVar3 = (int *)FUN_0050c7b0();
      if (piVar3 != (int *)0x0) {
        pcStack_3c = (char *)0x619ecd;
        pcStack_38 = pcVar7;
        FUN_004d58b0();
        pcStack_38 = (char *)0x35;
        pcStack_3c = (char *)0x619ed9;
        (**(code **)(*piVar3 + 0x58))();
        pcStack_3c = (char *)0x34;
        ppuStack_40 = (undefined1 **)0x619ee2;
        (**(code **)(*piVar3 + 0x58))();
      }
    }
    pcVar7 = *(char **)(in_ECX + 0x150);
    pcStack_3c = (char *)0x619eee;
    pcStack_38 = pcVar7;
    puVar5 = (undefined1 *)FUN_00424750();
    local_18 = puVar5;
    if (puVar5 != (undefined1 *)0x0) {
      pcStack_3c = (char *)0x619f05;
      pcStack_38 = pcVar7;
      FUN_004d58b0();
      pcVar7 = *(char **)(in_ECX + 0x198);
      pcStack_3c = (char *)0x619f14;
      pcStack_38 = pcVar7;
      piVar3 = (int *)FUN_00611b70();
      if (piVar3 != (int *)0x0) {
        pcStack_3c = (char *)0x619f23;
        pcStack_38 = pcVar7;
        FUN_004d58b0();
        pcStack_38 = (char *)0x40800000;
        pcStack_3c = (char *)0x0;
        ppuStack_40 = (undefined1 **)0x619f34;
        FUN_006098e0();
        pcStack_38 = (char *)0x37;
        piVar3[0x66] = 0x3f800000;
        pcStack_3c = (char *)0x619f47;
        (**(code **)(*piVar3 + 0x58))();
      }
      pcStack_38 = (char *)0x619f50;
      FUN_004fbd10();
      puStack_1c = (undefined4 *)(in_ECX + 0x1a8);
      local_4 = CONCAT31(local_4._1_3_,1);
      pcVar7 = (char *)0x18;
      do {
        ppuStack_40 = &puStack_20;
        pcStack_3c = s_CustomTriggerParam__d_00a25310;
        pcStack_38 = pcVar7;
        FUN_004f3a10();
        pcStack_38 = (char *)0x130;
        pcStack_3c = s_D__titan_gadtrigger_cpp_00a252f8;
        puStack_14 = (undefined1 *)&ppuStack_40;
        ppuStack_40 = extraout_ECX;
        FUN_004d7470(puVar5);
        uVar6 = FUN_0061f4b0();
        puVar2 = (undefined4 *)FUN_00850890(auStack_10,uVar6);
        pcVar1 = (char *)*puVar2;
        *puStack_1c = pcVar1;
        piVar3 = (int *)FUN_00424750(pcVar1);
        if (piVar3 == (int *)0x0) goto LAB_00619ff4;
        pcStack_3c = (char *)0x619fc5;
        pcStack_38 = pcVar1;
        FUN_004d58b0();
        pcStack_38 = (char *)0x619fcf;
        (**(code **)(*piVar3 + 4))();
        pcStack_38 = (char *)0x0;
        pcStack_3c = (char *)0x619fd8;
        (**(code **)(*piVar3 + 0x4c))();
        pcVar7 = pcVar7 + 1;
        puStack_1c = puStack_1c + 1;
        puVar5 = local_18;
      } while ((int)pcVar7 < 0x1f);
      pcStack_38 = (char *)0x619ff4;
      FUN_004d2960();
LAB_00619ff4:
      local_4 = local_4 & 0xffffff00;
      pcStack_38 = (char *)0x61a002;
      FUN_004f31b0();
    }
  }
  local_4 = 0xffffffff;
  pcStack_38 = (char *)0x61a013;
  FUN_004f31b0();
  ExceptionList = pvStack_c;
  return;
}



/* ============================================================
 * Function: FUN_00621ef0 @ 0x00621ef0 (size=745)
 * Strings: BrushFunctionsTerrain | BrushFunctionsSampleTexture | BrushFunctionsAdjustElevation | BrushFunctionsCopyPaste | BrushFunctionsPlaceObject | BrushFunctionsDeleteObjects | BrushFunctionsForestTool | BrushFunctionsCliffTool | BrushFunctionsWaterTool | BrushFunctionsEditWater | ATriggerGadget | ATrigGroupEditor
 * ============================================================ */

void FUN_00621ef0(void)

{
  undefined4 uVar1;
  undefined4 *puVar2;
  int iVar3;
  int in_ECX;
  undefined1 local_4 [4];
  
  if (*(int *)(DAT_00a9e5a0 + 0x50c4) != 0) {
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsTerrain_00a25960);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0x70) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061e860);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsSampleTexture_00a25978);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0x74) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061ead0);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsAdjustElevation_00a260dc);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0x88) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(FUN_0071ff20);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsCopyPaste_00a25aa0);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0xa0) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061fb50);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsPlaceObject_00a260c0);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0x98) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061ed30);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsDeleteObjects_00a260a4);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0xa4) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061edb0);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsForestTool_00a26088);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0x78) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061f060);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsCliffTool_00a26070);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0x84) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061f870);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsWaterTool_00a26058);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0x7c) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061f1d0);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_BrushFunctionsEditWater_00a26040);
    uVar1 = *puVar2;
    *(undefined4 *)(in_ECX + 0x80) = uVar1;
    iVar3 = FUN_00424750(uVar1);
    if (iVar3 != 0) {
      FUN_004d58b0(uVar1);
      if (iVar3 != 0) {
        FUN_004d7d40(&LAB_0061f4c0);
      }
    }
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_ATriggerGadget_00a054d0);
    *(undefined4 *)(in_ECX + 0xa8) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_ATrigGroupEditor_00a054bc);
    *(undefined4 *)(in_ECX + 0xac) = *puVar2;
    puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_ACameraTrackGadget_00a05478);
    *(undefined4 *)(in_ECX + 0xb0) = *puVar2;
  }
  return;
}



/* ============================================================
 * Function: FUN_0067e880 @ 0x0067e880 (size=1022)
 * Strings: %s*.xml | trigger | version | Conditions | Effects
 * ============================================================ */

void FUN_0067e880(void)

{
  char cVar1;
  int iVar2;
  int iVar3;
  undefined1 *puVar4;
  undefined4 uVar5;
  char *pcVar6;
  int iVar7;
  int extraout_ECX;
  uint uVar8;
  int in_stack_00000020;
  int in_stack_0000002c;
  void *in_stack_000028a8;
  char *_Str2;
  void *local_c;
  undefined *local_8;
  int local_4;
  
  local_4 = -1;
  local_8 = &DAT_009866a9;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004ce350();
  if (*(int *)(extraout_ECX + 0x60) < 0) {
    *(undefined4 *)(extraout_ECX + 0x60) = 1;
    iVar2 = *(int *)(extraout_ECX + 0x60);
    while (iVar2 < 0) {
      iVar2 = *(int *)(extraout_ECX + 0x60) << 1;
      *(int *)(extraout_ECX + 0x60) = iVar2;
    }
    iVar2 = FUN_00401080(*(int *)(extraout_ECX + 0x60) << 2);
    if (iVar2 != 0) {
      uVar8 = (0 < (int)*(uint *)(extraout_ECX + 0x5c)) - 1 & *(uint *)(extraout_ECX + 0x5c);
      if (*(int *)(extraout_ECX + 0x58) != 0) {
        iVar3 = 0;
        if (0 < (int)uVar8) {
          do {
            *(undefined4 *)(iVar2 + iVar3 * 4) =
                 *(undefined4 *)(*(int *)(extraout_ECX + 0x58) + iVar3 * 4);
            iVar3 = iVar3 + 1;
          } while (iVar3 < (int)uVar8);
        }
        FUN_004010a0(*(undefined4 *)(extraout_ECX + 0x58));
      }
      *(int *)(extraout_ECX + 0x58) = iVar2;
      goto LAB_0067e90d;
    }
  }
  else {
LAB_0067e90d:
    *(undefined4 *)(extraout_ECX + 0x5c) = 0;
  }
  if (*(int *)(extraout_ECX + 0x4c) < 0) {
    *(undefined4 *)(extraout_ECX + 0x4c) = 1;
    iVar2 = *(int *)(extraout_ECX + 0x4c);
    while (iVar2 < 0) {
      iVar2 = *(int *)(extraout_ECX + 0x4c) << 1;
      *(int *)(extraout_ECX + 0x4c) = iVar2;
    }
    iVar2 = FUN_00401080(*(int *)(extraout_ECX + 0x4c) << 2);
    if (iVar2 == 0) goto LAB_0067e97a;
    uVar8 = (0 < (int)*(uint *)(extraout_ECX + 0x48)) - 1 & *(uint *)(extraout_ECX + 0x48);
    if (*(int *)(extraout_ECX + 0x44) != 0) {
      iVar3 = 0;
      if (0 < (int)uVar8) {
        do {
          *(undefined4 *)(iVar2 + iVar3 * 4) =
               *(undefined4 *)(*(int *)(extraout_ECX + 0x44) + iVar3 * 4);
          iVar3 = iVar3 + 1;
        } while (iVar3 < (int)uVar8);
      }
      FUN_004010a0(*(undefined4 *)(extraout_ECX + 0x44));
    }
    *(int *)(extraout_ECX + 0x44) = iVar2;
  }
  *(undefined4 *)(extraout_ECX + 0x48) = 0;
LAB_0067e97a:
  FUN_004fbd10();
  FUN_004f3a10(&local_8,s__s__xml_00a09c1c,DAT_00a9d244 + 0x8e0);
  FUN_004fbd10();
  FUN_004fbd10();
  FUN_004fbd10();
  if (local_8 == (undefined *)0x0) {
    puVar4 = &DAT_00a9d314;
  }
  else {
    puVar4 = *(undefined1 **)(local_8 + 8);
  }
  FUN_004fbd60(puVar4);
  iVar2 = FUN_00519180(&local_c,1,&stack0x00000000,0,0);
  in_stack_00000020 = iVar2;
  thunk_FUN_004fd150();
  if (iVar2 == 0) {
    thunk_FUN_004fd150();
    thunk_FUN_004fd150();
    thunk_FUN_004fd150();
    FUN_004f31b0();
  }
  else {
    FUN_0055ef80();
    FUN_004fbd10();
    do {
      iVar3 = 0;
      iVar2 = DAT_00a9d244 + 0x8e0;
      uVar5 = FUN_004fcc40();
      FUN_004f3a10(&local_4,&DAT_00a052bc,iVar2,uVar5);
      if (local_4 == 0) {
        puVar4 = &DAT_00a9d314;
      }
      else {
        puVar4 = *(undefined1 **)(local_4 + 8);
      }
      cVar1 = FUN_0055f400(puVar4,0,1);
      iVar2 = in_stack_0000002c;
      if ((cVar1 != '\0') && (in_stack_0000002c != 0)) {
        FUN_0055e1b0();
        _Str2 = s_trigger_00a0a30c;
        pcVar6 = (char *)FUN_004fcc40();
        iVar7 = stricmp(pcVar6,_Str2);
        if ((iVar7 == 0) &&
           (cVar1 = FUN_0055df70(s_version_00a1bcb0,&stack0x0000001c), cVar1 != '\0')) {
          local_c = (void *)0x0;
          uVar5 = FUN_004fcc40(&local_c);
          cVar1 = FUN_0067b800(uVar5);
          if (((cVar1 != '\0') && ((void *)0x1 < local_c)) && (0 < *(int *)(iVar2 + 0x10))) {
            do {
              uVar5 = FUN_0055e060(iVar3);
              FUN_0055e1b0();
              pcVar6 = (char *)FUN_004fcc40();
              iVar7 = stricmp(s_Conditions_00a2ca9c,pcVar6);
              if (iVar7 == 0) {
                FUN_00682c70(uVar5);
              }
              else {
                FUN_0055e1b0();
                pcVar6 = (char *)FUN_004fcc40();
                iVar7 = stricmp(s_Effects_00a2ca94,pcVar6);
                if (iVar7 == 0) {
                  FUN_00682e00(uVar5);
                }
              }
              iVar3 = iVar3 + 1;
            } while (iVar3 < *(int *)(iVar2 + 0x10));
          }
        }
      }
      cVar1 = FUN_00517b10(&stack0x00000000);
    } while (cVar1 != '\0');
    FUN_00517e30();
    FUN_004f31b0();
    FUN_0055f140();
    thunk_FUN_004fd150();
    thunk_FUN_004fd150();
    thunk_FUN_004fd150();
    FUN_004f31b0();
  }
  ExceptionList = in_stack_000028a8;
  return;
}



/* ============================================================
 * Function: FUN_00681870 @ 0x00681870 (size=322)
 * Strings: Trigger_%d
 * ============================================================ */

void FUN_00681870(void)

{
  int iVar1;
  undefined4 *puVar2;
  int iVar3;
  char cVar4;
  int iVar5;
  int *in_ECX;
  undefined4 uVar6;
  undefined1 local_14 [4];
  int local_10;
  void *local_c;
  undefined *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &DAT_00986993;
  local_c = ExceptionList;
  iVar5 = in_ECX[8];
  if (((-1 < iVar5) && (iVar5 < in_ECX[5])) &&
     (puVar2 = *(undefined4 **)(in_ECX[4] + iVar5 * 4), puVar2 != (undefined4 *)0x0)) {
    ExceptionList = &local_c;
    local_10 = FUN_00401080(0x50);
    local_4 = 0;
    if (local_10 == 0) {
      iVar5 = 0;
    }
    else {
      iVar5 = *in_ECX;
      *in_ECX = iVar5 + 1;
      iVar5 = FUN_0067ca80(iVar5);
    }
    local_4 = 0xffffffff;
    if (iVar5 != 0) {
      if (in_ECX[0x12] == 0) {
        uVar6 = 0;
      }
      else {
        uVar6 = *(undefined4 *)in_ECX[0x11];
      }
      FUN_0067d550(uVar6);
      if (in_ECX[0x17] == 0) {
        uVar6 = 0;
      }
      else {
        uVar6 = *(undefined4 *)in_ECX[0x16];
      }
      FUN_0067d6b0(uVar6);
      iVar3 = in_ECX[0xd];
      iVar1 = iVar3 + 1;
      if ((iVar1 <= in_ECX[0xe]) || (*(char *)((int)in_ECX + 0x3d) == '\0')) {
        cVar4 = FUN_004ccd90(iVar1,0);
        if (cVar4 != '\0') {
          *(int *)(in_ECX[0xc] + iVar3 * 4) = iVar5;
        }
      }
      FUN_004fbd10();
      local_4 = 1;
      FUN_004fc010(local_14,u_Trigger__d_00a2cd18,*(undefined4 *)(iVar5 + 0x30));
      FUN_0067d910(local_14);
      *(undefined4 *)(iVar5 + 0x38) = *puVar2;
      FUN_0067c690(*(undefined4 *)(iVar5 + 0x30));
      local_4 = 0xffffffff;
      thunk_FUN_004fd150();
    }
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_00681dd0 @ 0x00681dd0 (size=801)
 * Strings: %s%s.xs | //============================================================================== | // TEST TRIGGER SCRIPT | void main(void)  { | trEventSetHandler(%d,  "eventHandler"); | void eventHandler(int eventID=-1)  {     switch(eventID)     { | Trigger enabling rule %s | case %d:     {        xsEnableRule("_%s");        trEcho("%s");        break;     } | }  }
 * ============================================================ */

undefined4 FUN_00681dd0(int param_1)

{
  int iVar1;
  bool bVar2;
  bool bVar3;
  char cVar4;
  undefined4 uVar5;
  undefined1 *puVar6;
  int iVar7;
  undefined4 uVar8;
  int in_ECX;
  int iVar9;
  int local_14;
  int local_10;
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  iVar7 = param_1;
  local_4 = 0xffffffff;
  puStack_8 = &LAB_009869f8;
  local_c = ExceptionList;
  iVar9 = 0;
  if (param_1 == 0) {
    uVar5 = 0;
  }
  else {
    ExceptionList = &local_c;
    local_10 = in_ECX;
    FUN_00683b40();
    FUN_004fbd10();
    local_4 = 0;
    FUN_004f3a10(&param_1,s__s_s_xs_00a29464,DAT_00a9d244 + 0x8e0,iVar7);
    if (param_1 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(param_1 + 8);
    }
    FUN_004fbd60(puVar6);
    local_4._0_1_ = 1;
    cVar4 = FUN_00519570(&local_14,0);
    local_4._0_1_ = 0;
    thunk_FUN_004fd150();
    if (cVar4 != '\0') {
      if (param_1 == 0) {
        puVar6 = &DAT_00a9d314;
      }
      else {
        puVar6 = *(undefined1 **)(param_1 + 8);
      }
      FUN_004fbd60(puVar6);
      local_4._0_1_ = 2;
      FUN_005196e0(&local_14,0x80,0);
      local_4._0_1_ = 0;
      thunk_FUN_004fd150();
    }
    if (param_1 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(param_1 + 8);
    }
    FUN_004fbd60(puVar6);
    local_4._0_1_ = 3;
    iVar7 = FUN_00518f90(&local_14,2,6,1);
    local_4 = (uint)local_4._1_3_ << 8;
    thunk_FUN_004fd150();
    if (iVar7 == 0) {
      local_4 = 0xffffffff;
      FUN_004f31b0();
      uVar5 = 0;
    }
    else {
      FUN_0051aaa0(iVar7,s__________________________________00a2ce58);
      FUN_0051aaa0(iVar7,&DAT_00a1da98);
      FUN_0051aaa0(iVar7,s____TEST_TRIGGER_SCRIPT_00a2ce40);
      FUN_0051aaa0(iVar7,&DAT_00a1da98);
      FUN_0051aaa0(iVar7,s__________________________________00a2ce58);
      FUN_0051aaa0(iVar7,&DAT_00a1da98);
      FUN_0051aaa0(iVar7,&DAT_00a08b18);
      FUN_0051aaa0(iVar7,s_void_main_void____00a2ce28);
      bVar2 = false;
      bVar3 = false;
      if (0 < *(int *)(in_ECX + 0x34)) {
        do {
          bVar2 = bVar3;
          iVar1 = *(int *)(*(int *)(in_ECX + 0x30) + iVar9 * 4);
          if ((iVar1 != 0) && (*(int *)(iVar1 + 0x3c) != -1)) {
            FUN_0051aaa0(iVar7,s_trEventSetHandler__d___eventHand_00a2cdf8,
                         *(undefined4 *)(iVar1 + 0x3c));
            bVar2 = true;
          }
          iVar9 = iVar9 + 1;
          bVar3 = bVar2;
        } while (iVar9 < *(int *)(in_ECX + 0x34));
      }
      FUN_0051aaa0(iVar7,s___00a2c89c);
      if (bVar2) {
        FUN_0051aaa0(iVar7,s_void_eventHandler_int_eventID__1_00a2cdb4);
        iVar9 = 0;
        if (0 < *(int *)(in_ECX + 0x34)) {
          do {
            iVar1 = *(int *)(*(int *)(in_ECX + 0x30) + iVar9 * 4);
            if ((iVar1 != 0) && (*(int *)(iVar1 + 0x3c) != -1)) {
              uVar5 = *(undefined4 *)(iVar1 + 0x3c);
              uVar8 = FUN_004fcc40();
              FUN_004fbd10();
              local_4._0_1_ = 4;
              FUN_004f3a10(&local_14,s_Trigger_enabling_rule__s_00a2cd98,uVar8);
              if (local_14 == 0) {
                puVar6 = &DAT_00a9d314;
              }
              else {
                puVar6 = *(undefined1 **)(local_14 + 8);
              }
              FUN_0051aaa0(iVar7,s_case__d____xsEnableRule____s____t_00a2cd3c,uVar5,uVar8,puVar6);
              local_4 = (uint)local_4._1_3_ << 8;
              FUN_004f31b0();
              in_ECX = local_10;
            }
            iVar9 = iVar9 + 1;
          } while (iVar9 < *(int *)(in_ECX + 0x34));
        }
        FUN_0051aaa0(iVar7,s_____00a2cd30);
      }
      iVar9 = 0;
      if (0 < *(int *)(in_ECX + 0x34)) {
        do {
          if ((*(int *)(*(int *)(in_ECX + 0x30) + iVar9 * 4) != 0) &&
             (cVar4 = FUN_0067ccd0(iVar7), cVar4 == '\0')) {
            FUN_0051b780();
            local_4 = 0xffffffff;
            FUN_004f31b0();
            ExceptionList = local_c;
            return 0;
          }
          iVar9 = iVar9 + 1;
        } while (iVar9 < *(int *)(in_ECX + 0x34));
      }
      FUN_0051b780();
      local_4 = 0xffffffff;
      FUN_004f31b0();
      uVar5 = 1;
    }
  }
  ExceptionList = local_c;
  return uVar5;
}



/* ============================================================
 * Function: FUN_006bfdc0 @ 0x006bfdc0 (size=324)
 * Strings: Triggers | aiDebug
 * ============================================================ */

undefined4 FUN_006bfdc0(void)

{
  undefined4 *puVar1;
  char cVar2;
  int iVar3;
  int in_ECX;
  void *pvStack_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0098830b;
  pvStack_c = ExceptionList;
  ExceptionList = &pvStack_c;
  iVar3 = FUN_00401080(0x250);
  local_4 = 0;
  if (iVar3 == 0) {
    iVar3 = 0;
  }
  else {
    iVar3 = FUN_006cb670(s_Triggers_00a52f80,0xffffffff);
  }
  local_4 = 0xffffffff;
  *(int *)(in_ECX + 0x40) = iVar3;
  if (iVar3 != 0) {
    FUN_006cbad0(&LAB_0087b780,0);
    FUN_006cbad0(FUN_0087b740,0);
    cVar2 = FUN_006cb8a0(1);
    puVar1 = *(undefined4 **)(in_ECX + 0x40);
    if (cVar2 == '\0') {
      if (puVar1 != (undefined4 *)0x0) {
        (**(code **)*puVar1)(1);
      }
      *(undefined4 *)(in_ECX + 0x40) = 0;
    }
    else {
      *(code **)puVar1[4] = FUN_00679b10;
      *(undefined1 *)(*(int *)(*(int *)(in_ECX + 0x40) + 0x10) + 0x1c) = 1;
      *(code **)(*(int *)(*(int *)(in_ECX + 0x40) + 0x10) + 4) = FUN_00679b10;
      *(undefined1 *)(*(int *)(*(int *)(in_ECX + 0x40) + 0x10) + 0x1d) = 0;
      *(code **)(*(int *)(*(int *)(in_ECX + 0x40) + 0x10) + 8) = FUN_00679b10;
      FUN_007215c0(DAT_00a9d244 + 0x8e0);
      FUN_00721600(DAT_00a9d244 + 0x9e4);
      iVar3 = FUN_00595940(s_aiDebug_00a0a6c0,0);
      if ((iVar3 == 0) || ((*(byte *)(iVar3 + 0x18) & 8) != 0)) {
        *(undefined1 *)(*(int *)(*(int *)(in_ECX + 0x40) + 0x14) + 0x9b) = 0;
      }
    }
  }
  FUN_004f32c0();
  ExceptionList = pvStack_c;
  return 1;
}



/* ============================================================
 * Function: FUN_006bff10 @ 0x006bff10 (size=526)
 * Strings: BTriggerRuntime::update:
 * ============================================================ */

void FUN_006bff10(void)

{
  int iVar1;
  char cVar2;
  int iVar3;
  int iVar4;
  int in_ECX;
  uint uVar5;
  int iVar6;
  
  if (*(int *)(in_ECX + 0x40) == 0) {
    return;
  }
  if (*(char *)(*(int *)(in_ECX + 0x40) + 0x20) == '\0') {
    return;
  }
  FUN_006cc350(s_BTriggerRuntime__update__00a52f8c);
  iVar4 = *(int *)(in_ECX + 8);
  iVar6 = 0;
  *(undefined1 *)(in_ECX + 0x28) = 1;
  if (0 < iVar4) {
    do {
      iVar3 = FUN_006c0e70(*(undefined4 *)(*(int *)(in_ECX + 4) + iVar6 * 4));
      if (-1 < iVar3) {
        FUN_006cc110(iVar3,*(undefined4 *)(*(int *)(in_ECX + 4) + iVar6 * 4),0);
      }
      iVar6 = iVar6 + 1;
    } while (iVar6 < iVar4);
  }
  if (*(int *)(in_ECX + 0xc) < 0) {
    *(undefined4 *)(in_ECX + 0xc) = 1;
    iVar4 = *(int *)(in_ECX + 0xc);
    while (iVar4 < 0) {
      iVar4 = *(int *)(in_ECX + 0xc) << 1;
      *(int *)(in_ECX + 0xc) = iVar4;
    }
    iVar4 = FUN_00401080(*(int *)(in_ECX + 0xc) << 2);
    if (iVar4 != 0) {
      uVar5 = (0 < (int)*(uint *)(in_ECX + 8)) - 1 & *(uint *)(in_ECX + 8);
      if (*(int *)(in_ECX + 4) != 0) {
        iVar6 = 0;
        if (0 < (int)uVar5) {
          do {
            *(undefined4 *)(iVar4 + iVar6 * 4) = *(undefined4 *)(*(int *)(in_ECX + 4) + iVar6 * 4);
            iVar6 = iVar6 + 1;
          } while (iVar6 < (int)uVar5);
        }
        FUN_004010a0(*(undefined4 *)(in_ECX + 4));
      }
      *(int *)(in_ECX + 4) = iVar4;
      goto LAB_006bffd7;
    }
  }
  else {
LAB_006bffd7:
    *(undefined4 *)(in_ECX + 8) = 0;
  }
  *(undefined1 *)(in_ECX + 0x28) = 0;
  iVar4 = 0;
  if (0 < *(int *)(in_ECX + 0x1c)) {
    do {
      iVar3 = *(int *)(in_ECX + 8);
      iVar1 = *(int *)(in_ECX + 0x18);
      iVar6 = iVar3 + 1;
      if (((iVar6 <= *(int *)(in_ECX + 0xc)) || (*(char *)(in_ECX + 0x11) == '\0')) &&
         (cVar2 = FUN_004ccd90(iVar6,0), cVar2 != '\0')) {
        *(undefined4 *)(*(int *)(in_ECX + 4) + iVar3 * 4) = *(undefined4 *)(iVar1 + iVar4 * 4);
      }
      iVar4 = iVar4 + 1;
    } while (iVar4 < *(int *)(in_ECX + 0x1c));
  }
  if (*(int *)(in_ECX + 0x20) < 0) {
    *(undefined4 *)(in_ECX + 0x20) = 1;
    iVar4 = *(int *)(in_ECX + 0x20);
    while (iVar4 < 0) {
      iVar4 = *(int *)(in_ECX + 0x20) << 1;
      *(int *)(in_ECX + 0x20) = iVar4;
    }
    iVar4 = FUN_00401080(*(int *)(in_ECX + 0x20) << 2);
    if (iVar4 == 0) goto LAB_006c0094;
    uVar5 = (0 < (int)*(uint *)(in_ECX + 0x1c)) - 1 & *(uint *)(in_ECX + 0x1c);
    if (*(int *)(in_ECX + 0x18) != 0) {
      iVar6 = 0;
      if (0 < (int)uVar5) {
        do {
          *(undefined4 *)(iVar4 + iVar6 * 4) = *(undefined4 *)(*(int *)(in_ECX + 0x18) + iVar6 * 4);
          iVar6 = iVar6 + 1;
        } while (iVar6 < (int)uVar5);
      }
      FUN_004010a0(*(undefined4 *)(in_ECX + 0x18));
    }
    *(int *)(in_ECX + 0x18) = iVar4;
  }
  *(undefined4 *)(in_ECX + 0x1c) = 0;
LAB_006c0094:
  FUN_006cc560(*(uint *)(*(int *)(DAT_00a9d244 + 0x140) + 0x194) / 1000);
  FUN_006cc000(*(undefined4 *)(*(int *)(DAT_00a9d244 + 0x140) + 0x194),0);
  iVar4 = *(int *)(*(int *)(in_ECX + 0x40) + 0x1c);
  if (iVar4 != 0) {
    iVar6 = *(int *)(in_ECX + 0x8c);
    iVar3 = 0;
    if (0 < iVar6) {
      do {
        FUN_008b5c30(*(undefined4 *)(*(int *)(in_ECX + 0x88) + iVar3 * 4),1,
                     *(undefined4 *)(iVar4 + 0x140));
        iVar3 = iVar3 + 1;
      } while (iVar3 < iVar6);
    }
    FUN_004ccd90(0,0);
  }
  return;
}



/* ============================================================
 * Function: FUN_006cc000 @ 0x006cc000 (size=264)
 * Strings: BXSRuntime::interpretTrigger: currentTime=%d:
 * ============================================================ */

undefined1 FUN_006cc000(uint param_1,undefined4 param_2)

{
  uint uVar1;
  char cVar2;
  int in_ECX;
  
  if ((((*(int *)(in_ECX + 0x18) != 0) && (*(int *)(in_ECX + 0x1c) != 0)) &&
      (*(char *)(in_ECX + 0x20) != '\0')) &&
     (cVar2 = FUN_0080deb0(), uVar1 = param_1, cVar2 != '\x01')) {
    if (*(int *)(*(int *)(in_ECX + 0x1c) + 0x108) < 1) {
      if (*(char *)(*(int *)(in_ECX + 0x10) + 0x1f) == '\x01') {
        FUN_0072af60(*(int *)(in_ECX + 0x10),&DAT_00a9a164);
        FUN_0072af60(*(undefined4 *)(in_ECX + 0x10),&DAT_00a9a164);
        FUN_0072af60(*(undefined4 *)(in_ECX + 0x10),s_BXSRuntime__interpretTrigger__cu_00a53c30,
                     uVar1);
      }
      FUN_006ccbf0(param_2);
      FUN_008b6060();
      param_1 = param_1 & 0xffffff00;
      cVar2 = FUN_008b8650(*(undefined4 *)(in_ECX + 0x1c),uVar1,0,&param_1);
      if (cVar2 != '\0') {
        while ((char)param_1 != '\x01') {
          param_1 = param_1 & 0xffffff00;
          cVar2 = FUN_008b8650(*(undefined4 *)(in_ECX + 0x1c),uVar1,0,&param_1);
          if (cVar2 == '\0') {
            *(undefined1 *)(in_ECX + 0x20) = 0;
            return 0;
          }
        }
        FUN_008b6060();
        cVar2 = FUN_0080deb0();
        if (cVar2 != '\0') {
          return 1;
        }
        FUN_006ccbf0(0);
        return 1;
      }
    }
    else {
      cVar2 = FUN_008b88d0(*(int *)(in_ECX + 0x1c),1);
      if (cVar2 != '\0') {
        return 1;
      }
    }
    *(undefined1 *)(in_ECX + 0x20) = 0;
  }
  return 0;
}



/* ============================================================
 * Function: FUN_008ae4a0 @ 0x008ae4a0 (size=30146)
 * Strings: trEcho | Syscall config error - Unable to add the '%s' syscall. | Syscall config error - Unable to add string parm %s for syscall '%s'. | trEcho( <echoString> ): Trigger echo. | trDelayedRuleActivation | trDelayedRuleActivation( <rulename> ): adds a rule to the runtime to be activated on the next update. | trTime | trTime( void ): Returns the current gametime in Seconds. | trTimeMS | trTimeMS( void ): Returns the current gametime in Milliseconds. | trUnitSelectClear | trUnitSelectClear( void ): Clears the units in the trigger selection system.
 * ============================================================ */

undefined4 FUN_008ae4a0(int param_1)

{
  char cVar1;
  undefined4 uVar2;
  
  if (param_1 == 0) {
    return 0;
  }
  cVar1 = FUN_0059be80(s_trEcho_00a8388c,&LAB_008a6330,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trEcho_00a8388c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trEcho__<echoString>____Trigger_e_00a83864);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trDelayedRuleActivation_00a8384c,&LAB_008a6300,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trDelayedRuleActivation_00a8384c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trDelayedRuleActivation__<rulena_00a837e4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trTime_00a837dc,&LAB_008a63e0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trTime_00a837dc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trTime__void____Returns_the_curr_00a837a0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trTimeMS_00a83794,&LAB_008a6410,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trTimeMS_00a83794);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trTimeMS__void____Returns_the_cu_00a83754);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitSelectClear_00a83740,&LAB_008a64a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitSelectClear_00a83740);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitSelectClear__void____Clear_00a836f0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitSelect_00a836e0,&LAB_008a6530,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitSelect_00a836e0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitSelect__<unitScenarioName>_00a83688);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitSelectByID_00a83674,&LAB_008a6570,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitSelectByID_00a83674);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitSelectByID__<unitID>_____S_00a83620);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitMoveToPoint_00a8360c,&LAB_008a65d0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitMoveToPoint_00a8360c);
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
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitMoveToPoint__<x>_<y>_<z>_<_00a835a0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitMoveToUnit_00a8358c,&LAB_008a6d20,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitMoveToUnit_00a8358c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitMoveToUnit__<unitScenarioN_00a83508);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitMoveFromArea_00a834f4,&LAB_008a67e0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitMoveFromArea_00a834f4);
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
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a10b78);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x41200000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitMoveFromArea__<x>_<y>_<z>_<_00a83450);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitBuildUnit_00a83440,&LAB_008a6f30,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitBuildUnit_00a83440);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(DAT_00afdf80,DAT_00afdf84,DAT_00afdf88);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,(double)DAT_00afdf80,
                 (double)DAT_00afdf84,(double)DAT_00afdf88,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitBuildUnit__<protoUnitName>_00a833c4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitDoWorkOnUnit_00a833b0,&LAB_008a7330,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitDoWorkOnUnit_00a833b0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitDoWorkOnUnit__<unitScenari_00a8333c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitGarrison_00a8332c,&LAB_008a7540,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitGarrison_00a8332c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitGarrison__<unitScenarioNam_00a832c0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trImmediateUnitGarrison_00a832a8,&LAB_008a7750,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trImmediateUnitGarrison_00a832a8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trImmediateUnitGarrison__<unitSc_00a8322c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitDistanceToPoint_00a83214,&LAB_008a7960,4);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trUnitDistanceToPoint_00a83214);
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
  cVar1 = FUN_0059c210(s_trUnitDistanceToPoint__<x>_<y>_<_00a831a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitDistanceToUnit_00a83190,&LAB_008a7af0,4);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitDistanceToUnit_00a83190
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitDistanceToUnit__<unitScena_00a83118);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitDistanceToUnitID_00a83100,&LAB_008a7b30,4);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trUnitDistanceToUnitID_00a83100);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitDistanceToUnitID__<unitID>_00a83090);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCountUnitsInArea_00a8307c,&LAB_008a7b90,4);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCountUnitsInArea_00a8307c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a10b78);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x41200000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x40240000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCountUnitsInArea_centerUnit__m_00a8303c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitSetAnimation_00a83028,&LAB_008a7dd0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitSetAnimation_00a83028);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitSetAnimation__<animationNa_00a82fa8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitAlive_00a82f9c,&LAB_008a7eb0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitAlive_00a82f9c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitAlive__void____Returns_tru_00a82f58);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitDead_00a82f4c,&LAB_008a7f40,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitDead_00a82f4c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitDead__void____Returns_true_00a82f08);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitDelete_00a82ef8,&LAB_008a7fd0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitDelete_00a82ef8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitDelete__remove____removes_o_00a82eb8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitDestroy_00a82ea8,&LAB_008a80b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitDestroy_00a82ea8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitDestroy_void___destroys_th_00a82e74);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitCreate_00a82e64,&LAB_008a81a0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitCreate_00a82e64);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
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
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitCreate__<protoName>_<scena_00a82e00);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitGetHeading_00a82dec,&LAB_008a8340,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitGetHeading_00a82dec);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitGetHeading__<scenarioName>_00a82dac);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitSetHeading_00a82d98,&LAB_008a83b0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitSetHeading_00a82d98);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitSetHeading__<degrees>____s_00a82d60);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitSetHP_00a82d54,&LAB_008a8520,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitSetHP_00a82d54);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0xbff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitSetHP__<hitpoints>____set_t_00a82d0c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitVisToPlayer_00a82cf8,&LAB_008a8600,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitVisToPlayer_00a82cf8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitVisToPlayer_playerID___ret_00a82c90);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitHasLOS_00a82c80,&LAB_008a86e0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitHasLOS_00a82c80);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitHasLOS_playerID___returns_t_00a82c18);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitConvert_00a82c08,FUN_008a8780,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitConvert_00a82c08);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitConvert_playerID___convert_00a82bc8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitPercentComplete_00a82bb0,&LAB_008a8830,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trUnitPercentComplete_00a82bb0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitPercentComplete___returns_t_00a82b6c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitPercentDamaged_00a82b54,&LAB_008a88a0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitPercentDamaged_00a82b54
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitPercentDamaged___returns_t_00a82b14);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitTeleport_00a82b04,&LAB_008a8910,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitTeleport_00a82b04);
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
  cVar1 = FUN_0059c210(s_trUnitTeleport___moves_units_fro_00a82ab8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitHighlight_00a82aa8,&LAB_008a8a30,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitHighlight_00a82aa8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x40000000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x40000000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitHighlight_seconds____does_s_00a82a5c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitChangeProtoUnit_00a82a44,&LAB_008a8b40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trUnitChangeProtoUnit_00a82a44);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitChangeProtoUnit___changes_t_00a829f8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitChangeInArea_00a829e4,&LAB_008a8e40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitChangeInArea_00a829e4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(2);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a10b78);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Axeman_00a24000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x41200000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitChangeInArea_FromPlayerID__00a82990);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitGetContained_00a8297c,&LAB_008a9360,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitGetContained_00a8297c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitGetContained___returns_the_00a82940);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitGetIsContained_00a82928,&LAB_008a93c0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitGetIsContained_00a82928
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&PTR_LAB_00a21930);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitGetIsContained_matchType____00a828c4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitEjectContained_00a828ac,&LAB_008a94d0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitEjectContained_00a828ac
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitEjectContained___ejects_al_00a82878);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitIsSelected_00a82864,&LAB_008a9540,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitIsSelected_00a82864);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitIsSelected___returns_if_th_00a82824);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitTypeIsSelected_00a8280c,&LAB_008a95c0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitTypeIsSelected_00a8280c
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitTypeIsSelected___returns_i_00a827c8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitIsOwnedBy_00a827b8,&LAB_008a9690,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitIsOwnedBy_00a827b8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitIsOwnedBy_playerID___deter_00a82758);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitSetStance_00a82748,&LAB_008a9740,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitSetStance_00a82748);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitSetStance___set_the_stance_00a82708);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCameraCut_00a826fc,&LAB_008a9860,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCameraCut_00a826fc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(DAT_00afdf80,DAT_00afdf84,DAT_00afdf88);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,(double)DAT_00afdf80,
                 (double)DAT_00afdf84,(double)DAT_00afdf88,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(DAT_00afdf80,DAT_00afdf84,DAT_00afdf88);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,(double)DAT_00afdf80,
                 (double)DAT_00afdf84,(double)DAT_00afdf88,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(DAT_00afdf80,DAT_00afdf84,DAT_00afdf88);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,(double)DAT_00afdf80,
                 (double)DAT_00afdf84,(double)DAT_00afdf88,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(DAT_00afdf80,DAT_00afdf84,DAT_00afdf88);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,(double)DAT_00afdf80,
                 (double)DAT_00afdf84,(double)DAT_00afdf88,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCameraCut__pos__dir__up__right_00a826ac);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trWaypointClear_00a8269c,&LAB_008a9950,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trWaypointClear_00a8269c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trWaypointClear__void____Clears_t_00a8264c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trWaypointAddPoint_00a82638,&LAB_008a9980,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trWaypointAddPoint_00a82638);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(DAT_00afdf80,DAT_00afdf84,DAT_00afdf88);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,(double)DAT_00afdf80,
                 (double)DAT_00afdf84,(double)DAT_00afdf88,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trWaypointAddPoint__<vector>____A_00a825e0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trWaypointAddUnit_00a825cc,&LAB_008a99d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trWaypointAddUnit_00a825cc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trWaypointAddUnit__<unitScenario_00a82558);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCurrentPlayer_00a82548,&LAB_008a6470,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCurrentPlayer_00a82548);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCurrentPlayer____returns_the_c_00a82518);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetCurrentPlayerStatus_00a824fc,&LAB_008a6480,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trSetCurrentPlayerStatus_00a824fc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetCurrentPlayerStatus_<active_00a824a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerUnitCount_00a82494,&LAB_008aaff0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerUnitCount_00a82494);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerUnitCount_playerID___ret_00a82448);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerBuildingCount_00a82430,&LAB_008ab0f0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerBuildingCount_00a82430);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerBuildingCount_playerID___00a823dc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerUnitAndBuildingCount_00a823bc,&LAB_008aaf20,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerUnitAndBuildingCount_00a823bc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerUnitAndBuildingCount_pla_00a82358);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerUnitCountSpecific_00a8233c,&LAB_008ab150,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerUnitCountSpecific_00a8233c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Village_Idiot_00a8232c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerUnitCountSpecific_player_00a822d0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerTribute_00a822c0,FUN_008ab1d0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerTribute_00a822c0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a822b8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerTribute_from__resource__a_00a8226c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerResourceCount_00a82254,&LAB_008ab290,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerResourceCount_00a82254);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a822b8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerResourceCount_playerID__r_00a821f8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerDefeated_00a821e4,&LAB_008ab390,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerDefeated_00a821e4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerDefeated_playerID___retu_00a82194);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerActive_00a82184,&LAB_008ab3d0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerActive_00a82184);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerActive_playerID___return_00a8213c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetPlayerDefeated_00a82128,&LAB_008ab410,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSetPlayerDefeated_00a82128)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetPlayerDefeated__call_this_w_00a82070);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetPlayerWon_00a82060,FUN_008ab440,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSetPlayerWon_00a82060);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetPlayerWon__call_this_when_a_00a81fb0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trEndGame_00a81fa4,FUN_008ab4e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trEndGame_00a81fa4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trEndGame__Signal_that_the_game_h_00a81f78);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerSetDiplomacy_00a81f60,&LAB_008ab4f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerSetDiplomacy_00a81f60
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a68a00);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerSetDiplomacy_playerID_pl_00a81f04);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerGetDiplomacy_00a81eec,&LAB_008ab5d0,0x10);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerGetDiplomacy_00a81eec
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerGetDiplomacy_playerID_pl_00a81e98);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerModifyLOS_00a81e84,&LAB_008ab620,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerModifyLOS_00a81e84);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerModifiedLOS_playerID_can_00a81e30);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerCountBuildingInProgress_00a81e10,&LAB_008ab670,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerCountBuildingInProgress_00a81e10);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerCountBuildingInProgress__00a81db0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerSetActive_00a81d9c,&LAB_008ab6d0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerSetActive_00a81d9c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerSetActive_playerID___set_00a81d64);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerAtPopCap_00a81d50,&LAB_008ab700,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerAtPopCap_00a81d50);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerAtPopCap_playerID___retu_00a81d0c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerGetPopulation_00a81cf4,&LAB_008ab750,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerGetPopulation_00a81cf4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerGetPopulation_playerID___00a81cb4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trEventSetHandler_00a81ca0,&LAB_008a9a10,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trEventSetHandler_00a81ca0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trEventSetHandler_<eventID>_<han_00a81c4c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trEventFire_00a81c40,&LAB_008a9a40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trEventFire_00a81c40);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trEventFire_<eventID>___cause_an_00a81c0c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetUnitIdleProcessing_00a81bf4,&LAB_008a6430,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trSetUnitIdleProcessing_00a81bf4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetUnitIdleProcessing__<bool>___00a81b98);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetObscuredUnits_00a81b84,&LAB_008a6450,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSetObscuredUnits_00a81b84);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetObscuredUnits__<bool>____Se_00a81b2c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trLetterBox_00a81b20,&LAB_008a9a90,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trLetterBox_00a81b20);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trLetterBox_<onOff>___Turns_lett_00a81ae8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSoundPlayFN_00a81ad8,FUN_008a9af0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSoundPlayFN_00a81ad8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7dba4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSoundPlayFN_<filename>___Plays_00a81a8c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSoundPlayPaused_00a81a78,FUN_008a9c10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSoundPlayPaused_00a81a78);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7dba4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSoundPlayPaused_<filename>___P_00a81a28);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSoundTimer_00a81a18,&LAB_008a9d30,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSoundTimer_00a81a18);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSoundTimer_long_milliseconds__l_00a819a0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trFadeOutMusic_00a81990,&LAB_008a9e20,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trFadeOutMusic_00a81990);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x3f800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x3ff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trFadeOutMusic_<duration>___Fade_00a81944);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayNextMusicTrack_00a8192c,&LAB_008a9e40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayNextMusicTrack_00a8192c
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayNextMusicTrack____Plays_th_00a818e8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trFadeOutAllSounds_00a818d4,&LAB_008a9e60,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trFadeOutAllSounds_00a818d4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x3f800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x3ff00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trFadeOutAllSounds_<duration>___F_00a81888);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trBlockAllSounds_00a81874,&LAB_008a9ea0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trBlockAllSounds_00a81874);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trBlockAllSounds_excludeDialog___00a8181c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnblockAllSounds_00a81808,&LAB_008a9ed0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnblockAllSounds_00a81808);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnblockAllSounds____Unblocks_a_00a817b4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trBlockAllAmbientSounds_00a8179c,&LAB_008a9ef0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trBlockAllAmbientSounds_00a8179c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trBlockAllAmbientSounds____block_00a8174c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnBlockAllAmbientSounds_00a81730,&LAB_008a9f10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trUnBlockAllAmbientSounds_00a81730);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnBlockAllAmbientSounds____Unb_00a816cc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSoundPlayDialog_00a816b8,&LAB_008aa030,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSoundPlayDialog_00a816b8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7dba4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a9a164);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSoundPlayDialog_<filename>__<e_00a81638);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trMusicPlay_00a8162c,&LAB_008a9f40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trMusicPlay_00a8162c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7dba4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x40800000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x40100000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trMusicPlay_<filename>_<duration_00a815f0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trMusicPlayCurrent_00a815dc,&LAB_008a9fc0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trMusicPlayCurrent_00a815dc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trMusicPlayCurrent____Plays_the_c_00a815ac);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trMusicStop_00a815a0,&LAB_008a9fe0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trMusicStop_00a815a0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trMusicStop____Stops_the_current_00a81578);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trMusicSetCurrentMusicSet_00a8155c,&LAB_008aa000,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trMusicSetCurrentMusicSet_00a8155c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trMusicSetCurrentMusicSet____set_00a81520);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trMusicSetMood_00a81510,&LAB_008aa160,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trMusicSetMood_00a81510);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trMusicSetMood_<moodID>___Change_00a814c0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCamTrackLoad_00a814b0,&LAB_008aa190,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCamTrackLoad_00a814b0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCamTrackLoad_<filename>___Load_00a8147c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCamTrackPlay_00a8146c,&LAB_008aa1b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCamTrackPlay_00a8146c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0xbf800000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCamTrackPlay_<duration>_<event_00a81424);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trObjectiveSetID_00a81410,&LAB_008aa220,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trObjectiveSetID_00a81410);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trObjectiveSetID_<missionNum>__<_00a813c8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trMessageSetText_00a813b4,FUN_008aa280,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trMessageSetText_00a813b4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trMessageSetText_<text><timeout>_00a81374);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trChatSetStatus_00a81364,&LAB_008aa310,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trChatSetStatus_00a81364);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trChatSetStatus_<onOff>___Change_00a81330);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trChatSend_00a81324,FUN_008aa330,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trChatSend_00a81324);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Hello_00a8131c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trChatSend_fromID_message___Chan_00a812e4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trChatSendToPlayer_00a812d0,FUN_008aa3b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trChatSendToPlayer_00a812d0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Hello_00a8131c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trChatSendToPlayer_fromID_toID_m_00a81274);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trChatSendSpoofed_00a81260,FUN_008aa440,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trChatSendSpoofed_00a81260);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Hello_00a8131c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trChatSendSpoofed_fromID_message_00a81208);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trChatSendSpoofedToPlayer_00a811ec,&LAB_008aa570,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trChatSendSpoofedToPlayer_00a811ec);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Hello_00a8131c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trChatSendSpoofedToPlayer_fromID_00a8116c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trWriteToLog_00a8115c,&LAB_008aa6b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trWriteToLog_00a8115c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Hello_00a8131c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trWriteToLog_message___Writes_te_00a81124);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trGamePause_00a81118,&LAB_008aa6d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trGamePause_00a81118);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGamePause_<true_false>___pause_00a810e0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trGameLoadScenario_00a810cc,&LAB_008aa6f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trGameLoadScenario_00a810cc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGameLoadScenario_<scenario_nam_00a81088);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trBranchScenario_00a81074,&LAB_008aa780,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trBranchScenario_00a81074);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGameLoadScenario_<dialog_messa_00a81018);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trTechStatusActive_00a81004,&LAB_008aa890,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trTechStatusActive_00a81004);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trTechStatusActive_playerID_tech_00a80fb4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trTechStatusResearching_00a80f9c,&LAB_008aa8d0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trTechStatusResearching_00a80f9c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trTechStatusResearching_playerID_00a80f3c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trTechSetStatus_00a80f2c,&LAB_008aa910,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trTechSetStatus_00a80f2c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trTechSetStatus_playerID_techID_s_00a80edc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trTechGodPower_00a80ecc,&LAB_008aaac0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trTechGodPower_00a80ecc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009feae4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trTechGodPower_playerID_techName_00a80e78);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trTechGodPowerAtPosition_00a80e5c,FUN_008aa960,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trTechGodPowerAtPosition_00a80e5c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009feae4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trTechGodPowerAtPosition_playerI_00a80de4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trTechInvokeGodPower_00a80dcc,&LAB_008aaae0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trTechInvokeGodPower_00a80dcc
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009feae4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(0,0,0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,0,0,0,0,0,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(0,0,0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,0,0,0,0,0,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trTechInvokeGodPower_playerID_te_00a80d78);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trYouWin_00a80d6c,FUN_008aac40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trYouWin_00a80d6c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trYouWin_nextscenario__text___pl_00a80d10);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trYouLose_00a80d04,FUN_008aacd0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trYouLose_00a80d04);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trYouLose_text___player_loses__s_00a80cd0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trShowWinLose_00a80cc0,FUN_008aad60,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trShowWinLose_00a80cc0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7dba4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trShowWinLose_text__soundfile___m_00a80c8c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trShowCampaignDlg_00a80c78,FUN_008aadf0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trShowCampaignDlg_00a80c78);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_message_00a80c70);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trShowCampaignDlg_NextCampaign___00a80c4c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trRenderSky_00a80c40,&LAB_008aae70,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trRenderSky_00a80c40);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_defaultSkyBox_00a80c30);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trRenderSky_<true_false>_<skyNam_00a80bd4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trRenderSnow_00a80bc4,&LAB_008aaeb0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trRenderSnow_00a80bc4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trRenderSnow_<float_percent>___c_00a80b8c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetFogAndBlackmap_00a80b78,&LAB_008aaee0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSetFogAndBlackmap_00a80b78)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetFogAndBlackmap_<true_false>_00a80b28);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trStartGameRecord_00a80b14,&LAB_008abb40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trStartGameRecord_00a80b14);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Default_00a090f8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trStartGameRecord__add_help_stri_00a80af0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trStopGameRecord_00a80adc,&LAB_008abbb0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trStopGameRecord_00a80adc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trStopGameRecord__add_help_strin_00a80ab8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trArmySelect_00a80aa8,FUN_008abbc0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trArmySelect_00a80aa8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Default_00a090f8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trArmySelect_army_info_string___s_00a80a5c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trArmySelectInt_00a80a4c,&LAB_008abc20,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trArmySelectInt_00a80a4c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trArmySelectInt_int_playerID__in_00a809f8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trArmyDispatch_00a809e8,&LAB_008abc50,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trArmyDispatch_00a809e8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Default_00a090f8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Default_00a090f8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trArmyDispatch_<parameters>___cr_00a809a0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetLighting_00a80990,&LAB_008abeb0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSetLighting_00a80990);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x40a00000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x40140000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetLighting_setname__fadetime__00a80938);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCounterAddTime_00a80924,FUN_008a5ea0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCounterAddTime_00a80924);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCounterAddTime_name__start__st_00a808bc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCounterAddUnit_00a808a8,FUN_008a6040,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCounterAddUnit_00a808a8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_villager_00a8089c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCounterAddUnit_name__playerid__00a80824);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCounterAbort_00a80814,&LAB_008a5fd0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCounterAbort_00a80814);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCounterAbort_name___abort_a_co_00a807ec);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCinematicAbort_00a807d8,&LAB_008abed0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCinematicAbort_00a807d8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCinematicAbort____returns_the_a_00a807a0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCinematicDoAbort_00a8078c,&LAB_008abef0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCinematicDoAbort_00a8078c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCinematicDoAbort____aborts_the_00a80760);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trForceNonCinematicModels_00a80744,FUN_008a9a70,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trForceNonCinematicModels_00a80744);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trForceNonCinematicModels____for_00a806fc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUIFlash_00a806f0,&LAB_00888ad0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUIFlash_00a806f0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUIFlash_<gadget_name>_<flash>__00a806b0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUIFlashTech_00a806a0,&LAB_00888b40,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUIFlashTech_00a806a0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUIFlash_<tech_id>_<flash>___fl_00a80664);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUIFlashTrain_00a80654,&LAB_008ac350,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUIFlashTrain_00a80654);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_villager_00a8089c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUIFlash_<proto_name>_<flash>___00a80614);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUIFlashCategory_00a80600,&LAB_00888ba0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUIFlashCategory_00a80600);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUIFlashCategory_<category>_<fl_00a805b8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUIFadeToColor_00a805a8,&LAB_00888bd0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUIFadeToColor_00a805a8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUIFadeToColor_<r>_<g>_<b>_<dur_00a8054c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trRateConstruction_00a80538,&LAB_008abf10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trRateConstruction_00a80538);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x3f000000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x3fe00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trRateConstruction_<rate>___modi_00a80500);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trRateTrain_00a804f4,&LAB_008abf60,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trRateTrain_00a804f4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x3f000000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x3fe00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trRateTrain_<rate>___modify_trai_00a804c8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trRateResearch_00a804b8,&LAB_008abfb0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trRateResearch_00a804b8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x3f000000);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fe76c,0,0x3fe00000,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trRateResearch_<rate>___modify_r_00a80488);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trRatesNormal_00a80478,&LAB_008ac000,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trRatesNormal_00a80478);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trRateResearch_void___restore_al_00a80444);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trMinimapFlare_00a80434,&LAB_008ac030,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trMinimapFlare_00a80434);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c070(0,0,0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_00a670e8,0,0,0,0,0,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trMinimapFlare_<playerID>_<durat_00a803cc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCameraShake_00a803bc,&LAB_008ac0b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCameraShake_00a803bc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCameraShake_<duration>_<streng_00a8037c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerResetBlackMap_00a80364,FUN_008ab780,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerResetBlackMap_00a80364);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerResetBlackMap_<playerID>_00a80310);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerResetBlackMapForAllPlaye_00a802ec,&LAB_008ab7e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerResetBlackMapForAllPlaye_00a802ec);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerResetBlackMapForAllPlaye_00a8029c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerKillAllGodPowers_00a80280,&LAB_008ab820,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerKillAllGodPowers_00a80280);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerKillAllGodPowers_<player_00a80228);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerTechTreeEnabledGodPowers_00a80204,&LAB_008ab850,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerTechTreeEnabledGodPowers_00a80204);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerTechTreeEnabledGodPowers_00a80178);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerKillAllUnits_00a80160,&LAB_008ab880,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayerKillAllUnits_00a80160
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerKillAllUnits_<playerID>_K_00a80114);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerKillAllBuildings_00a800f8,&LAB_008ab9e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerKillAllBuildings_00a800f8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerKillAllBuildings_<player_00a800a4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trIsGadgetVisible_00a80090,&LAB_008ac3a0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trIsGadgetVisible_00a80090);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Default_00a090f8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trIsGadgetVisible_<name>___retur_00a80054);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trModeEnter_00a80048,&LAB_008ac3e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trModeEnter_00a80048);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Pregame_00a10a2c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trModeEnter_<name>___enters_the_m_00a80018);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCampaignAdvance_00a80004,&LAB_008ac1a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCampaignAdvance_00a80004);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCampaignAdvance____advances_th_00a7ffa4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCampaignAdvanceProgress_00a7ff88,&LAB_008ac1d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trCampaignAdvanceProgress_00a7ff88);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCampaignAdvanceProgress____adv_00a7ff1c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCampaignPlayCurrent_00a7ff04,&LAB_008ac1f0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trCampaignPlayCurrent_00a7ff04);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCampaignPlayCurrent____plays_t_00a7fec0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayerGrantResources_00a7fea8,&LAB_008ac210,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trPlayerGrantResources_00a7fea8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayerGrantResources_player__r_00a7fe5c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trAIFunc_00a7fe50,&LAB_008ac100,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trAIFunc_00a7fe50);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_009fe994);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trAIFunc_<playerID>_<functionNam_00a7fe0c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trGetNumberSelectedUnitIDs_00a7fdf0,&LAB_008ac150,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trGetNumberSelectedUnitIDs_00a7fdf0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGetNumberSelectedUnitIDs___00a7fdd0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trGetSelectedUnitID_00a7fdbc,&LAB_008ac170,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trGetSelectedUnitID_00a7fdbc)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGetSelectedUnitID_int_index__00a7fd9c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trGetWorldDifficulty_00a7fd84,&LAB_007c6250,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trGetWorldDifficulty_00a7fd84
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGetWorldDifficulty___00a7fd6c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetRelicType_00a7fd5c,&LAB_008ac500,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSetRelicType_00a7fd5c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetRelicType_relic_tech__00a7fd40);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnforbidProtounit_00a7fd2c,&LAB_008ac5a0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnforbidProtounit_00a7fd2c)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnforbidProtounit_player__prot_00a7fcd8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trForbidProtounit_00a7fcc4,&LAB_008ac660,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trForbidProtounit_00a7fcc4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trForbidProtounit_player__proton_00a7fc78);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetPauseOnAgeUpgrade_00a7fc60,&LAB_008ac720,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trSetPauseOnAgeUpgrade_00a7fc60);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetPauseOnAgeUpgrade___00a7fc44);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetPauseInObjectiveWindow_00a7fc28,&LAB_008ac740,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trSetPauseInObjectiveWindow_00a7fc28);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetPauseInObjectiveWindow___00a7fc08);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetCounterDisplay_00a7fbf4,FUN_008acd00,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trSetCounterDisplay_00a7fbf4)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Default_00a090f8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetCounterDisplay_text__00a7fbd8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trClearCounterDisplay_00a7fbc0,&LAB_008ace20,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trClearCounterDisplay_00a7fbc0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trClearCounterDisplay___00a7fba8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trPlayMovie_00a7fb9c,&LAB_008ace60,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trPlayMovie_00a7fb9c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_playlist_aom_00a2d31c);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trPlayMovie_<FileName>_____plays_00a7fb30);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trRevealEntireMap_00a7fb1c,&LAB_008ad0b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trRevealEntireMap_00a7fb1c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trRevealEntireMap____shows_whole_00a7fad0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitOnLush_00a7fac0,&LAB_008ad0d0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitOnLush_00a7fac0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitOnLush_lushval__player___c_00a7fa50);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trDamageUnitPercent_00a7fa3c,&LAB_008ad210,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trDamageUnitPercent_00a7fa3c)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x3f800000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trDamageUnitPercent_percent___do_00a7f9dc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trDamageUnit_00a7f9cc,&LAB_008ad2e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trDamageUnit_00a7f9cc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x3f800000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trDamageUnit_amt___does_a_specif_00a7f974);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trDamageUnitsInArea_00a7f960,&LAB_008ad3a0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trDamageUnitsInArea_00a7f960)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a10b78);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x41200000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x41200000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trDamageUnitsInArea_player__unit_00a7f8e0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trUnitChangeName_00a7f8cc,FUN_008ad6d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trUnitChangeName_00a7f8cc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a08c34);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trUnitChangeName_name___set_an_o_00a7f888);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetCivilizationNameOverride_00a7f868,&LAB_008ad880,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trSetCivilizationNameOverride_00a7f868);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a08c34);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetCivilizationNameOverride_pl_00a7f80c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trChatHistoryContains_00a7f7f4,FUN_008ad910,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trChatHistoryContains_00a7f7f4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trChatHistoryContains_text___ret_00a7f77c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trChatHistoryClear_00a7f768,&LAB_008ad9d0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trChatHistoryClear_00a7f768);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trChatHistoryClear__forces_the_c_00a7f730);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trGetStatValue_00a7f720,FUN_008ad9f0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trGetStatValue_00a7f720);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGetStatValue_player__stat____f_00a7f6e0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trEchoStatValue_00a7f6d0,&LAB_008adb60,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trEchoStatValue_00a7f6d0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trEchoStatValue_player__stat____f_00a7f680);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trSetDisableGPBlocking_00a7f668,&LAB_008adc20,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trSetDisableGPBlocking_00a7f668);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trSetDisableGPBlocking_val____tu_00a7f62c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trCheckGPActive_00a7f61c,&LAB_008adc40,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trCheckGPActive_00a7f61c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trCheckGPActive_power__player___r_00a7f5b4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trGetGPUsedTime_00a7f5a4,&LAB_008adce0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trGetGPUsedTime_00a7f5a4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGetGPUsedTime_power__player___r_00a7f544);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trShowImageDialog_00a7f530,FUN_008add90,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trShowImageDialog_00a7f530);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a57510);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trShowImageDialog_texture__subti_00a7f4d4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trShowChoiceDialog_00a7f4c0,FUN_008ade10,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trShowChoiceDialog_00a7f4c0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_maintext_00a7f4b4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_text1_00a7f4ac);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_text2_00a7f4a4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trShowChoiceDialog_maintext__cho_00a7f41c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trModifyProtounit_00a7f408,&LAB_008adf00,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trModifyProtounit_00a7f408);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trModifyProtounit_unit__player__f_00a7f3a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trOverlayText_00a7f398,FUN_008adfb0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trOverlayText_00a7f398);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_default_00a09744);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trOverlayText_message__time__x__y_00a7f318);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trQuestVarSet_00a7f308,FUN_008ae060,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trQuestVarSet_00a7f308);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7f304);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trQuestVarSet_varname__value____s_00a7f2b8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trQuestVarCopy_00a7f2a8,&LAB_008ae0b0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trQuestVarCopy_00a7f2a8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7f304);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7f2a4);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trQuestVarCopy_var1__var2____cop_00a7f250);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trQuestVarSetFromRand_00a7f238,&LAB_008ae140,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_trQuestVarSetFromRand_00a7f238);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7f304);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0x3f800000);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c030(1);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trQuestVarSetFromRand_varname__m_00a7f1c0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trQuestVarGet_00a7f1b0,FUN_008ae1f0,4);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trQuestVarGet_00a7f1b0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7f304);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trQuestVarGet_varname____retriev_00a7f150);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trQuestVarEcho_00a7f140,FUN_008ae230,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trQuestVarEcho_00a7f140);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(&DAT_00a7f304);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trQuestVarEcho_varname__value____00a7f0e0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_trGenerateLush_00a7f0d0,&LAB_008ae2e0,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_trGenerateLush_00a7f0d0);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_trGenerateLush__force_generation_00a7f088);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_vcStartOrUpdateWonderTimer_00a7f06c,&LAB_008ac400,1);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_vcStartOrUpdateWonderTimer_00a7f06c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c040(s_Default_00a090f8);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c020(0);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_vcStartOrUpdateWonderTimer_playe_00a7eff8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_vcGetGameplayMode_00a7efe4,&LAB_008ac4e0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_vcGetGameplayMode_00a7efe4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_vcGetGameplayMode____returns_the_00a7efa4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_vcCheckConquestVictory_00a7ef8c,&LAB_008ac760,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_vcCheckConquestVictory_00a7ef8c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_vcCheckConquestVictory____checks_00a7ef38);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_vcCheckSettlementVictory_00a7ef1c,FUN_008ac9a0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_vcCheckSettlementVictory_00a7ef1c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(10);
  if (cVar1 == '\0') {
    FUN_0059c390();
    FUN_0059dbc0();
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_vcCheckSettlementVictory____chec_00a7eeb8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  return 1;
}



