// Auto-decompiled by Ghidra 12.1.4 ARM64 | Program: aomxnocd.exe | Subsystem: godpowers_tech

/* ============================================================
 * Function: FUN_00426c70 @ 0x00426c70 (size=298)
 * Strings: -textbox | D:\rts3\agadfavor.cpp
 * ============================================================ */

void FUN_00426c70(void)

{
  undefined4 *puVar1;
  int *piVar2;
  int in_ECX;
  undefined1 *puVar3;
  char *pcVar4;
  undefined4 uVar5;
  int local_1c;
  undefined4 local_18;
  undefined1 local_10 [4];
  void *pvStack_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00969d38;
  pvStack_c = ExceptionList;
  ExceptionList = &pvStack_c;
  FUN_004d7450();
  FUN_004d2960();
  FUN_004fbd10();
  local_4 = 0;
  if (&local_1c != (int *)(in_ECX + 4)) {
    FUN_004f3260((int *)(in_ECX + 4));
  }
  FUN_004f3390(s__textbox_00a07478);
  if (*(int *)(in_ECX + 0x618) == DAT_00a9d068) {
    puVar3 = &DAT_00a9d314;
    if (local_1c != 0) {
      puVar3 = *(undefined1 **)(local_1c + 8);
    }
    uVar5 = 0x5b;
    pcVar4 = s_D__rts3_agadfavor_cpp_00a07460;
    puVar1 = (undefined4 *)FUN_004d7470(in_ECX);
    puVar1 = (undefined4 *)FUN_00634880(local_10,puVar3,*puVar1,pcVar4,uVar5);
    uVar5 = *puVar1;
    *(undefined4 *)(in_ECX + 0x618) = uVar5;
    local_18 = uVar5;
    piVar2 = (int *)FUN_00634850(uVar5);
    if (piVar2 != (int *)0x0) {
      FUN_004d58b0(uVar5);
      FUN_004d4710(*(int *)(in_ECX + 0x68) + 1);
      (**(code **)(*piVar2 + 0x58))(0x38);
      (**(code **)(*piVar2 + 0x58))(0x39);
      (**(code **)(*piVar2 + 0x6c))(&DAT_00a07520);
      (**(code **)(*piVar2 + 0x68))(in_ECX + 0x63c);
      (**(code **)(*piVar2 + 0x48))();
    }
  }
  local_4 = 0xffffffff;
  FUN_004f31b0();
  ExceptionList = pvStack_c;
  return;
}



/* ============================================================
 * Function: FUN_00427480 @ 0x00427480 (size=624)
 * Strings: favorDisplaySize1024 | %d %d | favorDisplayOffset1024 | favorTextSize1024 | favorTextOffset1024 | favorDisplay | favorMaxDisplay | favorTotalDisplay
 * ============================================================ */

void FUN_00427480(undefined4 param_1)

{
  char cVar1;
  wchar_t *pwVar2;
  undefined4 uVar3;
  wchar_t *pwVar4;
  undefined4 local_24;
  undefined4 local_20 [5];
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00969db8;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004d6020(param_1);
  FUN_004fbd10();
  local_4 = 0;
  cVar1 = FUN_005615f0(s_favorDisplaySize1024_00a07504,&param_1,0);
  if (cVar1 != '\0') {
    pwVar4 = u__d__d_00a074f8;
    pwVar2 = (wchar_t *)FUN_004fcc30(u__d__d_00a074f8,local_20,&local_24);
    swscanf(pwVar2,pwVar4);
    uVar3 = FUN_00500b60(0x400,local_20[0],local_24);
    local_4._0_1_ = 1;
    FUN_00427370(uVar3);
    local_4 = (uint)local_4._1_3_ << 8;
    FUN_00679b10();
  }
  cVar1 = FUN_005615f0(s_favorDisplayOffset1024_00a074e0,&param_1,0);
  if (cVar1 != '\0') {
    pwVar4 = u__d__d_00a074f8;
    pwVar2 = (wchar_t *)FUN_004fcc30(u__d__d_00a074f8,&local_24,local_20);
    swscanf(pwVar2,pwVar4);
    uVar3 = FUN_00500b60(0x400,local_24,local_20[0]);
    local_4._0_1_ = 2;
    FUN_004273a0(uVar3);
    local_4 = (uint)local_4._1_3_ << 8;
    FUN_00679b10();
  }
  cVar1 = FUN_005615f0(s_favorTextSize1024_00a074cc,&param_1,0);
  if (cVar1 != '\0') {
    pwVar4 = u__d__d_00a074f8;
    pwVar2 = (wchar_t *)FUN_004fcc30(u__d__d_00a074f8,&local_24,local_20);
    swscanf(pwVar2,pwVar4);
    uVar3 = FUN_00500b60(0x400,local_24,local_20[0]);
    local_4._0_1_ = 3;
    FUN_004273d0(uVar3);
    local_4 = (uint)local_4._1_3_ << 8;
    FUN_00679b10();
  }
  cVar1 = FUN_005615f0(s_favorTextOffset1024_00a074b8,&param_1,0);
  if (cVar1 != '\0') {
    pwVar4 = u__d__d_00a074f8;
    pwVar2 = (wchar_t *)FUN_004fcc30(u__d__d_00a074f8,&local_24,local_20);
    swscanf(pwVar2,pwVar4);
    uVar3 = FUN_00500b60(0x400,local_24,local_20[0]);
    local_4._0_1_ = 4;
    FUN_00427400(uVar3);
    local_4 = (uint)local_4._1_3_ << 8;
    FUN_00679b10();
  }
  cVar1 = FUN_005615f0(s_favorDisplay_00a074a8,&param_1,0);
  if (cVar1 != '\0') {
    uVar3 = FUN_004fcc40();
    FUN_004271a0(uVar3);
  }
  cVar1 = FUN_005615f0(s_favorMaxDisplay_00a07498,&param_1,0);
  if (cVar1 != '\0') {
    uVar3 = FUN_004fcc40();
    FUN_00427200(uVar3);
  }
  cVar1 = FUN_005615f0(s_favorTotalDisplay_00a07484,&param_1,0);
  if (cVar1 != '\0') {
    uVar3 = FUN_004fcc40();
    FUN_00427260(uVar3);
  }
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_00439120 @ 0x00439120 (size=1186)
 * Strings: PlayerDataDialog | PlayerDataColorDropdown%d | PlayerDataCivDropdown%d | PlayerDataControlDropdown%d | PlayerDataNameField%d | PlayerDataFoodField%d | PlayerDataWoodField%d | PlayerDataGoldField%d | PlayerDataFavorField%d | PlayerDataHideDropdown%d | PlayerDataAIButton%d | PlayerDataPopField%d
 * ============================================================ */

void FUN_00439120(void)

{
  undefined4 uVar1;
  bool bVar2;
  undefined4 *puVar3;
  int *piVar4;
  int iVar5;
  undefined1 *puVar6;
  int in_ECX;
  uint uVar7;
  int iVar8;
  int iStack_40;
  int local_3c;
  undefined1 auStack_38 [4];
  undefined1 auStack_34 [4];
  undefined1 auStack_30 [4];
  undefined1 auStack_2c [4];
  undefined1 auStack_28 [4];
  undefined1 auStack_24 [4];
  undefined1 auStack_20 [4];
  undefined1 auStack_1c [4];
  undefined1 auStack_18 [4];
  undefined1 auStack_14 [4];
  undefined1 auStack_10 [4];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0096adc3;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  puVar3 = (undefined4 *)FUN_004d9ec0(&local_3c,s_PlayerDataDialog_00a08968);
  uVar1 = *puVar3;
  *(undefined4 *)(in_ECX + 0x14c) = uVar1;
  piVar4 = (int *)FUN_00424750(uVar1);
  if (piVar4 == (int *)0x0) {
    ExceptionList = local_c;
    return;
  }
  FUN_004d58b0(uVar1);
  if (*(int *)(in_ECX + 0x28) < 0) {
    *(undefined4 *)(in_ECX + 0x28) = 1;
    iVar5 = *(int *)(in_ECX + 0x28);
    while (iVar5 < 0) {
      iVar5 = *(int *)(in_ECX + 0x28) << 1;
      *(int *)(in_ECX + 0x28) = iVar5;
    }
    iVar5 = *(int *)(in_ECX + 0x28);
    local_3c = FUN_00401080(iVar5 * 4);
    local_4 = 0;
    if (local_3c == 0) {
      iVar8 = 0;
    }
    else {
      iVar8 = local_3c;
      if (-1 < iVar5 + -1) {
        do {
          FUN_004d7450();
          iVar5 = iVar5 + -1;
          iVar8 = local_3c;
        } while (iVar5 != 0);
      }
    }
    local_4 = 0xffffffff;
    if (iVar8 == 0) goto LAB_0043922b;
    uVar7 = (0 < (int)*(uint *)(in_ECX + 0x24)) - 1 & *(uint *)(in_ECX + 0x24);
    if (*(int *)(in_ECX + 0x20) != 0) {
      iVar5 = 0;
      if (0 < (int)uVar7) {
        do {
          *(undefined4 *)(iVar8 + iVar5 * 4) = *(undefined4 *)(*(int *)(in_ECX + 0x20) + iVar5 * 4);
          iVar5 = iVar5 + 1;
        } while (iVar5 < (int)uVar7);
      }
      FUN_004010a0(*(undefined4 *)(in_ECX + 0x20));
    }
    *(int *)(in_ECX + 0x20) = iVar8;
  }
  *(undefined4 *)(in_ECX + 0x24) = 0;
LAB_0043922b:
  FUN_004db1a0(piVar4[3],*(undefined4 *)(in_ECX + 0xc));
  (**(code **)(*piVar4 + 0x4c))(0);
  FUN_004fbd10();
  local_4 = 1;
  iVar8 = 8;
  iVar5 = 1;
  do {
    FUN_004f3a10(&iStack_40,s_PlayerDataColorDropdown_d_00a0894c,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(&local_3c,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + -8 + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataCivDropdown_d_00a08934,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_38,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + -4 + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataControlDropdown_d_00a08918,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_34,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataNameField_d_00a08900,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_30,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 4 + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataFoodField_d_00a088e8,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_2c,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 8 + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataWoodField_d_00a088d0,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_28,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 0xc + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataGoldField_d_00a088b8,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_24,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 0x10 + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataFavorField_d_00a088a0,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_20,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 0x14 + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataHideDropdown_d_00a08884,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_1c,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 0x18 + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataAIButton_d_00a0886c,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_18,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 0x1c + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataPopField_d_00a08854,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_14,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 0x20 + iVar8) = *puVar3;
    FUN_004f3a10(&iStack_40,s_PlayerDataAIClear_d_00a08840,iVar5);
    if (iStack_40 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(iStack_40 + 8);
    }
    puVar3 = (undefined4 *)FUN_004d76a0(auStack_10,puVar6,1);
    *(undefined4 *)(*(int *)(in_ECX + 0x148) + 0x24 + iVar8) = *puVar3;
    iVar8 = iVar8 + 0x30;
    bVar2 = iVar5 < 0xc;
    iVar5 = iVar5 + 1;
  } while (bVar2);
  puVar3 = (undefined4 *)FUN_004d9ec0(auStack_10,s_PlayerDataCancelButton_00a08828);
  *(undefined4 *)(in_ECX + 0x150) = *puVar3;
  FUN_00439e80();
  local_4 = 0xffffffff;
  FUN_004f31b0();
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_004485d0 @ 0x004485d0 (size=759)
 * Strings: icons\icon resource food | icons\icon resource wood | icons\icon resource gold | icons\icon resource favor | <color=1, 0, 0> | </color> | , %s%.0f%s <icon="(32)(%s)"> | %s%.0f%s <icon="(32)(%s)"> | , %s%.0f%s %s | %s%.0f%s %s
 * ============================================================ */

void FUN_004485d0(undefined4 param_1,undefined4 param_2,char param_3,char param_4,char param_5)

{
  undefined4 uVar1;
  char cVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  float10 fVar6;
  double dVar7;
  wchar_t *pwVar8;
  float local_54;
  undefined4 local_50;
  undefined4 local_4c;
  undefined1 local_48 [4];
  undefined4 local_44;
  int *local_40;
  wchar_t *local_34;
  wchar_t *local_30;
  wchar_t *local_2c;
  wchar_t *local_28;
  void *local_24 [5];
  undefined1 *puStack_10;
  int local_c;
  
  local_c = 0xffffffff;
  puStack_10 = &LAB_0096bb38;
  local_24[4] = ExceptionList;
  iVar5 = 0;
  local_24[0] = (void *)0x2;
  local_24[1] = (void *)0x1;
  local_24[2] = (void *)0x0;
  local_24[3] = (void *)0x3;
  local_34 = u_icons_icon_resource_food_00a0ab2c;
  local_30 = u_icons_icon_resource_wood_00a0aaf8;
  local_2c = u_icons_icon_resource_gold_00a0aac4;
  local_28 = u_icons_icon_resource_favor_00a0aa90;
  iVar4 = 0;
  ExceptionList = local_24 + 4;
  FUN_004fbdb0();
  do {
    uVar1 = *(undefined4 *)((int)local_24 + iVar5);
    fVar6 = (float10)FUN_005a7240();
    if ((float10)0.0 < fVar6) {
      FUN_004fbd10();
      local_c = 0;
      FUN_004fbd10();
      local_c._0_1_ = 1;
      FUN_004fbf10();
      FUN_004fbf10();
      if (param_3 != '\0') {
        iVar3 = FUN_004e9a30();
        if (iVar3 != 0) {
          FUN_005a6bf0();
          local_c = CONCAT31(local_c._1_3_,2);
          fVar6 = (float10)FUN_005a7240();
          FUN_005a6dd0(uVar1,(float)fVar6);
          FUN_004e9a30();
          cVar2 = FUN_00552620();
          if (cVar2 == '\0') {
            FUN_004fbe10();
            FUN_004fbe10();
          }
          local_c._0_1_ = 1;
          thunk_FUN_005a75b0();
        }
      }
      FUN_004fbd10();
      local_c = CONCAT31(local_c._1_3_,3);
      fVar6 = (float10)FUN_005a7240();
      if (param_5 == '\0') {
        dVar7 = floor((double)fVar6);
      }
      else {
        dVar7 = ceil((double)fVar6);
      }
      local_54 = (float)dVar7;
      if (local_54 < 1.0) {
        local_54 = 1.0;
      }
      if (param_4 == '\0') {
        FUN_004fbd10();
        local_c._0_1_ = 4;
        (**(code **)(*local_40 + 0x140))();
        FUN_004fc090();
        if (iVar4 == 0) {
          pwVar8 = u__s__0f_s__s_00a0a9b4;
        }
        else {
          pwVar8 = u____s__0f_s__s_00a0a9cc;
        }
        FUN_004fc010(local_48,pwVar8,local_4c,(double)local_54,CONCAT44(local_44,local_50));
        local_c = CONCAT31(local_c._1_3_,3);
        thunk_FUN_004fd150();
      }
      else if (iVar4 == 0) {
        FUN_004fc010(local_48,u__s__0f_s_<icon__(32)(_s)_>_00a0a9e8,local_4c,(double)local_54,
                     local_50);
      }
      else {
        FUN_004fc010(local_48,u____s__0f_s_<icon__(32)(_s)_>_00a0aa20,local_4c,(double)local_54,
                     local_50);
      }
      iVar4 = iVar4 + 1;
      FUN_004fc2c0();
      local_c._0_1_ = 1;
      thunk_FUN_004fd150();
      local_c = (uint)local_c._1_3_ << 8;
      thunk_FUN_004fd150();
      local_c = 0xffffffff;
      thunk_FUN_004fd150();
    }
    iVar5 = iVar5 + 4;
  } while (iVar5 < 0x10);
  ExceptionList = local_24[4];
  return;
}



/* ============================================================
 * Function: FUN_00459fa0 @ 0x00459fa0 (size=1445)
 * Strings: data\uifaketechtree.xml | FakeTechTree-Rollover | FakeTechTree-CivHelp | %sfaketechtreecosts.xml | proto | costFactor | culture
 * ============================================================ */

void FUN_00459fa0(undefined4 param_1,undefined4 param_2,undefined *param_3,undefined1 param_4,
                 undefined4 param_5,undefined4 param_6,int param_7,undefined4 param_8,
                 undefined4 param_9,int param_10,int *param_11)

{
  char *pcVar1;
  char cVar2;
  int *piVar3;
  undefined4 *puVar4;
  int iVar5;
  undefined4 uVar6;
  undefined1 *puVar7;
  int iVar8;
  char *pcVar9;
  uint uVar10;
  int extraout_ECX;
  char *pcVar11;
  undefined *puVar12;
  int unaff_retaddr;
  int in_stack_00000138;
  void *in_stack_000029b4;
  void *local_c;
  undefined *local_8;
  int *local_4;
  
  local_4 = (int *)0xffffffff;
  local_8 = &DAT_0096c98f;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004ce350();
  if (*(int *)(DAT_00a9d244 + 0x144) == 0) {
    ExceptionList = in_stack_000029b4;
    return;
  }
  if (*(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x9330) == 0) {
    ExceptionList = in_stack_000029b4;
    return;
  }
  if (*(int *)(extraout_ECX + 0x218) == DAT_00a9d068) {
    piVar3 = (int *)FUN_004fad40(&local_4,s_data_uifaketechtree_xml_00a0cac4,DAT_00a9d068);
    iVar5 = *piVar3;
    *(int *)(extraout_ECX + 0x218) = iVar5;
    if (iVar5 == DAT_00a9d068) {
      ExceptionList = in_stack_000029b4;
      return;
    }
    puVar4 = (undefined4 *)FUN_004d9f60(&local_4,iVar5,s_FakeTechTree_Rollover_00a0caac);
    *(undefined4 *)(extraout_ECX + 0x21c) = *puVar4;
    puVar4 = (undefined4 *)
             FUN_004d9f60(&local_4,*(undefined4 *)(extraout_ECX + 0x218),
                          s_FakeTechTree_CivHelp_00a0ca94);
    uVar6 = *(undefined4 *)(extraout_ECX + 0x218);
    *(undefined4 *)(extraout_ECX + 0x248) = *puVar4;
    iVar5 = FUN_00424750(uVar6);
    if (iVar5 == 0) {
      ExceptionList = in_stack_000029b4;
      return;
    }
    FUN_004d58b0(uVar6);
    FUN_004d7d40(&LAB_00459d20);
  }
  FUN_0055ef80();
  FUN_004fbd10();
  uVar6 = FUN_004fcc40();
  FUN_004f3a10(&stack0x00000000,s__sfaketechtreecosts_xml_00a0ca7c,uVar6);
  if (unaff_retaddr == 0) {
    puVar7 = &DAT_00a9d314;
  }
  else {
    puVar7 = *(undefined1 **)(unaff_retaddr + 8);
  }
  cVar2 = FUN_0055f400(puVar7,0,1);
  if ((cVar2 != '\0') && (param_10 = in_stack_00000138, in_stack_00000138 != 0)) {
    local_4 = (int *)(in_stack_00000138 + 0x10);
    param_7 = 0;
    if (0 < *(int *)(in_stack_00000138 + 0x10)) {
      do {
        iVar5 = param_7;
        iVar8 = FUN_0055e060(param_7);
        if (iVar8 != 0) {
          FUN_005a6bf0();
          FUN_005a6fa0();
          param_6 = 0xffffffff;
          param_5 = 0xffffffff;
          cVar2 = FUN_0055df70(&DAT_00a0ca74,&local_c);
          if (cVar2 == '\0') {
            cVar2 = FUN_0055df70(s_proto_00a07070,&local_c);
            if (cVar2 == '\0') {
              thunk_FUN_005a75b0();
              goto LAB_0045a4f1;
            }
            uVar6 = FUN_004fcc40();
            param_3 = (undefined *)FUN_005828f0(uVar6);
            param_4 = 0;
            iVar5 = FUN_00505fe0(param_3);
            if (iVar5 != 0) {
              iVar5 = iVar5 + 0x84;
              goto LAB_0045a25a;
            }
          }
          else {
            iVar5 = FUN_004fcc40();
            if (iVar5 == 0) {
LAB_0045a1d2:
              param_3 = (undefined *)0xffffffff;
            }
            else {
              local_8 = (undefined *)0xffffffff;
              cVar2 = FUN_0041d330(iVar5,&local_8);
              param_3 = local_8;
              if (cVar2 == '\0') goto LAB_0045a1d2;
            }
            param_4 = 1;
            iVar5 = (int)param_3 * 0x50 +
                    *(int *)(*(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x9330) + 0x18);
            if (iVar5 != 0) {
              iVar5 = iVar5 + 0x14;
LAB_0045a25a:
              FUN_005a6c40(iVar5);
            }
          }
          param_9 = 0x3f800000;
          cVar2 = FUN_0055e020(s_costFactor_00a0ca68,&param_9);
          if (cVar2 != '\0') {
            FUN_005a6c60(param_9);
          }
          FUN_0045a570(iVar8,&param_1);
          cVar2 = FUN_0055df70(s_culture_00a0ca60,&local_c);
          if (cVar2 == '\0') {
            cVar2 = FUN_0055df70(&DAT_00a0ca5c,&local_c);
            if (cVar2 != '\0') {
              uVar6 = FUN_004fcc40();
              param_6 = FUN_00582f80(uVar6);
            }
          }
          else {
            iVar5 = *(int *)(DAT_00a9d244 + 0x144);
            pcVar9 = (char *)FUN_004fcc40();
            if (pcVar9 == (char *)0x0) {
              param_5 = 0xffffffff;
            }
            else {
              param_8 = 0xffffffff;
              iVar8 = 0;
              if (*pcVar9 != '\0') {
                pcVar11 = pcVar9;
                do {
                  if (0xff < iVar8) break;
                  cVar2 = *pcVar11;
                  if (('`' < cVar2) && (cVar2 < '{')) {
                    cVar2 = cVar2 + -0x20;
                  }
                  pcVar11[(int)(&stack0x00000030 + -(int)pcVar9)] = cVar2;
                  pcVar1 = pcVar11 + 1;
                  iVar8 = iVar8 + 1;
                  pcVar11 = pcVar11 + 1;
                } while (*pcVar1 != '\0');
              }
              uVar10 = (**(code **)(iVar5 + 0x5808))(&stack0x00000030,iVar8,0);
              cVar2 = FUN_0040e510(pcVar9,uVar10 & *(uint *)(iVar5 + 0x5804),&param_8);
              if (cVar2 == '\0') {
                param_5 = 0xffffffff;
              }
              else {
                param_5 = param_8;
              }
            }
          }
          local_8 = *(undefined **)(extraout_ECX + 0x254);
          iVar5 = *(int *)(extraout_ECX + 600);
          puVar12 = local_8 + 1;
          if (iVar5 < (int)puVar12) {
            if (*(char *)(extraout_ECX + 0x25d) == '\0') {
              if (iVar5 < (int)puVar12) {
                if (iVar5 < 1) {
                  *(undefined4 *)(extraout_ECX + 600) = 1;
                }
                iVar5 = *(int *)(extraout_ECX + 600);
                while (iVar5 < (int)puVar12) {
                  iVar5 = *(int *)(extraout_ECX + 600) * 2;
                  *(int *)(extraout_ECX + 600) = iVar5;
                }
                iVar5 = *(int *)(extraout_ECX + 600);
                param_11 = (int *)FUN_00401080(iVar5 * 0x18 + 4);
                if (param_11 == (int *)0x0) {
                  piVar3 = (int *)0x0;
                }
                else {
                  piVar3 = param_11 + 1;
                  *param_11 = iVar5;
                  FUN_004ce2ba(piVar3,0x18,iVar5,FUN_0045a550,thunk_FUN_005a75b0);
                }
                if (piVar3 == (int *)0x0) goto LAB_0045a4c9;
                puVar12 = *(undefined **)(extraout_ECX + 0x254);
                if ((int)(local_8 + 1) < (int)*(undefined **)(extraout_ECX + 0x254)) {
                  puVar12 = local_8 + 1;
                }
                if (*(int *)(extraout_ECX + 0x250) != 0) {
                  if (0 < (int)puVar12) {
                    iVar5 = 0;
                    do {
                      FUN_0045cc20(iVar5 + *(int *)(extraout_ECX + 0x250));
                      iVar5 = iVar5 + 0x18;
                      puVar12 = puVar12 + -1;
                    } while (puVar12 != (undefined *)0x0);
                  }
                  if (*(int *)(extraout_ECX + 0x250) != 0) {
                    FUN_0045cbc0(3);
                  }
                }
                *(int **)(extraout_ECX + 0x250) = piVar3;
              }
              goto LAB_0045a48c;
            }
          }
          else {
LAB_0045a48c:
            *(undefined **)(extraout_ECX + 0x254) = local_8 + 1;
            iVar5 = *(int *)(extraout_ECX + 0x250) + (int)local_8 * 0x18;
            FUN_005a6c40(&param_1);
            *(undefined **)(iVar5 + 8) = param_3;
            *(undefined1 *)(iVar5 + 0xc) = param_4;
            *(undefined4 *)(iVar5 + 0x10) = param_5;
            *(undefined4 *)(iVar5 + 0x14) = param_6;
          }
LAB_0045a4c9:
          thunk_FUN_005a75b0();
          iVar5 = param_7;
        }
LAB_0045a4f1:
        param_7 = iVar5 + 1;
      } while (param_7 < *local_4);
    }
  }
  FUN_004f31b0();
  FUN_0055f140();
  ExceptionList = in_stack_000029b4;
  return;
}



/* ============================================================
 * Function: FUN_0045a730 @ 0x0045a730 (size=2151)
 * Strings: FakeTechTree-%s | FakeTechTree | uiTechCivDetailHelp(%d, %d)
 * ============================================================ */

void FUN_0045a730(void)

{
  byte bVar1;
  char cVar2;
  undefined4 uVar3;
  undefined1 *puVar4;
  int iVar5;
  int iVar6;
  int *piVar7;
  int iVar8;
  int iVar9;
  int in_ECX;
  int *piVar10;
  char *_Str1;
  undefined4 uVar11;
  undefined4 uVar12;
  undefined1 auStack_88 [4];
  int local_84;
  int local_80;
  undefined1 auStack_7c [4];
  int local_78;
  int iStack_74;
  undefined1 auStack_70 [4];
  int iStack_6c;
  int iStack_68;
  int local_64;
  undefined1 local_60 [4];
  int local_5c;
  int iStack_58;
  int iStack_54;
  int *local_50;
  int iStack_4c;
  int iStack_48;
  undefined1 auStack_44 [8];
  undefined1 auStack_3c [8];
  undefined **local_34;
  int *local_30;
  int local_2c;
  int local_28;
  undefined1 local_24;
  undefined1 local_23;
  undefined **local_20;
  int local_1c;
  int local_18;
  undefined4 local_14;
  undefined1 local_10;
  undefined1 local_f;
  void *local_c;
  undefined1 *puStack_8;
  uint local_4;
  
  puStack_8 = &LAB_0096ca26;
  local_c = ExceptionList;
  local_30 = (int *)0x0;
  local_2c = 0;
  local_28 = 0;
  local_24 = 0;
  local_23 = 0;
  local_34 = &PTR_FUN_00997774;
  local_4 = 0;
  ExceptionList = &local_c;
  local_78 = in_ECX;
  FUN_00425280(0x12,0);
  local_84 = 0;
  do {
    iVar8 = local_84;
    local_50 = (int *)FUN_0058a060(local_84);
    FUN_004fbd10();
    local_4._0_1_ = 1;
    uVar3 = FUN_00583330(iVar8);
    FUN_004f3a10(&local_80,s_FakeTechTree__s_00a0cb38,uVar3);
    if (local_80 == 0) {
      puVar4 = &DAT_00a9d314;
    }
    else {
      puVar4 = *(undefined1 **)(local_80 + 8);
    }
    FUN_004d9f60(&local_5c,*(undefined4 *)(in_ECX + 0x218),puVar4);
    iVar6 = local_5c;
    *(int *)(*(int *)(in_ECX + 0x238) + iVar8 * 4) = local_5c;
    if ((local_5c == DAT_00a9d068) || (iVar5 = FUN_00424750(local_5c), iVar5 == 0)) {
      local_4 = (uint)local_4._1_3_ << 8;
      FUN_004f31b0();
    }
    else {
      FUN_004d58b0(iVar6);
      local_1c = 0;
      local_18 = 0;
      local_14 = 0;
      local_10 = 0;
      local_f = 0;
      local_20 = &PTR_FUN_009977e8;
      local_4 = CONCAT31(local_4._1_3_,2);
      FUN_004d5b20(&local_20);
      local_64 = 0;
      if (0 < local_18) {
        do {
          iVar8 = local_64;
          uVar3 = *(undefined4 *)(local_1c + local_64 * 4);
          iVar6 = FUN_00424750(uVar3);
          if (iVar6 != 0) {
            FUN_004d58b0(uVar3);
            if (*(int *)(iVar6 + 4) == 0) {
              _Str1 = &DAT_00a9d314;
            }
            else {
              _Str1 = *(char **)(*(int *)(iVar6 + 4) + 8);
            }
            iVar6 = strnicmp(_Str1,s_FakeTechTree_00a0cb28,0xc);
            if (iVar6 == 0) {
              uVar3 = *(undefined4 *)(local_1c + iVar8 * 4);
              piVar7 = (int *)FUN_0054cc10(uVar3);
              if ((piVar7 != (int *)0x0) && (FUN_004d58b0(uVar3), piVar7[0x53] != 0)) {
                (**(code **)(*piVar7 + 0x48))();
                FUN_004fbd10();
                local_4._0_1_ = 3;
                (**(code **)(*(int *)piVar7[0x53] + 0x20))();
                uVar3 = FUN_004fcc40();
                FUN_004fbf10(uVar3);
                iVar6 = FUN_004fcc40();
                if (iVar6 == 0) {
LAB_0045ab7f:
                  uVar3 = FUN_004fcc40();
                  iStack_48 = FUN_005828f0(uVar3);
                  if (iStack_48 == -1) {
                    cVar2 = FUN_004f2180();
                    if (cVar2 == '\0') {
                      (**(code **)(*piVar7 + 0x4c))(0);
                    }
                  }
                  else {
                    iVar6 = FUN_00505fe0(iStack_48);
                    if (iVar6 != 0) {
                      FUN_004fbd10();
                      local_4._0_1_ = 7;
                      iVar5 = FUN_00582e70(local_84);
                      if (iVar5 != 0) {
                        iStack_54 = *(int *)(iVar5 + 4);
                        FUN_005a6bf0();
                        iVar8 = 0;
                        bVar1 = 0;
                        local_4._0_1_ = 8;
                        if (0 < *(int *)(local_78 + 0x254)) {
                          iStack_6c = 0;
                          iVar5 = local_78;
                          do {
                            iVar9 = *(int *)(iVar5 + 0x250) + iStack_6c;
                            if ((((*(char *)(iVar9 + 0xc) == '\0') &&
                                 (*(int *)(iVar9 + 8) == *(int *)(iVar6 + 4))) &&
                                ((*(int *)(iVar9 + 0x14) == -1 ||
                                 (*(int *)(iVar9 + 0x14) == local_84)))) &&
                               ((*(int **)(iVar9 + 0x10) == (int *)0xffffffff ||
                                (*(int **)(iVar9 + 0x10) == local_50)))) {
                              FUN_005a6c40(iVar9);
                              bVar1 = 1;
                              iVar5 = local_78;
                            }
                            iVar8 = iVar8 + 1;
                            iStack_6c = iStack_6c + 0x18;
                          } while (iVar8 < *(int *)(iVar5 + 0x254));
                        }
                        iVar8 = *piVar7;
                        uVar12 = 0;
                        uVar11 = 0xffffffff;
                        uVar3 = FUN_005a84f0(iStack_54);
                        (**(code **)(iVar8 + 0xe4))(uVar3,uVar11,uVar12);
                        FUN_006a8460(auStack_88);
                        *(undefined4 *)(piVar7[0x53] + 0x74) = 0;
                        FUN_0045f540(auStack_7c,iVar6,iStack_54,0,1,0,
                                     -(uint)bVar1 & (uint)auStack_3c,1);
                        FUN_004fcf20(auStack_7c);
                        FUN_004fbd10();
                        local_4._0_1_ = 9;
                        FUN_004f3a10(&iStack_68,s_uiUnitDetailHelp__d___d__00a0caf0,iStack_48,
                                     local_84);
                        if (iStack_68 == 0) {
                          puVar4 = &DAT_00a9d314;
                        }
                        else {
                          puVar4 = *(undefined1 **)(iStack_68 + 8);
                        }
                        FUN_004fcf60(puVar4);
                        local_4._0_1_ = 8;
                        FUN_004f31b0();
                        local_4._0_1_ = 7;
                        thunk_FUN_005a75b0();
                        local_4._0_1_ = 3;
                        thunk_FUN_004fd150();
                        local_4 = CONCAT31(local_4._1_3_,2);
                        thunk_FUN_004fd150();
                        iVar8 = local_64;
                        goto LAB_0045adb9;
                      }
                      local_4._0_1_ = 3;
                      thunk_FUN_004fd150();
                    }
                  }
                }
                else {
                  iStack_6c = -1;
                  cVar2 = FUN_0041d330(iVar6,&iStack_6c);
                  iVar6 = iStack_6c;
                  if ((cVar2 == '\0') || (iStack_6c == -1)) goto LAB_0045ab7f;
                  piVar10 = (int *)(*(int *)(*(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x9330) + 4)
                                   + iStack_6c * 0x154);
                  if (piVar10 != (int *)0x0) {
                    if (*piVar10 != -1) {
                      (**(code **)(*piVar7 + 0xe4))(piVar10[3],0xffffffff,0);
                      FUN_006a8460(auStack_88);
                      *(undefined4 *)(piVar7[0x53] + 0x74) = 0;
                      FUN_004fbd10();
                      local_4._0_1_ = 4;
                      FUN_005a6bf0();
                      iStack_48 = *(int *)(local_78 + 0x254);
                      bVar1 = 0;
                      local_4._0_1_ = 5;
                      iStack_58 = 0;
                      if (0 < iStack_48) {
                        iStack_4c = *(int *)(local_78 + 0x250);
                        iStack_54 = 0;
                        do {
                          iVar8 = iStack_54 + iStack_4c;
                          if ((((*(char *)(iVar8 + 0xc) != '\0') &&
                               (*(int *)(iVar8 + 8) == *piVar10)) &&
                              ((*(int *)(iVar8 + 0x14) == -1 || (*(int *)(iVar8 + 0x14) == local_84)
                               ))) && ((*(int **)(iVar8 + 0x10) == (int *)0xffffffff ||
                                       (*(int **)(iVar8 + 0x10) == local_50)))) {
                            bVar1 = 1;
                            FUN_005a6c40(iVar8);
                            break;
                          }
                          iStack_58 = iStack_58 + 1;
                          iStack_54 = iStack_54 + 0x18;
                        } while (iStack_58 < iStack_48);
                      }
                      FUN_0045f310(auStack_70,
                                   iVar6 * 0x50 +
                                   *(int *)(*(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x9330) + 0x18
                                           ),0,-(uint)bVar1 & (uint)auStack_44,1);
                      FUN_004fcf20(auStack_70);
                      FUN_004fbd10();
                      local_4._0_1_ = 6;
                      FUN_004f3a10(&iStack_74,s_uiTechCivDetailHelp__d___d__00a0cb0c,iVar6,local_84)
                      ;
                      if (iStack_74 == 0) {
                        puVar4 = &DAT_00a9d314;
                      }
                      else {
                        puVar4 = *(undefined1 **)(iStack_74 + 8);
                      }
                      FUN_004fcf60(puVar4);
                      local_4._0_1_ = 5;
                      FUN_004f31b0();
                      local_4._0_1_ = 4;
                      thunk_FUN_005a75b0();
                      local_4._0_1_ = 3;
                      thunk_FUN_004fd150();
                      local_4 = CONCAT31(local_4._1_3_,2);
                      thunk_FUN_004fd150();
                      iVar8 = local_64;
                      goto LAB_0045adb9;
                    }
                    goto LAB_0045ab7f;
                  }
                }
                local_4 = CONCAT31(local_4._1_3_,2);
                thunk_FUN_004fd150();
              }
            }
          }
LAB_0045adb9:
          local_64 = iVar8 + 1;
        } while (local_64 < local_18);
        iVar8 = local_84;
        if (0 < local_18) {
          FUN_004fbd10();
          local_4._0_1_ = 10;
          uVar3 = FUN_00583350(local_84);
          FUN_004fc090(uVar3);
          iStack_4c = local_2c;
          iVar8 = local_2c + 1;
          iStack_48 = iVar8;
          piVar7 = local_30;
          if (local_28 < iVar8) {
            iVar6 = local_28;
            if (local_28 < 1) {
              local_28 = 1;
              iVar6 = local_28;
            }
            for (; iVar6 < iVar8; iVar6 = iVar6 * 2) {
            }
            local_28 = iVar6;
            local_50 = (int *)FUN_00401080(iVar6 * 4 + 4);
            local_4._0_1_ = 0xb;
            if (local_50 == (int *)0x0) {
              piVar7 = (int *)0x0;
            }
            else {
              piVar7 = local_50 + 1;
              *local_50 = iVar6;
              FUN_004ce2ba(piVar7,4,iVar6,FUN_004fbd10,thunk_FUN_004fd150);
            }
            local_4._0_1_ = 10;
            if (piVar7 != (int *)0x0) {
              iVar6 = local_2c;
              if (iVar8 < local_2c) {
                iVar6 = iVar8;
              }
              if (local_30 != (int *)0x0) {
                if (0 < iVar6) {
                  iVar5 = (int)local_30 - (int)piVar7;
                  piVar10 = piVar7;
                  do {
                    FUN_004fcf20(iVar5 + (int)piVar10);
                    piVar10 = piVar10 + 1;
                    iVar6 = iVar6 + -1;
                    iVar8 = iStack_48;
                  } while (iVar6 != 0);
                }
                piVar10 = local_30 + -1;
                FUN_004ce1c6(local_30,4,local_30[-1],thunk_FUN_004fd150);
                FUN_004010a0(piVar10);
              }
              goto LAB_0045aee4;
            }
          }
          else {
LAB_0045aee4:
            local_30 = piVar7;
            local_2c = iVar8;
            FUN_004fcf20(local_60);
          }
          local_4 = CONCAT31(local_4._1_3_,2);
          thunk_FUN_004fd150();
          iVar8 = local_84;
        }
      }
      local_20 = &PTR_FUN_009977e8;
      if (local_1c != 0) {
        FUN_004010a0(local_1c);
      }
      local_4 = local_4 & 0xffffff00;
      FUN_004f31b0();
      in_ECX = local_78;
    }
    local_84 = iVar8 + 1;
    if (0xb < local_84) {
      local_4 = 0xffffffff;
      if (local_30 != (int *)0x0) {
        piVar7 = local_30 + -1;
        FUN_004ce1c6(local_30,4,local_30[-1],thunk_FUN_004fd150);
        FUN_004010a0(piVar7);
      }
      ExceptionList = local_c;
      return;
    }
  } while( true );
}



/* ============================================================
 * Function: FUN_00470060 @ 0x00470060 (size=386)
 * Strings: icons\icon resource favor full | icons\icon resource favor
 * ============================================================ */

void FUN_00470060(void)

{
  uint uVar1;
  int iVar2;
  int iVar3;
  int iVar4;
  DWORD DVar5;
  int *piVar6;
  int in_ECX;
  float10 fVar7;
  char *pcVar8;
  undefined4 uVar9;
  
  iVar2 = FUN_004e9a30();
  if (iVar2 == 0) {
    return;
  }
  FUN_004e9a30();
  iVar2 = FUN_0055c140();
  FUN_004e9a30();
  iVar3 = FUN_0054fe80();
  iVar4 = FUN_004e9a30();
  if (0 < *(int *)(iVar4 + 0x3c)) {
    FUN_004e9a30();
    iVar4 = FUN_0054ff30();
    if (iVar4 < iVar2 + iVar3) {
      uVar9 = 1;
      goto LAB_004700cf;
    }
  }
  uVar9 = 0;
LAB_004700cf:
  FUN_00470250(uVar9);
  DVar5 = timeGetTime();
  iVar2 = 0;
  if (0 < *(int *)(in_ECX + 0x244)) {
    do {
      uVar9 = *(undefined4 *)(*(int *)(in_ECX + 0x254) + iVar2 * 4);
      piVar6 = (int *)FUN_005044a0(uVar9);
      if ((piVar6 != (int *)0x0) && (FUN_004d58b0(uVar9), piVar6 != (int *)0x0)) {
        uVar1 = *(uint *)(*(int *)(in_ECX + 0x240) + iVar2 * 4);
        if (uVar1 != 0) {
          if ((DVar5 < uVar1) && ((DVar5 & 0x200) == 0)) {
            (**(code **)(*piVar6 + 0x6c))(&DAT_00a0ffa8);
          }
          else {
            (**(code **)(*piVar6 + 0x6c))(&DAT_00a0ff98);
          }
        }
        if (((&DAT_00a0e5e4)[iVar2] == 3) && (iVar3 = FUN_004e9a30(), *(int *)(iVar3 + 0x28) == 0))
        {
          uVar9 = *(undefined4 *)(*(int *)(in_ECX + 0x268) + iVar2 * 4);
          iVar3 = FUN_00424750(uVar9);
          if (iVar3 != 0) {
            FUN_004d58b0(uVar9);
          }
          uVar9 = (&DAT_00a0e5e4)[iVar2];
          FUN_004e9a30();
          fVar7 = (float10)FUN_005a7240(uVar9);
          if (fVar7 <= (float10)100.0) {
            pcVar8 = s_icons_icon_resource_favor_009ff5a4;
          }
          else {
            pcVar8 = s_icons_icon_resource_favor_full_00a0fd54;
          }
          FUN_004d4d30(pcVar8);
        }
      }
      iVar2 = iVar2 + 1;
    } while (iVar2 < *(int *)(in_ECX + 0x244));
  }
  return;
}



/* ============================================================
 * Function: FUN_004702e0 @ 0x004702e0 (size=4395)
 * Strings: AgeUpgradeDialog-GodName-%d | AgeUpgradeDialog-GodText-%d | AgeUpgradeDialog-Portrait-%d | AgeUpgradeDialog-MythUnit-%d | AgeUpgradeDialog-MythName-%d | AgeUpgradeDialog-Power-%d | AgeUpgradeDialog-PowerName-%d
 * ============================================================ */

/* WARNING: Type propagation algorithm not settling */
/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

void FUN_004702e0(undefined ****param_1)

{
  byte bVar1;
  undefined ***pppuVar2;
  bool bVar3;
  undefined ***pppuVar4;
  undefined1 *puVar5;
  char cVar6;
  int iVar7;
  uint uVar8;
  undefined4 uVar9;
  undefined4 *puVar10;
  int *piVar11;
  int *piVar12;
  int *piVar13;
  undefined ***in_ECX;
  undefined ****extraout_ECX;
  undefined ****extraout_ECX_00;
  int unaff_EBX;
  int iVar14;
  undefined ****ppppuVar15;
  undefined ****ppppuVar16;
  int iVar17;
  undefined *****pppppuStack_104;
  undefined *****pppppuStack_100;
  undefined *****pppppuStack_fc;
  undefined ****local_f8;
  undefined ****local_e4;
  undefined ***local_e0;
  undefined1 *local_dc;
  undefined ****local_d8;
  int local_d4;
  undefined ****local_d0;
  int local_cc;
  undefined1 *local_c8;
  int local_c4;
  int local_c0;
  int aiStack_bc [3];
  undefined ****local_b0;
  int local_ac;
  int *local_a8 [2];
  int *local_a0;
  uint local_9c;
  int *local_98;
  undefined ***pppuStack_94;
  undefined ***local_90;
  undefined ****local_8c;
  undefined ****local_88;
  undefined4 local_84;
  undefined1 local_80;
  undefined1 local_7f;
  undefined ****local_7c;
  undefined ****local_78;
  int *local_74;
  undefined *local_70;
  undefined ****ppppuStack_6c;
  int iStack_68;
  undefined ****ppppuStack_64;
  int iStack_60;
  undefined ****ppppuStack_5c;
  int iStack_58;
  undefined ****ppppuStack_54;
  int iStack_50;
  undefined ****ppppuStack_4c;
  int iStack_48;
  undefined ****ppppuStack_44;
  int iStack_40;
  undefined ****ppppuStack_3c;
  int iStack_38;
  undefined ****ppppuStack_34;
  int iStack_30;
  int aiStack_2c [2];
  undefined1 uStack_24;
  int aiStack_1c [4];
  void *local_c;
  undefined1 *puStack_8;
  uint local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0096dbf9;
  local_c = ExceptionList;
  local_f8 = (undefined ****)0x470310;
  ExceptionList = &local_c;
  local_e0 = in_ECX;
  FUN_004f1060();
  iVar14 = 0;
  if (DAT_00a9d244[0x50] == (undefined ***)0x0) {
    ExceptionList = local_c;
    return;
  }
  local_f8 = (undefined ****)0x47032b;
  iVar7 = FUN_004ecbb0();
  if (iVar7 == 0) {
    ExceptionList = local_c;
    return;
  }
  pppuVar2 = DAT_00a9d244[0x50];
  local_f8 = (undefined ****)0x470344;
  FUN_004ecbb0();
  local_f8 = (undefined ****)0x47034b;
  uVar8 = FUN_00608040();
  if ((int)uVar8 < 0) {
    ExceptionList = local_c;
    return;
  }
  if ((int)pppuVar2[4] <= (int)(uVar8 & 0x3ffff)) {
    ExceptionList = local_c;
    return;
  }
  local_70 = pppuVar2[3][uVar8 & 0x3ffff];
  if (local_70 == (undefined *)0x0) {
    ExceptionList = local_c;
    return;
  }
  if (*(uint *)(local_70 + 4) != uVar8) {
    ExceptionList = local_c;
    return;
  }
  if (local_70 == (undefined *)0x0) {
    ExceptionList = local_c;
    return;
  }
  if (*(undefined ****)(*(int *)(local_70 + 0x18) + 4) != DAT_00a9d244[0xea]) {
    ExceptionList = local_c;
    return;
  }
  if (*(int *)(local_70 + 0x68) == 0) {
    ExceptionList = local_c;
    return;
  }
  local_f8 = (undefined ****)0x38;
  pppppuStack_fc = (undefined *****)0x4703b8;
  cVar6 = FUN_005a8840();
  if (cVar6 == '\0') {
    ExceptionList = local_c;
    return;
  }
  local_f8 = param_1;
  pppppuStack_fc = (undefined *****)0x4703d3;
  FUN_004e9a30();
  pppppuStack_fc = (undefined *****)0x4703da;
  iVar7 = FUN_00552c30();
  if (iVar7 == 0) {
    ExceptionList = local_c;
    return;
  }
  local_f8 = (undefined ****)(iVar7 + 0x14);
  pppppuStack_fc = (undefined *****)0x4703f3;
  FUN_004e9a30();
  pppppuStack_fc = (undefined *****)0x4703fa;
  cVar6 = FUN_00552620();
  if (cVar6 == '\0') {
    local_f8 = (undefined ****)0x470407;
    FUN_004fbd10();
    local_4 = 0;
    local_f8 = (undefined ****)0x470415;
    iVar14 = FUN_0063b1c0();
    local_f8 = *(undefined *****)(iVar14 + 0x3c);
    pppppuStack_fc = (undefined *****)0x470422;
    FUN_004fc090();
    local_f8 = &local_e0;
    pppppuStack_fc = (undefined *****)0x42a6;
    pppppuStack_100 = (undefined *****)0x470433;
    uVar9 = FUN_00471410();
    local_d0 = (undefined ****)&pppppuStack_104;
    FUN_005a6c10(uVar9);
    local_4 = local_4 & 0xffffff00;
    FUN_004e9a30();
    FUN_0055bcf0();
    local_4 = 0xffffffff;
    local_f8 = (undefined ****)0x470470;
    thunk_FUN_004fd150();
    ExceptionList = local_c;
    return;
  }
  if (*(int *)(DAT_00a9e5a0 + 0x50c4) == 0) {
    ExceptionList = local_c;
    return;
  }
  local_f8 = (undefined ****)in_ECX[0x9e];
  pppppuStack_fc = (undefined *****)0x470494;
  FUN_004da010();
  if ((DAT_00a9c014 & 1) == 0) {
    DAT_00a9c014 = DAT_00a9c014 | 1;
    iVar7 = 2;
    do {
      local_f8 = (undefined ****)0x4704b5;
      FUN_004d7450();
      iVar7 = iVar7 + -1;
    } while (iVar7 != 0);
    local_f8 = (undefined ****)&DAT_00471440;
    pppppuStack_fc = (undefined *****)0x4704c5;
    FUN_004ce1a7();
  }
  if ((DAT_00a9c014 & 2) == 0) {
    DAT_00a9c014 = DAT_00a9c014 | 2;
    iVar7 = 2;
    do {
      local_f8 = (undefined ****)0x4704e9;
      FUN_004d7450();
      iVar7 = iVar7 + -1;
    } while (iVar7 != 0);
    local_f8 = (undefined ****)&DAT_00471430;
    pppppuStack_fc = (undefined *****)0x4704f9;
    FUN_004ce1a7();
  }
  if ((DAT_00a9c014 & 4) == 0) {
    DAT_00a9c014 = DAT_00a9c014 | 4;
    iVar7 = 2;
    do {
      local_f8 = (undefined ****)0x47051d;
      FUN_004d7450();
      iVar7 = iVar7 + -1;
    } while (iVar7 != 0);
    local_f8 = (undefined ****)&DAT_00471420;
    pppppuStack_fc = (undefined *****)0x47052d;
    FUN_004ce1a7();
  }
  local_d4 = 0;
  ppppuVar15 = (undefined ****)0x1;
  puVar5 = local_dc;
  do {
    local_dc = puVar5;
    local_f8 = (undefined ****)0x470542;
    FUN_004fbd10();
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_GodName__d_00a0fecc;
    local_4 = 2;
    pppppuStack_104 = (undefined *****)0x47055d;
    local_f8 = ppppuVar15;
    FUN_004f3a10();
    pppuVar2 = local_e0;
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)local_e0[0x9e];
    pppppuStack_100 = &local_d0;
    pppppuStack_104 = (undefined *****)0x470594;
    puVar10 = (undefined4 *)FUN_004d9f10();
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_GodText__d_00a0feb0;
    *(undefined4 *)((int)&DAT_00a9c00c + iVar14) = *puVar10;
    pppppuStack_104 = (undefined *****)0x4705ac;
    local_f8 = ppppuVar15;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)pppuVar2[0x9e];
    pppppuStack_100 = (undefined *****)&local_74;
    pppppuStack_104 = (undefined *****)0x4705e2;
    puVar10 = (undefined4 *)FUN_004d9f10();
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_Portrait__d_00a0fe90;
    *(undefined4 *)((int)&DAT_00a9c004 + iVar14) = *puVar10;
    pppppuStack_104 = (undefined *****)0x4705fa;
    local_f8 = ppppuVar15;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)pppuVar2[0x9e];
    pppppuStack_100 = &local_7c;
    pppppuStack_104 = (undefined *****)0x470630;
    puVar10 = (undefined4 *)FUN_004d9f10();
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_MythUnit__d_00a0fe70;
    *(undefined4 *)((int)&DAT_00a9bffc + iVar14) = *puVar10;
    pppppuStack_104 = (undefined *****)0x470648;
    local_f8 = ppppuVar15;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)pppuVar2[0x9e];
    pppppuStack_100 = &local_78;
    pppppuStack_104 = (undefined *****)0x47067e;
    puVar10 = (undefined4 *)FUN_004d9f10();
    *(undefined4 *)((int)&DAT_00a9bff4 + iVar14) = *puVar10;
    local_f8 = (undefined ****)((int)ppppuVar15 + 2);
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_MythUnit__d_00a0fe70;
    pppppuStack_104 = (undefined *****)0x47069c;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)pppuVar2[0x9e];
    pppppuStack_100 = (undefined *****)&local_9c;
    pppppuStack_104 = (undefined *****)0x4706cf;
    puVar10 = (undefined4 *)FUN_004d9f10();
    *(undefined4 *)((int)&DAT_00a9bfec + iVar14) = *puVar10;
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_MythUnit__d_00a0fe70;
    pppppuStack_104 = (undefined *****)0x4706e7;
    local_f8 = ppppuVar15 + 1;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)pppuVar2[0x9e];
    pppppuStack_100 = (undefined *****)&local_c4;
    pppppuStack_104 = (undefined *****)0x47071a;
    puVar10 = (undefined4 *)FUN_004d9f10();
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_MythName__d_00a0fe50;
    *(undefined4 *)((int)&DAT_00a9bfe4 + iVar14) = *puVar10;
    pppppuStack_104 = (undefined *****)0x470732;
    local_f8 = ppppuVar15;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)&local_ac;
    pppppuStack_100 = (undefined *****)0x47075e;
    puVar10 = (undefined4 *)FUN_004d9ec0();
    *(undefined4 *)((int)&DAT_00a9bfdc + iVar14) = *puVar10;
    local_f8 = (undefined ****)((int)ppppuVar15 + 2);
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_MythName__d_00a0fe50;
    pppppuStack_104 = (undefined *****)0x470779;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = &local_d8;
    pppppuStack_100 = (undefined *****)0x4707a5;
    puVar10 = (undefined4 *)FUN_004d9ec0();
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_MythName__d_00a0fe50;
    *(undefined4 *)((int)&DAT_00a9bfd4 + iVar14) = *puVar10;
    pppppuStack_104 = (undefined *****)0x4707bd;
    local_f8 = ppppuVar15 + 1;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)&local_c0;
    pppppuStack_100 = (undefined *****)0x4707e9;
    puVar10 = (undefined4 *)FUN_004d9ec0();
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_Power__d_00a0fe34;
    *(undefined4 *)((int)&DAT_00a9bfcc + iVar14) = *puVar10;
    pppppuStack_104 = (undefined *****)0x470801;
    local_f8 = ppppuVar15;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)pppuVar2[0x9e];
    pppppuStack_100 = (undefined *****)local_a8;
    pppppuStack_104 = (undefined *****)0x470834;
    puVar10 = (undefined4 *)FUN_004d9f10();
    *(undefined4 *)((int)&DAT_00a9bfc4 + iVar14) = *puVar10;
    pppppuStack_100 = &local_e4;
    pppppuStack_fc = (undefined *****)s_AgeUpgradeDialog_PowerName__d_00a0fe14;
    pppppuStack_104 = (undefined *****)0x47084c;
    local_f8 = ppppuVar15;
    FUN_004f3a10();
    if (local_e4 == (undefined ****)0x0) {
      local_f8 = (undefined ****)&DAT_00a9d314;
    }
    else {
      local_f8 = (undefined ****)local_e4[2];
    }
    pppppuStack_fc = (undefined *****)local_e0[0x9e];
    pppppuStack_100 = (undefined *****)&local_a0;
    pppppuStack_104 = (undefined *****)0x470883;
    puVar10 = (undefined4 *)FUN_004d9f10();
    *(undefined4 *)((int)&DAT_00a9bfbc + iVar14) = *puVar10;
    iVar7 = local_d4;
    ppppuVar16 = (undefined ****)0x1;
    do {
      pppppuStack_104 = &local_e4;
      pppppuStack_100 = (undefined *****)s_AgeUpgradeDialog_MythTech__d__d_00a0fdf4;
      pppppuStack_fc = (undefined *****)ppppuVar15;
      local_f8 = ppppuVar16;
      FUN_004f3a10();
      if (local_e4 == (undefined ****)0x0) {
        local_f8 = (undefined ****)&DAT_00a9d314;
      }
      else {
        local_f8 = (undefined ****)local_e4[2];
      }
      pppppuStack_fc = (undefined *****)local_e0[0x9e];
      pppppuStack_100 = &local_b0;
      pppppuStack_104 = (undefined *****)0x4708dc;
      puVar10 = (undefined4 *)FUN_004d9f10();
      *(undefined4 *)(&DAT_00a9bf9c + iVar7) = *puVar10;
      pppppuStack_104 = &local_e4;
      pppppuStack_100 = (undefined *****)s_AgeUpgradeDialog_TechName__d__d_00a0fdd4;
      pppppuStack_fc = (undefined *****)ppppuVar15;
      local_f8 = ppppuVar16;
      FUN_004f3a10();
      if (local_e4 == (undefined ****)0x0) {
        local_f8 = (undefined ****)&DAT_00a9d314;
      }
      else {
        local_f8 = (undefined ****)local_e4[2];
      }
      pppppuStack_fc = (undefined *****)local_e0[0x9e];
      pppppuStack_100 = (undefined *****)&local_98;
      pppppuStack_104 = (undefined *****)0x47092c;
      puVar10 = (undefined4 *)FUN_004d9f10();
      *(undefined4 *)(&DAT_00a9bf7c + iVar7) = *puVar10;
      iVar7 = iVar7 + 4;
      bVar3 = (int)ppppuVar16 < 4;
      ppppuVar16 = (undefined ****)((int)ppppuVar16 + 1);
    } while (bVar3);
    local_4 = 0xffffffff;
    local_f8 = (undefined ****)0x470958;
    FUN_004f31b0();
    local_f8 = *(undefined *****)((int)&DAT_00a9c00c + iVar14);
    pppppuStack_fc = (undefined *****)0x470970;
    FUN_004da050();
    local_f8 = *(undefined *****)((int)&DAT_00a9c004 + iVar14);
    pppppuStack_fc = (undefined *****)0x470987;
    FUN_004da050();
    local_f8 = *(undefined *****)((int)&DAT_00a9bffc + iVar14);
    pppppuStack_fc = (undefined *****)0x47099e;
    FUN_004da050();
    pppppuStack_fc = *(undefined ******)((int)&DAT_00a9bff4 + iVar14);
    local_dc = (undefined1 *)&local_f8;
    pppppuStack_100 = (undefined *****)0x4709b1;
    FUN_004d7460();
    pppppuStack_fc = (undefined *****)0x4709bc;
    FUN_00406c70();
    pppppuStack_fc = (undefined *****)0x4709c3;
    FUN_004da050();
    pppppuStack_fc = *(undefined ******)((int)&DAT_00a9bfec + iVar14);
    pppppuStack_100 = (undefined *****)0x4709d6;
    local_dc = (undefined1 *)&local_f8;
    FUN_004d7460();
    pppppuStack_fc = (undefined *****)0x4709e1;
    FUN_00406c70();
    pppppuStack_fc = (undefined *****)0x4709e8;
    FUN_004da050();
    pppppuStack_fc = *(undefined ******)((int)&DAT_00a9bfe4 + iVar14);
    pppppuStack_100 = (undefined *****)0x4709fb;
    local_dc = (undefined1 *)&local_f8;
    FUN_004d7460();
    pppppuStack_fc = (undefined *****)0x470a06;
    FUN_00406c70();
    pppppuStack_fc = (undefined *****)0x470a0d;
    FUN_004da050();
    pppppuStack_fc = *(undefined ******)((int)&DAT_00a9bfdc + iVar14);
    pppppuStack_100 = (undefined *****)0x470a20;
    local_dc = (undefined1 *)&local_f8;
    FUN_004d7460();
    pppppuStack_fc = (undefined *****)0x470a2b;
    FUN_00406c70();
    pppppuStack_fc = (undefined *****)0x470a32;
    FUN_004da050();
    pppppuStack_fc = *(undefined ******)((int)&DAT_00a9bfd4 + iVar14);
    pppppuStack_100 = (undefined *****)0x470a45;
    local_dc = (undefined1 *)&local_f8;
    FUN_004d7460();
    pppppuStack_fc = (undefined *****)0x470a50;
    FUN_00406c70();
    pppppuStack_fc = (undefined *****)0x470a57;
    FUN_004da050();
    pppppuStack_fc = *(undefined ******)((int)&DAT_00a9bfcc + iVar14);
    pppppuStack_100 = (undefined *****)0x470a6a;
    local_dc = (undefined1 *)&local_f8;
    FUN_004d7460();
    pppppuStack_fc = (undefined *****)0x470a75;
    FUN_00406c70();
    pppppuStack_fc = (undefined *****)0x470a7c;
    FUN_004da050();
    pppppuStack_fc = *(undefined ******)((int)&DAT_00a9bfc4 + iVar14);
    pppppuStack_100 = (undefined *****)0x470a8f;
    local_dc = (undefined1 *)&local_f8;
    FUN_004d7460();
    pppppuStack_fc = (undefined *****)0x470a9a;
    FUN_00406c70();
    pppppuStack_fc = (undefined *****)0x470aa1;
    FUN_004da050();
    pppppuStack_fc = *(undefined ******)((int)&DAT_00a9bfbc + iVar14);
    pppppuStack_100 = (undefined *****)0x470ab4;
    local_dc = (undefined1 *)&local_f8;
    FUN_004d7460();
    pppppuStack_fc = (undefined *****)0x470abf;
    FUN_00406c70();
    pppppuStack_fc = (undefined *****)0x470ac6;
    FUN_004da050();
    local_dc = (undefined1 *)0x4;
    iVar17 = local_d4;
    do {
      pppppuStack_fc = *(undefined ******)(&DAT_00a9bf9c + iVar17);
      local_c8 = (undefined1 *)&local_f8;
      pppppuStack_100 = (undefined *****)0x470ae5;
      FUN_004d7460();
      pppppuStack_fc = (undefined *****)0x470af0;
      FUN_00406c70();
      pppppuStack_fc = (undefined *****)0x470af7;
      FUN_004da050();
      pppppuStack_fc = *(undefined ******)(&DAT_00a9bf7c + iVar17);
      pppppuStack_100 = (undefined *****)0x470b0a;
      local_c8 = (undefined1 *)&local_f8;
      FUN_004d7460();
      pppppuStack_fc = (undefined *****)0x470b15;
      FUN_00406c70();
      pppppuStack_fc = (undefined *****)0x470b1c;
      FUN_004da050();
      iVar17 = iVar17 + 4;
      local_dc = (undefined1 *)((int)local_dc + -1);
    } while (local_dc != (undefined1 *)0x0);
    iVar14 = iVar14 + 4;
    bVar3 = (int)ppppuVar15 < 2;
    ppppuVar15 = (undefined ****)((int)ppppuVar15 + 1);
    puVar5 = (undefined1 *)0;
    local_d4 = iVar7;
  } while (bVar3);
  pppppuStack_fc = (undefined *****)local_e0[0x9e];
  local_f8 = (undefined ****)s_AgeUpgradeDialog_InstructionText_00a0fdb0;
  pppppuStack_100 = &local_d0;
  pppppuStack_104 = (undefined *****)0x470b64;
  puVar10 = (undefined4 *)FUN_004d9f10();
  ppppuVar16 = DAT_00a9d244;
  _DAT_00a9bf78 = *puVar10;
  local_8c = (undefined ****)0x0;
  local_88 = (undefined ****)0x0;
  local_84 = 0;
  local_80 = 0;
  local_7f = 0;
  local_90 = (undefined ***)&PTR_FUN_009999a8;
  local_f8 = DAT_00a9d244;
  ppppuVar15 = DAT_00a9d244 + 0x386;
  local_4 = 3;
  pppppuStack_100 = (undefined *****)0x470bb1;
  pppppuStack_fc = (undefined *****)_DAT_00a9bf78;
  local_e4 = ppppuVar15;
  local_d0 = (undefined ****)&local_f8;
  FUN_004d7460();
  pppppuStack_fc = (undefined *****)0x470bba;
  iVar14 = FUN_004729d0();
  piVar11 = *(int **)(iVar14 + 4);
  if (local_cc != 0) {
    local_f8 = local_d0;
    pppppuStack_fc = (undefined *****)0x470bcd;
    FUN_004d58b0();
  }
  if (piVar11 == (int *)0x0) goto LAB_00470c36;
  local_f8 = (undefined ****)0x470bdd;
  FUN_004fbd10();
  local_4 = CONCAT31(local_4._1_3_,4);
  local_f8 = (undefined ****)0x470bf0;
  iVar14 = FUN_004e9a30();
  iVar14 = *(int *)(iVar14 + 0x30);
  if (iVar14 == 0) {
    local_f8 = (undefined ****)0x4ede;
LAB_00470c10:
    pppppuStack_fc = (undefined *****)0x470c19;
    FUN_004fc090();
  }
  else {
    if (iVar14 == 1) {
      local_f8 = (undefined ****)0x4edf;
      goto LAB_00470c10;
    }
    if (iVar14 == 2) {
      local_f8 = (undefined ****)0x4ee0;
      goto LAB_00470c10;
    }
  }
  local_f8 = &local_e0;
  pppppuStack_fc = (undefined *****)0x470c25;
  (**(code **)(*piVar11 + 0x68))();
  local_4 = CONCAT31(local_4._1_3_,3);
  local_f8 = (undefined ****)0x470c36;
  thunk_FUN_004fd150();
LAB_00470c36:
  local_c4 = 0;
  if (0 < (int)ppppuVar16[0x388]) {
    local_ac = 0;
    local_dc = (undefined1 *)0x0;
    local_e0 = (undefined ***)0x0;
    local_c8 = (undefined1 *)0x0;
    do {
      puVar5 = local_c8;
      pppuVar4 = local_e0;
      pppuVar2 = ppppuVar15[1];
      if ((*(int *)((int)local_dc + (int)pppuVar2) != -1) &&
         (*(int *)((int)local_dc + 0xc + (int)pppuVar2) != -1)) {
        local_f8 = *(undefined *****)((int)local_dc + (int)pppuVar2);
        pppppuStack_fc = (undefined *****)0x470c8e;
        FUN_004e9a30();
        pppppuStack_fc = (undefined *****)0x470c95;
        local_9c = FUN_00552c30();
        local_f8 = (undefined ****)0x470ca0;
        cVar6 = FUN_00639b60();
        if ((cVar6 != '\0') && ((local_c0 = 0, -1 < (int)pppuVar4 && ((int)pppuVar4 < 0x11)))) {
          ppppuVar15 = *(undefined *****)(puVar5 + 0xa9c00c);
          pppppuStack_fc = (undefined *****)0x470cc9;
          local_f8 = ppppuVar15;
          piVar11 = (int *)FUN_00424750();
          if (piVar11 != (int *)0x0) {
            pppppuStack_fc = (undefined *****)0x470cd8;
            local_f8 = ppppuVar15;
            FUN_004d58b0();
          }
          ppppuVar15 = *(undefined *****)(puVar5 + 0xa9c004);
          pppppuStack_fc = (undefined *****)0x470ce7;
          local_f8 = ppppuVar15;
          piVar12 = (int *)FUN_00424750();
          if (piVar12 != (int *)0x0) {
            pppppuStack_fc = (undefined *****)0x470cf6;
            local_f8 = ppppuVar15;
            FUN_004d58b0();
          }
          local_f8 = *(undefined *****)(puVar5 + 0xa9bffc);
          pppppuStack_fc = (undefined *****)0x470d09;
          local_d8 = local_f8;
          piVar13 = (int *)FUN_0054cc10();
          if (piVar13 != (int *)0x0) {
            local_f8 = local_d8;
            pppppuStack_fc = (undefined *****)0x470d1c;
            FUN_004d58b0();
          }
          pppppuStack_fc = *(undefined ******)(puVar5 + 0xa9bff4);
          local_d0 = (undefined ****)&local_f8;
          pppppuStack_100 = (undefined *****)0x470d32;
          FUN_004d7460();
          pppppuStack_fc = (undefined *****)0x470d3e;
          iVar14 = FUN_004729b0();
          local_a0 = *(int **)(iVar14 + 4);
          if (iStack_48 != 0) {
            local_f8 = ppppuStack_4c;
            pppppuStack_fc = (undefined *****)0x470d5d;
            FUN_004d58b0();
          }
          pppppuStack_fc = *(undefined ******)(puVar5 + 0xa9bfec);
          local_d0 = (undefined ****)&local_f8;
          pppppuStack_100 = (undefined *****)0x470d73;
          FUN_004d7460();
          pppppuStack_fc = (undefined *****)0x470d7f;
          iVar14 = FUN_004729b0();
          local_a8[0] = *(int **)(iVar14 + 4);
          if (iStack_38 != 0) {
            local_f8 = ppppuStack_3c;
            pppppuStack_fc = (undefined *****)0x470d9e;
            FUN_004d58b0();
          }
          pppppuStack_fc = *(undefined ******)(puVar5 + 0xa9bfe4);
          local_d0 = (undefined ****)&local_f8;
          pppppuStack_100 = (undefined *****)0x470db4;
          FUN_004d7460();
          pppppuStack_fc = (undefined *****)0x470dc0;
          iVar14 = FUN_004729b0();
          local_74 = *(int **)(iVar14 + 4);
          if (iStack_58 != 0) {
            local_f8 = ppppuStack_5c;
            pppppuStack_fc = (undefined *****)0x470de2;
            FUN_004d58b0();
          }
          pppppuStack_fc = *(undefined ******)(puVar5 + 0xa9bfdc);
          local_d0 = (undefined ****)&local_f8;
          pppppuStack_100 = (undefined *****)0x470df8;
          FUN_004d7460();
          pppppuStack_fc = (undefined *****)0x470e04;
          iVar14 = FUN_004729b0();
          local_78 = *(undefined *****)(iVar14 + 4);
          if (iStack_30 != 0) {
            local_f8 = ppppuStack_34;
            pppppuStack_fc = (undefined *****)0x470e23;
            FUN_004d58b0();
          }
          pppppuStack_fc = *(undefined ******)(puVar5 + 0xa9bfd4);
          local_d0 = (undefined ****)&local_f8;
          pppppuStack_100 = (undefined *****)0x470e39;
          FUN_004d7460();
          pppppuStack_fc = (undefined *****)0x470e45;
          iVar14 = FUN_004729b0();
          local_7c = *(undefined *****)(iVar14 + 4);
          if (iStack_68 != 0) {
            local_f8 = ppppuStack_6c;
            pppppuStack_fc = (undefined *****)0x470e64;
            FUN_004d58b0();
          }
          pppppuStack_fc = *(undefined ******)(puVar5 + 0xa9bfcc);
          local_d0 = (undefined ****)&local_f8;
          pppppuStack_100 = (undefined *****)0x470e7a;
          FUN_004d7460();
          pppppuStack_fc = (undefined *****)0x470e86;
          iVar14 = FUN_004729b0();
          local_d0 = *(undefined *****)(iVar14 + 4);
          if (iStack_40 != 0) {
            local_f8 = ppppuStack_44;
            pppppuStack_fc = (undefined *****)0x470ea5;
            FUN_004d58b0();
          }
          pppppuStack_fc = *(undefined ******)(puVar5 + 0xa9bfc4);
          local_d8 = (undefined ****)&local_f8;
          pppppuStack_100 = (undefined *****)0x470ebb;
          FUN_004d7460();
          pppppuStack_fc = (undefined *****)0x470ec7;
          iVar14 = FUN_004729b0();
          local_98 = *(int **)(iVar14 + 4);
          if (iStack_60 != 0) {
            local_f8 = ppppuStack_64;
            pppppuStack_fc = (undefined *****)0x470ee6;
            FUN_004d58b0();
          }
          pppppuStack_fc = *(undefined ******)(puVar5 + 0xa9bfbc);
          local_d8 = (undefined ****)&local_f8;
          pppppuStack_100 = (undefined *****)0x470efc;
          FUN_004d7460();
          pppppuStack_fc = (undefined *****)0x470f08;
          iVar14 = FUN_004729b0();
          local_b0 = *(undefined *****)(iVar14 + 4);
          if (iStack_50 != 0) {
            local_f8 = ppppuStack_54;
            pppppuStack_fc = (undefined *****)0x470f27;
            FUN_004d58b0();
          }
          iVar14 = 0;
          do {
            pppppuStack_fc = *(undefined ******)(&DAT_00a9bf9c + iVar14 + (int)local_e0);
            local_d8 = (undefined ****)&local_f8;
            pppppuStack_100 = (undefined *****)0x470f44;
            FUN_004d7460();
            pppppuStack_fc = (undefined *****)0x470f49;
            iVar7 = FUN_00424750();
            *(int *)((int)aiStack_2c + iVar14) = iVar7;
            if (iVar7 == 0) {
LAB_00470f82:
              piVar11 = (int *)0x0;
            }
            else {
              pppppuStack_fc = *(undefined ******)(&DAT_00a9bf7c + iVar14 + (int)local_e0);
              local_d8 = (undefined ****)&local_f8;
              pppppuStack_100 = (undefined *****)0x470f6f;
              FUN_004d7460();
              pppppuStack_fc = (undefined *****)0x470f74;
              iVar7 = FUN_00424750();
              *(int *)((int)aiStack_1c + iVar14) = iVar7;
              if (iVar7 == 0) goto LAB_00470f82;
            }
            iVar14 = iVar14 + 4;
          } while (iVar14 < 0x10);
          if ((((piVar11 != (int *)0x0) && (piVar13 != (int *)0x0)) && (local_a0 != (int *)0x0)) &&
             (((local_a8[0] != (int *)0x0 && (local_98 != (int *)0x0)) &&
              (local_b0 != (undefined ****)0x0)))) {
            local_f8 = (undefined ****)0x470fd5;
            FUN_004fbd10();
            puVar5 = local_dc;
            local_f8 = *(undefined *****)((int)local_dc + 4 + (int)local_e4[1]);
            local_4 = CONCAT31(local_4._1_3_,5);
            pppppuStack_fc = (undefined *****)0x470ff6;
            FUN_004fc090();
            local_f8 = &pppuStack_94;
            pppppuStack_fc = (undefined *****)0x471003;
            (**(code **)(*piVar11 + 0x68))();
            pppppuStack_fc = (undefined *****)0x47100b;
            (**(code **)(*piVar11 + 0x48))();
            pppppuStack_fc = (undefined *****)0x471014;
            FUN_004fbd10();
            puStack_8._0_1_ = 6;
            pppppuStack_fc = (undefined *****)0x471025;
            FUN_004fbd10();
            pppppuStack_fc = *(undefined ******)(local_74[6] + 4);
            pppppuStack_100 = (undefined *****)local_74[1];
            pppppuStack_104 = *(undefined ******)((int)puVar5 + *(int *)(unaff_EBX + 4));
            puStack_8 = (undefined1 *)CONCAT31(puStack_8._1_3_,7);
            FUN_004f3a10(aiStack_bc,s_researchByID__d___d___d__gadgetU_00a0fd74);
            if (aiStack_bc[0] == 0) {
              pppppuStack_fc = (undefined *****)&DAT_00a9d314;
            }
            else {
              pppppuStack_fc = *(undefined ******)(aiStack_bc[0] + 8);
            }
            pppppuStack_100 = (undefined *****)0x47107a;
            FUN_004fcf60();
            iVar14 = *(int *)((int)puVar5 + 8 + *(int *)(unaff_EBX + 4));
            if (iVar14 == 0) {
              pppppuStack_104 = (undefined *****)&DAT_00a9d314;
            }
            else {
              pppppuStack_104 = *(undefined ******)(iVar14 + 8);
            }
            pppppuStack_fc = (undefined *****)0x0;
            pppppuStack_100 = (undefined *****)0xffffffff;
            (**(code **)(*piVar13 + 0xe8))();
            (**(code **)(*piVar13 + 0xc0))(0,0,0x3f266666,0x3f800000);
            FUN_004fbd10();
            uStack_24 = 8;
            FUN_004fbe10(u__s___s_00a06d30,0xffffffff,0);
            FUN_004fbd10();
            uStack_24 = 9;
            iVar14 = FUN_0063b1c0();
            FUN_004fc090(*(undefined4 *)(iVar14 + 0x10));
            FUN_004fbd10();
            uStack_24 = 10;
            iVar14 = FUN_0063b1c0();
            FUN_004fc090(*(undefined4 *)(iVar14 + 0x3c));
            uVar9 = FUN_004fcc30();
            FUN_004fc010(&stack0xffffff0c,uVar9,local_dc,local_d4);
            FUN_004fcf20(&stack0xffffff0c);
            (**(code **)(*piVar13 + 0x48))();
            (**(code **)(*piVar12 + 0x68))(&stack0xffffff0c);
            (**(code **)(*piVar12 + 0x48))();
            pppppuStack_fc = *(undefined ******)((int)puVar5 + (int)local_e4[1]);
            local_f8 = &local_90;
            pppppuStack_100 = (undefined *****)0x471190;
            cVar6 = FUN_00580270();
            local_f8 = extraout_ECX;
            if (cVar6 != '\0') {
              iVar14 = 0;
              piVar11 = (int *)0x0;
              ppppuVar15 = (undefined ****)0x0;
              local_d8 = (undefined ****)0x0;
              local_f8 = extraout_ECX;
              if (0 < (int)local_88) {
                iVar7 = 0;
                do {
                  iVar17 = *(int *)((int)local_8c + iVar7);
                  ppppuVar16 = local_b0;
                  piVar12 = local_98;
                  if (iVar17 == 0) {
LAB_00471262:
                    if (piVar12 != (int *)0x0) {
                      local_f8 = *(undefined *****)((int)local_8c + iVar7 + 4);
                      pppppuStack_fc = (undefined *****)0x471276;
                      FUN_004d4d80();
                      local_f8 = (undefined ****)((int)local_8c + iVar7 + 0xc);
                      pppppuStack_fc = (undefined *****)0x471287;
                      FUN_004fcf20();
                      local_f8 = (undefined ****)0x47128e;
                      (**(code **)(*piVar12 + 0x48))();
                    }
                    ppppuVar15 = ppppuVar16;
                    piVar11 = piVar12;
                    if (ppppuVar16 != (undefined ****)0x0) {
                      local_f8 = (undefined ****)((int)local_8c + iVar7 + 8);
                      pppppuStack_fc = (undefined *****)0x4712a2;
                      (*(code *)(*ppppuVar16)[0x1a])();
                      pppppuStack_fc = (undefined *****)((int)local_90 + iVar7 + 0xc);
                      pppppuStack_100 = (undefined *****)0x4712b3;
                      FUN_004fcf20();
                      pppppuStack_fc = (undefined *****)0x4712ba;
                      (*(code *)(*ppppuVar16)[0x12])();
                    }
                  }
                  else {
                    if (iVar17 != 1) {
                      ppppuVar16 = ppppuVar15;
                      piVar12 = piVar11;
                      if ((iVar17 == 2) && (iVar14 < 0x10)) {
                        piVar12 = *(int **)((int)aiStack_2c + iVar14);
                        ppppuVar16 = *(undefined *****)((int)aiStack_1c + iVar14);
                        iVar14 = iVar14 + 4;
                      }
                      goto LAB_00471262;
                    }
                    local_f8 = *(undefined *****)((int)local_8c + iVar7 + 0x10);
                    pppppuStack_fc = (undefined *****)0x4711e3;
                    iVar17 = FUN_00505fe0();
                    if (((iVar17 == 0) || (*(uint *)(iVar17 + 0x68) < 0x9d)) ||
                       (bVar1 = *(byte *)(*(int *)(iVar17 + 100) + 0x13), local_9c = bVar1 & 0x10,
                       (bVar1 & 0x10) == 0)) {
                      if (local_c0 == 0) {
                        local_c0 = 1;
                        ppppuVar16 = local_78;
                        piVar12 = local_a0;
                      }
                      else if (local_c0 == 1) {
                        local_c0 = 2;
                        ppppuVar16 = local_7c;
                        piVar12 = local_a8[0];
                      }
                      else {
                        if (local_c0 == 2) {
                          ppppuVar15 = local_d0;
                          piVar11 = local_74;
                        }
                        local_c0 = local_c0 + 1;
                        ppppuVar16 = ppppuVar15;
                        piVar12 = piVar11;
                      }
                      goto LAB_00471262;
                    }
                  }
                  local_d8 = (undefined ****)((int)local_d8 + 1);
                  iVar7 = iVar7 + 0x14;
                  local_f8 = local_88;
                } while ((int)local_d8 < (int)local_88);
              }
            }
            iVar7 = 4;
            iVar14 = local_ac;
            do {
              pppppuStack_fc = *(undefined ******)(&DAT_00a9bf9c + iVar14);
              local_d0 = (undefined ****)&local_f8;
              pppppuStack_100 = (undefined *****)0x4712ee;
              FUN_004d7460();
              pppppuStack_fc = (undefined *****)0x4712f3;
              FUN_004d58b0();
              pppppuStack_fc = *(undefined ******)(&DAT_00a9bf7c + iVar14);
              pppppuStack_100 = (undefined *****)0x471305;
              local_d0 = (undefined ****)&local_f8;
              FUN_004d7460();
              pppppuStack_fc = (undefined *****)0x47130a;
              FUN_004d58b0();
              iVar14 = iVar14 + 4;
              iVar7 = iVar7 + -1;
              local_f8 = extraout_ECX_00;
            } while (iVar7 != 0);
            local_c8 = local_c8 + 4;
            local_e0 = local_e0 + 4;
            local_4._0_1_ = 9;
            local_f8 = (undefined ****)0x47133e;
            local_ac = iVar14;
            thunk_FUN_004fd150();
            local_4._0_1_ = 8;
            local_f8 = (undefined ****)0x47134f;
            thunk_FUN_004fd150();
            local_4._0_1_ = 7;
            local_f8 = (undefined ****)0x471360;
            thunk_FUN_004fd150();
            local_4._0_1_ = 6;
            local_f8 = (undefined ****)0x471371;
            thunk_FUN_004fd150();
            local_4._0_1_ = 5;
            local_f8 = (undefined ****)0x471382;
            FUN_004f31b0();
            local_4 = CONCAT31(local_4._1_3_,3);
            local_f8 = (undefined ****)0x471393;
            thunk_FUN_004fd150();
          }
        }
      }
      local_c4 = local_c4 + 1;
      local_dc = (undefined1 *)((int)local_dc + 0x18);
      ppppuVar15 = local_e4;
    } while (local_c4 < (int)local_e4[2]);
  }
  local_4 = 0xffffffff;
  local_90 = (undefined ***)&PTR_FUN_009999a8;
  if (local_8c != (undefined ****)0x0) {
    pppppuStack_fc = (undefined *****)local_8c[-1];
    ppppuVar15 = local_8c + -1;
    local_f8 = (undefined ****)FUN_0045f2c0;
    pppppuStack_100 = (undefined *****)0x14;
    pppppuStack_104 = (undefined *****)local_8c;
    FUN_004ce1c6();
    pppppuStack_fc = (undefined *****)0x4713ed;
    local_f8 = ppppuVar15;
    FUN_004010a0();
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_004ef160 @ 0x004ef160 (size=623)
 * Strings: %stechtreex.xml
 * ============================================================ */

undefined4 * FUN_004ef160(char *param_1)

{
  int iVar1;
  char cVar2;
  undefined4 *puVar3;
  undefined4 uVar4;
  int *piVar5;
  uint uVar6;
  uint uVar7;
  char *pcVar8;
  char *pcVar9;
  undefined4 *local_118;
  int local_114;
  char local_110 [260];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00974db0;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  puVar3 = (undefined4 *)FUN_00401080();
  local_118 = puVar3;
  if (puVar3 == (undefined4 *)0x0) {
    puVar3 = (undefined4 *)0x0;
  }
  else {
    puVar3[1] = 0;
    puVar3[2] = 0;
    puVar3[3] = 0;
    *(undefined1 *)(puVar3 + 4) = 0;
    *(undefined1 *)((int)puVar3 + 0x11) = 0;
    *puVar3 = &PTR_FUN_0099cc80;
    local_4._0_1_ = 1;
    local_4._1_3_ = 0;
    FUN_004f22e0();
    local_4 = CONCAT31(local_4._1_3_,2);
    FUN_004f2330();
  }
  local_4 = 0xffffffff;
  if (puVar3 != (undefined4 *)0x0) {
    if (param_1 == (char *)0x0) {
      iVar1 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x5cc) + 0x14c);
      if (((iVar1 == -1) || (iVar1 = *(int *)(DAT_00aa1ebc + 8) + iVar1 * 0x24, iVar1 == 0)) ||
         ((*(byte *)(iVar1 + 0x18) & 8) != 0)) {
        uVar4 = FUN_004fcc40();
        FUN_00659bb0(local_110,0x104,s__stechtreex_xml_00a1c4a4,uVar4);
      }
      else {
        FUN_004fbd10();
        local_4 = 3;
        FUN_00595920(0x173,&local_118);
        uVar4 = FUN_004fcc40();
        uVar4 = FUN_004fcc40(uVar4);
        FUN_00659bb0(local_110,0x104,&DAT_00a052bc,uVar4);
        local_4 = 0xffffffff;
        thunk_FUN_004fd150();
      }
    }
    else {
      uVar6 = 0xffffffff;
      do {
        pcVar8 = param_1;
        if (uVar6 == 0) break;
        uVar6 = uVar6 - 1;
        pcVar8 = param_1 + 1;
        cVar2 = *param_1;
        param_1 = pcVar8;
      } while (cVar2 != '\0');
      uVar6 = ~uVar6;
      pcVar8 = pcVar8 + -uVar6;
      pcVar9 = local_110;
      for (uVar7 = uVar6 >> 2; uVar7 != 0; uVar7 = uVar7 - 1) {
        *(undefined4 *)pcVar9 = *(undefined4 *)pcVar8;
        pcVar8 = pcVar8 + 4;
        pcVar9 = pcVar9 + 4;
      }
      for (uVar6 = uVar6 & 3; uVar6 != 0; uVar6 = uVar6 - 1) {
        *pcVar9 = *pcVar8;
        pcVar8 = pcVar8 + 1;
        pcVar9 = pcVar9 + 1;
      }
    }
    if (&stack0x00000000 != (undefined1 *)0x110) {
      local_114 = FUN_00401080();
      local_4 = 4;
      if (local_114 == 0) {
        piVar5 = (int *)0x0;
      }
      else {
        piVar5 = (int *)FUN_0055ef80();
      }
      local_4 = 0xffffffff;
      if (piVar5 != (int *)0x0) {
        cVar2 = FUN_0055f400(local_110,0);
        if (cVar2 == '\0') {
          FUN_0063c180();
          FUN_004010a0();
          (**(code **)(*piVar5 + 0x38))();
          ExceptionList = local_c;
          return (undefined4 *)0x0;
        }
        cVar2 = FUN_0063c270();
        if (cVar2 == '\0') {
          FUN_0063c180();
          FUN_004010a0();
          (**(code **)(*piVar5 + 0x38))();
          ExceptionList = local_c;
          return (undefined4 *)0x0;
        }
        (**(code **)(*piVar5 + 0x38))();
        ExceptionList = local_c;
        return puVar3;
      }
    }
    FUN_0063c180();
    FUN_004010a0();
  }
  ExceptionList = local_c;
  return (undefined4 *)0x0;
}



/* ============================================================
 * Function: FUN_00558e00 @ 0x00558e00 (size=180)
 * Strings: favor
 * ============================================================ */

float10 FUN_00558e00(undefined4 param_1,float param_2)

{
  char cVar1;
  undefined4 uVar2;
  int iVar3;
  int in_ECX;
  float10 fVar4;
  int local_4;
  
  if (*(int *)(DAT_00a9d244 + 0x140) == 0) {
    return (float10)0.0;
  }
  local_4 = -1;
  uVar2 = FUN_00419440(s_favor_00a1e574);
  cVar1 = FUN_0040e510(s_favor_00a1e574,uVar2,&local_4);
  iVar3 = local_4;
  if (cVar1 == '\0') {
    iVar3 = -1;
  }
  if (param_2 == (float)iVar3) {
    param_2 = 10.0;
    FUN_005957a0(0x143,&param_2);
    return (float10)param_2;
  }
  fVar4 = (float10)FUN_005a7240(param_1);
  return fVar4 * (float10)*(float *)(in_ECX + 0x2c0);
}



/* ============================================================
 * Function: FUN_0057fa00 @ 0x0057fa00 (size=92)
 * Strings: D:\titan\gameui.cpp | techtree
 * ============================================================ */

void FUN_0057fa00(void)

{
  undefined4 uVar1;
  undefined4 *puVar2;
  int *piVar3;
  int in_ECX;
  undefined1 local_4 [4];
  
  puVar2 = (undefined4 *)
           FUN_007fb5d0(local_4,s_techtree_00a205e4,DAT_00a9d068,s_D__titan_gameui_cpp_00a1f3fc,
                        0xdf2);
  uVar1 = *puVar2;
  *(undefined4 *)(in_ECX + 0x98) = uVar1;
  piVar3 = (int *)FUN_00424750(uVar1);
  if (piVar3 != (int *)0x0) {
    FUN_004d58b0(uVar1);
    if (piVar3 != (int *)0x0) {
      (**(code **)(*piVar3 + 4))();
      (**(code **)(*piVar3 + 0x4c))(0);
    }
  }
  return;
}



/* ============================================================
 * Function: FUN_00586a40 @ 0x00586a40 (size=5293)
 * Strings: AIBuildSettlement | AIResignGatherers | AIResignSettlements | AIResignActiveEnemies | Intro | GenericGodPower | OffensiveGodPower | EconomicGodPower
 * ============================================================ */

undefined4 FUN_00586a40(void)

{
  int iVar1;
  char cVar2;
  int iVar3;
  int iVar4;
  undefined4 local_4;
  
  iVar3 = FUN_0058a1e0(0,&DAT_009fe994);
  if (iVar3 == 0) {
    return 0;
  }
  FUN_0058a1e0(1,s_AIBuildSettlement_00a21d44);
  local_4 = 0x50d3;
  FUN_006590f0(&local_4);
  local_4 = 0x4ee3;
  FUN_006590f0(&local_4);
  local_4 = 0x4ee4;
  FUN_006590f0(&local_4);
  local_4 = 0x50d4;
  FUN_006590f0(&local_4);
  local_4 = 0x50d5;
  FUN_006590f0(&local_4);
  local_4 = 0x50d6;
  FUN_006590f0(&local_4);
  local_4 = 0x50d7;
  FUN_006590f0(&local_4);
  local_4 = 0x50d8;
  FUN_006590f0(&local_4);
  local_4 = 0x50d9;
  FUN_006590f0(&local_4);
  local_4 = 0x50da;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(2,s_AIResignGatherers_00a21d30);
  local_4 = 0x50ee;
  FUN_006590f0(&local_4);
  local_4 = 0x4ee6;
  FUN_006590f0(&local_4);
  local_4 = 0x4ee7;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(3,s_AIResignSettlements_00a21d1c);
  local_4 = 0x50ef;
  FUN_006590f0(&local_4);
  local_4 = 0x4ee8;
  FUN_006590f0(&local_4);
  local_4 = 0x4ee9;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(4,s_AIResignActiveEnemies_00a21d04);
  local_4 = 0x50f0;
  FUN_006590f0(&local_4);
  local_4 = 0x4eea;
  FUN_006590f0(&local_4);
  local_4 = 0x4eeb;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(5,s_Intro_00a21cfc);
  local_4 = 0x50f1;
  FUN_006590f0(&local_4);
  local_4 = 0x4eec;
  FUN_006590f0(&local_4);
  local_4 = 0x4eed;
  FUN_006590f0(&local_4);
  local_4 = 0x4eee;
  FUN_006590f0(&local_4);
  local_4 = 0x50f2;
  FUN_006590f0(&local_4);
  local_4 = 0x50f3;
  FUN_006590f0(&local_4);
  local_4 = 0x50f4;
  FUN_006590f0(&local_4);
  local_4 = 0x50f5;
  FUN_006590f0(&local_4);
  local_4 = 0x50f6;
  FUN_006590f0(&local_4);
  local_4 = 0x50f7;
  FUN_006590f0(&local_4);
  local_4 = 0x526a;
  FUN_006590f0(&local_4);
  local_4 = 0x526b;
  FUN_006590f0(&local_4);
  local_4 = 0x526c;
  FUN_006590f0(&local_4);
  local_4 = 0x526d;
  FUN_006590f0(&local_4);
  local_4 = 0x526e;
  FUN_006590f0(&local_4);
  local_4 = 0x526f;
  FUN_006590f0(&local_4);
  local_4 = 0x5270;
  FUN_006590f0(&local_4);
  local_4 = 0x5271;
  FUN_006590f0(&local_4);
  local_4 = 0x5272;
  FUN_006590f0(&local_4);
  local_4 = 0x5273;
  FUN_006590f0(&local_4);
  local_4 = 0x5274;
  FUN_006590f0(&local_4);
  local_4 = 0x5275;
  FUN_006590f0(&local_4);
  local_4 = 0x5276;
  FUN_006590f0(&local_4);
  local_4 = 0x5277;
  FUN_006590f0(&local_4);
  local_4 = 0x5278;
  FUN_006590f0(&local_4);
  local_4 = 0x5279;
  FUN_006590f0(&local_4);
  local_4 = 0x527a;
  FUN_006590f0(&local_4);
  local_4 = 0x527b;
  FUN_006590f0(&local_4);
  local_4 = 0x527c;
  FUN_006590f0(&local_4);
  local_4 = 0x527d;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(6,s_GenericGodPower_00a21cec);
  local_4 = 0x50ed;
  FUN_006590f0(&local_4);
  local_4 = 0x4eef;
  FUN_006590f0(&local_4);
  local_4 = 0x4ef0;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(7,s_OffensiveGodPower_00a21cd8);
  local_4 = 0x50db;
  FUN_006590f0(&local_4);
  local_4 = 0x4ef3;
  FUN_006590f0(&local_4);
  local_4 = 0x4ef4;
  FUN_006590f0(&local_4);
  local_4 = 0x50dc;
  FUN_006590f0(&local_4);
  local_4 = 0x50dd;
  FUN_006590f0(&local_4);
  local_4 = 0x50de;
  FUN_006590f0(&local_4);
  local_4 = 0x50df;
  FUN_006590f0(&local_4);
  local_4 = 0x50e0;
  FUN_006590f0(&local_4);
  local_4 = 0x50e1;
  FUN_006590f0(&local_4);
  local_4 = 0x50e2;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(8,s_EconomicGodPower_00a21cc4);
  local_4 = 0x50e5;
  FUN_006590f0(&local_4);
  local_4 = 0x4ef1;
  FUN_006590f0(&local_4);
  local_4 = 0x4ef2;
  FUN_006590f0(&local_4);
  local_4 = 0x50e6;
  FUN_006590f0(&local_4);
  local_4 = 0x50e7;
  FUN_006590f0(&local_4);
  local_4 = 0x50e8;
  FUN_006590f0(&local_4);
  local_4 = 0x50e9;
  FUN_006590f0(&local_4);
  local_4 = 0x50ea;
  FUN_006590f0(&local_4);
  local_4 = 0x50eb;
  FUN_006590f0(&local_4);
  local_4 = 0x50ec;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(9,s_AILostSettlement_00a21cb0);
  local_4 = 0x50cb;
  FUN_006590f0(&local_4);
  local_4 = 0x4efc;
  FUN_006590f0(&local_4);
  local_4 = 0x4efd;
  FUN_006590f0(&local_4);
  local_4 = 0x50cc;
  FUN_006590f0(&local_4);
  local_4 = 0x50cd;
  FUN_006590f0(&local_4);
  local_4 = 0x50ce;
  FUN_006590f0(&local_4);
  local_4 = 0x50cf;
  FUN_006590f0(&local_4);
  local_4 = 0x50d0;
  FUN_006590f0(&local_4);
  local_4 = 0x50d1;
  FUN_006590f0(&local_4);
  local_4 = 0x50d2;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(10,s_AILostLastSettlement_00a21c98);
  local_4 = 0x50ca;
  FUN_006590f0(&local_4);
  local_4 = 0x4efe;
  FUN_006590f0(&local_4);
  local_4 = 0x4eff;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(0xb,s_EnemyBuildSettlement_00a21c80);
  local_4 = 0x50c1;
  FUN_006590f0(&local_4);
  local_4 = 0x4f01;
  FUN_006590f0(&local_4);
  local_4 = 0x4f02;
  FUN_006590f0(&local_4);
  local_4 = 0x50c2;
  FUN_006590f0(&local_4);
  local_4 = 0x50c3;
  FUN_006590f0(&local_4);
  local_4 = 0x50c4;
  FUN_006590f0(&local_4);
  local_4 = 0x50c5;
  FUN_006590f0(&local_4);
  local_4 = 0x50c6;
  FUN_006590f0(&local_4);
  local_4 = 0x50c7;
  FUN_006590f0(&local_4);
  local_4 = 0x50c8;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(0xc,s_EnemyLostSettlement_00a21c6c);
  local_4 = 0x50bc;
  FUN_006590f0(&local_4);
  local_4 = 0x4f03;
  FUN_006590f0(&local_4);
  local_4 = 0x4f04;
  FUN_006590f0(&local_4);
  local_4 = 0x50b5;
  FUN_006590f0(&local_4);
  local_4 = 0x50b6;
  FUN_006590f0(&local_4);
  local_4 = 0x50b7;
  FUN_006590f0(&local_4);
  local_4 = 0x50b8;
  FUN_006590f0(&local_4);
  local_4 = 0x50b9;
  FUN_006590f0(&local_4);
  local_4 = 0x50ba;
  FUN_006590f0(&local_4);
  local_4 = 0x50bb;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(0xd,s_EnemyLostLastSettlement_00a21c54);
  local_4 = 0x50c9;
  FUN_006590f0(&local_4);
  local_4 = 0x4f05;
  FUN_006590f0(&local_4);
  local_4 = 0x4f06;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(0xe,s_AIWinningAgeRace_00a21c40);
  local_4 = 0x5104;
  FUN_006590f0(&local_4);
  local_4 = 0x4ff2;
  FUN_006590f0(&local_4);
  local_4 = 0x4ff3;
  FUN_006590f0(&local_4);
  local_4 = 0x5106;
  FUN_006590f0(&local_4);
  local_4 = 0x5107;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(0xf,s_AILosingAgeRace_00a21c30);
  local_4 = 0x5105;
  FUN_006590f0(&local_4);
  local_4 = 0x4ff4;
  FUN_006590f0(&local_4);
  local_4 = 0x4ff5;
  FUN_006590f0(&local_4);
  local_4 = 0x5108;
  FUN_006590f0(&local_4);
  local_4 = 0x5109;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(0x10,s_AIWonderDestroyed_00a21c1c);
  local_4 = 0x5115;
  FUN_006590f0(&local_4);
  local_4 = 0x503b;
  FUN_006590f0(&local_4);
  local_4 = 0x503c;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(0x11,s_PlayerWonderDestroyed_00a21c04);
  local_4 = 0x5116;
  FUN_006590f0(&local_4);
  local_4 = 0x503d;
  FUN_006590f0(&local_4);
  local_4 = 0x503e;
  FUN_006590f0(&local_4);
  FUN_0058a1e0(0x12,s_PlayerBuildingWalls_00a21bf0);
  local_4 = 0x511b;
  FUN_006590f0(&local_4);
  local_4 = 0x503f;
  FUN_006590f0(&local_4);
  local_4 = 0x5040;
  FUN_006590f0(&local_4);
  local_4 = 0x511c;
  FUN_006590f0(&local_4);
  local_4 = 0x511d;
  FUN_006590f0(&local_4);
  iVar4 = FUN_0058a1e0(0x13,s_AIAttack_00a21be4);
  local_4 = 0x511f;
  FUN_006590f0(&local_4);
  local_4 = 0x5041;
  FUN_006590f0(&local_4);
  local_4 = 0x5042;
  FUN_006590f0(&local_4);
  local_4 = 0x5120;
  FUN_006590f0(&local_4);
  local_4 = 0x5121;
  FUN_006590f0(&local_4);
  local_4 = 0x5122;
  FUN_006590f0(&local_4);
  local_4 = 0x5123;
  FUN_006590f0(&local_4);
  local_4 = 0x5124;
  FUN_006590f0(&local_4);
  local_4 = 0x5125;
  FUN_006590f0(&local_4);
  local_4 = 0x5126;
  FUN_006590f0(&local_4);
  local_4 = 0x527e;
  FUN_006590f0(&local_4);
  local_4 = 0x527f;
  FUN_006590f0(&local_4);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5280;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5281;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5282;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5283;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5284;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5285;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5286;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5287;
    }
  }
  iVar4 = FUN_0058a1e0(0x14,s_AIAttackHere_00a21bd4);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x512d;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5043;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5044;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x512e;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x512f;
    }
  }
  iVar4 = FUN_0058a1e0(0x15,s_AIRetreat_00a21bc8);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5130;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5045;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5046;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5131;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5132;
    }
  }
  iVar4 = FUN_0058a1e0(0x16,s_HelpHere_00a21bbc);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5133;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5047;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5048;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5134;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5135;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5136;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5137;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5138;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5139;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x513a;
    }
  }
  iVar4 = FUN_0058a1e0(0x17,s_HelpHome_00a21bb0);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5049;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x504a;
    }
  }
  iVar4 = FUN_0058a1e0(0x18,s_AITakeWater_00a21ba4);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x513b;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x504b;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x504c;
    }
  }
  iVar4 = FUN_0058a1e0(0x19,s_TakingEnemyRelic_00a21b90);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x51c0;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x51c1;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x585d;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x585f;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5860;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5861;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5862;
    }
  }
  iVar4 = FUN_0058a1e0(0x1a,s_TakingAllyRelic_00a21b80);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x51c2;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x51c3;
    }
  }
  iVar4 = FUN_0058a1e0(0x1b,s_ResignQuestion_00a21b70);
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 21000;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5205;
    }
  }
  iVar1 = *(int *)(iVar4 + 0x14);
  iVar3 = iVar1 + 1;
  if ((iVar3 <= *(int *)(iVar4 + 0x18)) || (*(char *)(iVar4 + 0x1d) == '\0')) {
    cVar2 = FUN_004ccd90(iVar3,0);
    if (cVar2 != '\0') {
      *(undefined4 *)(*(int *)(iVar4 + 0x10) + iVar1 * 4) = 0x5206;
    }
  }
  return 1;
}



/* ============================================================
 * Function: FUN_00587ef0 @ 0x00587ef0 (size=90)
 * Strings: %stechtreex.xml
 * ============================================================ */

undefined1 FUN_00587ef0(void)

{
  char cVar1;
  undefined4 uVar2;
  int *in_ECX;
  undefined1 local_104 [260];
  
  uVar2 = FUN_004fcc40();
  FUN_00659bb0(local_104,0x104,s__stechtreex_xml_00a1c4a4,uVar2);
  cVar1 = FUN_00587fb0(local_104);
  if (cVar1 == '\0') {
    return 0;
  }
  (**(code **)(*in_ECX + 0x28))();
  return 1;
}



/* ============================================================
 * Function: FUN_00589240 @ 0x00589240 (size=494)
 * Strings: %stechtreex.xml
 * ============================================================ */

bool FUN_00589240(void)

{
  char cVar1;
  int iVar2;
  undefined4 uVar3;
  int in_ECX;
  undefined2 extraout_var;
  uint uVar4;
  undefined1 *puVar5;
  char *pcVar6;
  undefined4 local_508;
  undefined1 local_504 [260];
  char local_400 [1024];
  
  iVar2 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x5c8) + 0x14c);
  if (((iVar2 != -1) && (iVar2 = *(int *)(DAT_00aa1ebc + 8) + iVar2 * 0x24, iVar2 != 0)) &&
     ((*(byte *)(iVar2 + 0x18) & 8) == 0)) {
    iVar2 = FUN_00678a30(0);
    return iVar2 != 0;
  }
  iVar2 = FUN_00678a30(1);
  if (iVar2 == 0) {
    return false;
  }
  iVar2 = FUN_006786b0(CONCAT22((short)((uint)iVar2 >> 0x10),(short)DAT_00a21d71) * 0x100 +
                       CONCAT22(extraout_var,(short)DAT_00a21d70),&local_508);
  if (iVar2 == 0) {
    return false;
  }
  if ((*(int *)(in_ECX + 0x932c) == 0) || (**(char **)(*(int *)(in_ECX + 0x932c) + 8) == '\0')) {
    uVar3 = FUN_004fcc40();
    FUN_00659bb0(local_504,0x104,s__stechtreex_xml_00a1c4a4,uVar3);
    FUN_004f38f0(local_504);
  }
  if (*(int *)(in_ECX + 0x932c) == 0) {
    puVar5 = &DAT_00a9d314;
  }
  else {
    puVar5 = *(undefined1 **)(*(int *)(in_ECX + 0x932c) + 8);
  }
  iVar2 = FUN_004dd090(puVar5,1,6,0);
  if (iVar2 == 0) {
    return false;
  }
  iVar2 = FUN_0051ac90(local_400,0x400);
  do {
    if (iVar2 == 0) {
      FUN_0051b780();
      iVar2 = FUN_00678a50(0xffffffff);
      if (iVar2 == 0) {
        return false;
      }
      iVar2 = FUN_00678870(local_508);
      return iVar2 != 0;
    }
    uVar4 = 0xffffffff;
    pcVar6 = local_400;
    do {
      if (uVar4 == 0) break;
      uVar4 = uVar4 - 1;
      cVar1 = *pcVar6;
      pcVar6 = pcVar6 + 1;
    } while (cVar1 != '\0');
    iVar2 = FUN_00678a50(~uVar4 - 1);
    if (iVar2 == 0) {
      return false;
    }
    iVar2 = FUN_00678b80(~uVar4 - 1,local_400);
    if (iVar2 == 0) {
      return false;
    }
    iVar2 = FUN_0051ac90(local_400,0x400);
  } while( true );
}



/* ============================================================
 * Function: FUN_00589430 @ 0x00589430 (size=1111)
 * Strings: %stechtree.xml | %stechtree101x.xml | %stemptechtree.xml
 * ============================================================ */

/* WARNING: Type propagation algorithm not settling */

bool FUN_00589430(int param_1,char param_2)

{
  byte bVar1;
  bool bVar2;
  uint uVar3;
  undefined4 uVar4;
  int iVar5;
  int iVar6;
  undefined2 extraout_var;
  int in_ECX;
  int extraout_ECX;
  undefined2 uVar7;
  undefined2 extraout_var_00;
  undefined2 extraout_var_01;
  char local_621;
  undefined1 local_620 [4];
  int local_61c;
  undefined1 local_618 [4];
  undefined1 local_614 [260];
  undefined1 local_510 [260];
  undefined1 local_40c [1024];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097d4c1;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  uVar3 = FUN_004f32c0();
  uVar3 = uVar3 & 0xffffff00;
  bVar2 = false;
  if (param_1 == 0) {
    bVar2 = true;
    if (DAT_00a1bf5c < 0x32) {
LAB_0058949f:
      local_621 = '\x01';
      FUN_004fbd10();
      local_4 = 0;
      FUN_004fc010(local_620,u__stechtree_xml_00a21d74,*(undefined4 *)(DAT_00aa974c + 0x507c));
      uVar4 = FUN_004fcc40();
      FUN_00587f60(uVar4);
      *(undefined1 *)(in_ECX + 0x9339) = 0;
      if ((!bVar2) && (0x17 < DAT_00a1bf5c)) {
        local_621 = '\x01';
        iVar5 = FUN_006791b0(&local_621);
        if (iVar5 != 0) {
          if (param_2 != '\0') {
            FUN_006790f0();
          }
          local_4 = 0xffffffff;
          thunk_FUN_004fd150();
          ExceptionList = local_c;
          return true;
        }
        local_4 = 0xffffffff;
        thunk_FUN_004fd150();
        ExceptionList = local_c;
        return false;
      }
      local_4 = 0xffffffff;
      uVar4 = thunk_FUN_004fd150();
      uVar3 = CONCAT31((int3)((uint)uVar4 >> 8),local_621);
      iVar5 = extraout_ECX;
      goto LAB_00589574;
    }
  }
  else {
    if ((DAT_00a1bf5c < 0x32) ||
       ((iVar5 = DAT_00a1bf60, DAT_00a1bf60 < 0x32 && (DAT_00a1bf60 != -1)))) goto LAB_0058949f;
LAB_00589574:
    uVar7 = (undefined2)((uint)iVar5 >> 0x10);
    if ((param_1 != 0) && (0xd < DAT_00a1bf5c)) {
      if (DAT_00a1bf5c < 0x34) {
        uVar4 = FUN_004fcc40();
        FUN_00659bb0(local_510,0x104,s__stechtree101x_xml_00a09d68,uVar4);
        FUN_0058a890(local_510);
        local_621 = '\x01';
        iVar5 = FUN_006791b0(&local_621);
        ExceptionList = local_c;
        return iVar5 != 0;
      }
      if (0x17 < DAT_00a1bf5c) {
        local_621 = '\x01';
        iVar5 = FUN_006791b0(&local_621);
        if (iVar5 == 0) {
          ExceptionList = local_c;
          return false;
        }
        uVar3 = CONCAT31((int3)((uint)iVar5 >> 8),local_621);
        uVar7 = extraout_var_00;
        if (local_621 == '\0') {
          bVar1 = *(byte *)(in_ECX + 0x9339);
          goto joined_r0x00589611;
        }
      }
      iVar5 = FUN_00678ee0(CONCAT22((short)(uVar3 >> 0x10),(short)DAT_00a21d71) * 0x100 +
                           CONCAT22(uVar7,(short)DAT_00a21d70),0xffffffff,0);
      if (iVar5 == 0) {
        ExceptionList = local_c;
        return false;
      }
      if ((param_2 == '\0') &&
         (((iVar5 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x4e0) + 0x14c), iVar5 == -1
           || (iVar5 = *(int *)(DAT_00aa1ebc + 8) + iVar5 * 0x24, iVar5 == 0)) ||
          ((*(byte *)(iVar5 + 0x18) & 8) != 0)))) {
        uVar4 = FUN_004fcc40();
        FUN_00659bb0(local_614,0x104,s__stemptechtree_xml_00a1c2b0,uVar4);
        FUN_004fbd60(local_614);
        local_4 = 1;
        FUN_005196e0(local_620,0x80,0);
        local_4 = 0xffffffff;
        thunk_FUN_004fd150();
        FUN_004fbd60(local_614);
        local_4 = 2;
        iVar5 = FUN_00518f90(local_620,2,6,0);
        local_4 = 0xffffffff;
        thunk_FUN_004fd150();
        if (iVar5 == 0) {
          ExceptionList = local_c;
          return false;
        }
        while( true ) {
          iVar6 = FUN_006791d0(&local_61c);
          if (iVar6 == 0) {
            ExceptionList = local_c;
            return false;
          }
          if (local_61c == -1) break;
          iVar6 = FUN_006793a0(local_618,local_40c,local_61c);
          if (iVar6 == 0) {
            ExceptionList = local_c;
            return false;
          }
          local_40c[local_61c] = 0;
          FUN_0051aaa0(iVar5,&DAT_00a0bfbc,local_40c);
        }
        FUN_0051b780();
        iVar5 = FUN_00679000(CONCAT22(extraout_var_01,(short)DAT_00a21d71) * 0x100 +
                             CONCAT22(extraout_var,(short)DAT_00a21d70));
        if (iVar5 != 0) {
          FUN_004f38f0(local_614);
          FUN_00587f60(local_614);
          *(undefined1 *)(in_ECX + 0x9339) = 0;
          ExceptionList = local_c;
          return true;
        }
        ExceptionList = local_c;
        return false;
      }
      FUN_006790f0();
      if (*(char *)(in_ECX + 0x9339) != '\0') {
        ExceptionList = local_c;
        return true;
      }
      iVar5 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x4e0) + 0x14c);
      if (iVar5 == -1) {
        ExceptionList = local_c;
        return true;
      }
      iVar5 = *(int *)(DAT_00aa1ebc + 8) + iVar5 * 0x24;
      if (iVar5 == 0) {
        ExceptionList = local_c;
        return true;
      }
      bVar1 = *(byte *)(iVar5 + 0x18) & 8;
      goto joined_r0x00589611;
    }
    if ((bVar2) && ((char)uVar3 != '\0')) {
      ExceptionList = local_c;
      return true;
    }
  }
  bVar1 = *(byte *)(in_ECX + 0x9339);
joined_r0x00589611:
  if (bVar1 == 0) {
    FUN_00587f60(0);
    *(undefined1 *)(in_ECX + 0x9339) = 1;
  }
  ExceptionList = local_c;
  return true;
}



/* ============================================================
 * Function: FUN_005bc5a0 @ 0x005bc5a0 (size=583)
 * Strings: Favor
 * ============================================================ */

undefined1 FUN_005bc5a0(int param_1,int *param_2,undefined4 *param_3)

{
  int iVar1;
  undefined4 *puVar2;
  char cVar3;
  int iVar4;
  int in_ECX;
  
  iVar1 = param_1;
  if (param_1 == 0) {
    return 0;
  }
  if ((DAT_00aa2268 & 1) == 0) {
    DAT_00aa2268 = DAT_00aa2268 | 1;
    param_1 = -1;
    cVar3 = FUN_00419350(&DAT_009e8310,&param_1);
    DAT_00aa21bc = param_1;
    if (cVar3 == '\0') {
      DAT_00aa21bc = -1;
    }
  }
  if ((DAT_00aa2268 & 2) == 0) {
    DAT_00aa2268 = DAT_00aa2268 | 2;
    param_1 = -1;
    cVar3 = FUN_00419350(&DAT_009e8308,&param_1);
    DAT_00aa2290 = param_1;
    if (cVar3 == '\0') {
      DAT_00aa2290 = -1;
    }
  }
  if ((DAT_00aa2268 & 4) == 0) {
    DAT_00aa2268 = DAT_00aa2268 | 4;
    param_1 = -1;
    cVar3 = FUN_00419350(&DAT_009e8318,&param_1);
    DAT_00aa21d4 = param_1;
    if (cVar3 == '\0') {
      DAT_00aa21d4 = -1;
    }
  }
  if ((DAT_00aa2268 & 8) == 0) {
    DAT_00aa2268 = DAT_00aa2268 | 8;
    param_1 = -1;
    cVar3 = FUN_00419350(s_Favor_009e819c,&param_1);
    DAT_00aa2280 = param_1;
    if (cVar3 == '\0') {
      DAT_00aa2280 = -1;
    }
  }
  if ((*(int *)(iVar1 + 0x68) == 0) ||
     (cVar3 = FUN_005a8840(0xf), iVar4 = DAT_00aa2280, cVar3 != '\x01')) {
    iVar4 = FUN_005f2820();
  }
  puVar2 = param_3;
  *param_2 = iVar4;
  *param_3 = 0xffffffff;
  iVar4 = *param_2;
  if (((iVar4 != DAT_00aa21bc) && (iVar4 != DAT_00aa2290)) && (iVar4 != DAT_00aa2280)) {
    if (iVar4 != DAT_00aa21d4) {
      return 1;
    }
    if ((*(int *)(iVar1 + 0x68) != 0) &&
       (cVar3 = FUN_005a87e0(*(undefined4 *)(in_ECX + 0x264)), cVar3 == '\x01')) {
      *puVar2 = 4;
      return 1;
    }
    if ((((*(int *)(iVar1 + 0x68) == 0) ||
         (cVar3 = FUN_005a87e0(*(undefined4 *)(in_ECX + 0x250)), cVar3 != '\x01')) &&
        ((*(int *)(iVar1 + 0x68) == 0 ||
         (cVar3 = FUN_005a87e0(*(undefined4 *)(in_ECX + 0x254)), cVar3 != '\x01')))) &&
       ((*(int *)(iVar1 + 0x68) == 0 ||
        (cVar3 = FUN_005a87e0(*(undefined4 *)(in_ECX + 600)), cVar3 != '\x01')))) {
      if ((*(int *)(iVar1 + 0x68) == 0) ||
         (cVar3 = FUN_005a87e0(*(undefined4 *)(in_ECX + 0x25c)), cVar3 != '\x01')) {
        if (*(int *)(iVar1 + 0x68) == 0) {
          return 1;
        }
        cVar3 = FUN_005a87e0(*(undefined4 *)(in_ECX + 0x260));
        if (cVar3 != '\x01') {
          return 1;
        }
      }
      *puVar2 = 2;
      return 1;
    }
  }
  *puVar2 = 0;
  return 1;
}



/* ============================================================
 * Function: FUN_005bcb70 @ 0x005bcb70 (size=275)
 * Strings: Favor
 * ============================================================ */

undefined4 FUN_005bcb70(void)

{
  int iVar1;
  char cVar2;
  uint uVar3;
  char *_Str1;
  int iVar4;
  int iVar5;
  int iVar6;
  undefined4 uVar7;
  char local_100 [256];
  
  if ((DAT_00aa2284 & 1) != 0) {
    return DAT_00aa22a0;
  }
  DAT_00aa2284 = DAT_00aa2284 | 1;
  iVar1 = *(int *)(DAT_00a9d244 + 0x144);
  uVar7 = 0xffffffff;
  cVar2 = s_Favor_009e819c[0];
  for (iVar5 = 0; (cVar2 != '\0' && (iVar5 < 0x100)); iVar5 = iVar5 + 1) {
    cVar2 = s_Favor_009e819c[iVar5];
    if (('`' < cVar2) && (cVar2 < '{')) {
      cVar2 = cVar2 + -0x20;
    }
    local_100[iVar5] = cVar2;
    cVar2 = s_Favor_009e819c[iVar5 + 1];
  }
  uVar3 = (**(code **)(iVar1 + 0xb0))(local_100);
  iVar5 = iVar1 + 0x34 + ((*(uint *)(iVar1 + 0xac) & uVar3) * 5 + 10) * 4;
  iVar6 = 0;
  if (0 < *(int *)(iVar5 + 8)) {
    do {
      iVar4 = *(int *)(*(int *)(iVar1 + 0x38) + *(int *)(*(int *)(iVar5 + 4) + iVar6 * 4) * 4);
      if (iVar4 == 0) {
        _Str1 = &DAT_00a9d314;
      }
      else {
        _Str1 = *(char **)(iVar4 + 8);
      }
      iVar4 = stricmp(_Str1,s_Favor_009e819c);
      if (iVar4 == 0) {
        if (&stack0x00000000 != (undefined1 *)0x104) {
          uVar7 = *(undefined4 *)
                   (*(int *)(iVar1 + 0x4c) + *(int *)(*(int *)(iVar5 + 4) + iVar6 * 4) * 4);
        }
        DAT_00aa22a0 = uVar7;
        return uVar7;
      }
      iVar6 = iVar6 + 1;
    } while (iVar6 < *(int *)(iVar5 + 8));
  }
  DAT_00aa22a0 = 0xffffffff;
  return 0xffffffff;
}



/* ============================================================
 * Function: FUN_005ce710 @ 0x005ce710 (size=750)
 * Strings: D:\titan\kbtechtree.cpp
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_005ce710(void)

{
  undefined4 uVar1;
  undefined4 uVar2;
  int iVar3;
  undefined4 uVar4;
  char cVar5;
  undefined4 *puVar6;
  int iVar7;
  int iVar8;
  int iVar9;
  int iVar10;
  int in_ECX;
  uint uVar11;
  int iVar12;
  int local_14;
  
  if (*(int *)(DAT_00a9d244 + 0x140) == 0) {
    return 0xffffffff;
  }
  if (*(int *)(DAT_00a9d244 + 0x144) == 0) {
    return 0xffffffff;
  }
  iVar10 = *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x9330);
  if (iVar10 == 0) {
    return 0xffffffff;
  }
  if (*(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0xf0) == 0) {
    return 0xffffffff;
  }
  if ((DAT_00aa24dc & 1) == 0) {
    DAT_00aa24dc = DAT_00aa24dc | 1;
    DAT_00aa24cc = (undefined4 *)0x0;
    DAT_00aa24d0 = 0;
    DAT_00aa24d4 = 0;
    DAT_00aa24d8 = 0;
    DAT_00aa24d9 = '\0';
    _DAT_00aa24c8 = &PTR_LAB_00997b78;
    FUN_004ce1a7(&LAB_005cea10);
  }
  puVar6 = DAT_00aa24cc;
  if (DAT_00aa24d4 < 0) {
    DAT_00aa24d4 = 1;
    puVar6 = (undefined4 *)FUN_00401080(4);
    if (puVar6 == (undefined4 *)0x0) goto LAB_005ce81f;
    uVar11 = (0 < (int)DAT_00aa24d0) - 1 & DAT_00aa24d0;
    if (DAT_00aa24cc != (undefined4 *)0x0) {
      iVar7 = 0;
      if (0 < (int)uVar11) {
        do {
          puVar6[iVar7] = DAT_00aa24cc[iVar7];
          iVar7 = iVar7 + 1;
        } while (iVar7 < (int)uVar11);
      }
      FUN_004010a0(DAT_00aa24cc);
    }
  }
  DAT_00aa24cc = puVar6;
  DAT_00aa24d0 = 0;
LAB_005ce81f:
  uVar1 = *(undefined4 *)(*(int *)(in_ECX + 0x1320) + 4);
  uVar2 = *(undefined4 *)(*(int *)(in_ECX + 0x1320) + 0x28);
  local_14 = *(int *)(in_ECX + 0x12dc);
  if (-1 < local_14 + -1) {
    iVar7 = (local_14 + -1) * 0xc;
    do {
      iVar8 = FUN_00604970(uVar1,*(undefined4 *)(iVar7 + 8 + *(int *)(in_ECX + 0x12d8)));
      if ((((iVar8 != 0) &&
           (*(int *)(iVar7 + 8 + *(int *)(in_ECX + 0x12d8)) * 0x50 + *(int *)(iVar10 + 0x18) != 0))
          && (iVar3 = *(int *)(*(int *)(in_ECX + 0x1288) + *(int *)(iVar8 + 4) * 4), iVar3 != 0)) &&
         ((*(int *)(iVar8 + 0xc) == 2 &&
          ((1 << ((byte)uVar2 & 0x1f) & (int)*(short *)(iVar3 + 0x94)) != 0)))) {
        iVar8 = *(int *)(iVar3 + 8);
        iVar12 = 0;
        if (0 < iVar8) {
          do {
            iVar9 = FUN_005b0b70(*(undefined4 *)(*(int *)(in_ECX + 0x1324) + 0x18),
                                 *(undefined4 *)(*(int *)(iVar3 + 4) + iVar12 * 4),2);
            uVar11 = DAT_00aa24d0;
            if (0 < iVar9) {
              iVar8 = iVar7 + *(int *)(in_ECX + 0x12d8);
              if (*(int *)(iVar8 + 4) == 1) {
                uVar4 = *(undefined4 *)(iVar8 + 8);
                if ((((int)(DAT_00aa24d0 + 1) <= DAT_00aa24d4) || (DAT_00aa24d9 == '\0')) &&
                   (cVar5 = FUN_004ccd90(DAT_00aa24d0 + 1,0), cVar5 != '\0')) {
                  DAT_00aa24cc[uVar11] = uVar4;
                }
              }
              uVar11 = DAT_00aa24d0;
              uVar4 = *(undefined4 *)(iVar7 + 8 + *(int *)(in_ECX + 0x12d8));
              if ((((int)(DAT_00aa24d0 + 1) <= DAT_00aa24d4) || (DAT_00aa24d9 == '\0')) &&
                 (cVar5 = FUN_004ccd90(DAT_00aa24d0 + 1,0), cVar5 != '\0')) {
                DAT_00aa24cc[uVar11] = uVar4;
              }
              break;
            }
            iVar12 = iVar12 + 1;
          } while (iVar12 < iVar8);
        }
      }
      iVar7 = iVar7 + -0xc;
      local_14 = local_14 + -1;
    } while (local_14 != 0);
  }
  if ((int)DAT_00aa24d0 < 1) {
    return 0xffffffff;
  }
  iVar10 = FUN_0068f250(7,0,DAT_00aa24d0 - 1,s_D__titan_kbtechtree_cpp_00a2412c,0x670);
  if (DAT_00aa24d4 + -1 < iVar10) {
    return *DAT_00aa24cc;
  }
  return DAT_00aa24cc[iVar10];
}



/* ============================================================
 * Function: FUN_005e9510 @ 0x005e9510 (size=906)
 * Strings: MythUnit | AbstractSiegeWeapon
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_005e9510(void)

{
  undefined4 *puVar1;
  undefined4 *puVar2;
  char cVar3;
  int iVar4;
  undefined4 uVar5;
  undefined4 uVar6;
  int iVar7;
  int in_ECX;
  int iVar8;
  int iVar9;
  float10 fVar10;
  int local_24;
  undefined4 local_14;
  undefined4 local_10;
  undefined4 local_c;
  undefined4 local_8;
  float local_4;
  
  FUN_005ea7c0(0,0);
  FUN_005ea7c0(0,0);
  FUN_005e99c0();
  iVar8 = 0;
  if (0 < *(int *)(*(int *)(*(int *)(in_ECX + 8) + 0x14) + 0x8c)) {
    do {
      iVar4 = FUN_00550620(iVar8);
      if (((((iVar4 != 0) && (0x70 < *(uint *)(iVar4 + 0x68))) &&
           ((*(byte *)(*(int *)(iVar4 + 100) + 0xe) & 1) != 0)) &&
          ((*(char *)(iVar4 + 0x150) != '\0' && (*(float *)(iVar4 + 0xd8) <= 1e-06)))) &&
         (((uint)*(byte *)(iVar4 + 0xbc) == *(uint *)(in_ECX + 0x84) &&
          (fVar10 = (float10)FUN_005e9920(iVar4), (float10)1e-06 <= fVar10)))) {
        local_14 = *(undefined4 *)(iVar4 + 4);
        local_4 = (float)fVar10;
        local_10 = 0xbf800000;
        local_c = 0xbf800000;
        local_8 = 0xbf800000;
        FUN_005e88a0();
        iVar4 = *(int *)(in_ECX + 0x2c) + 1;
        if (((iVar4 <= *(int *)(in_ECX + 0x30)) || (*(char *)(in_ECX + 0x35) == '\0')) &&
           (cVar3 = FUN_005ea7c0(iVar4,0), cVar3 != '\0')) {
          FUN_005e98a0(&local_14);
        }
      }
      iVar8 = iVar8 + 1;
    } while (iVar8 < *(int *)(*(int *)(*(int *)(in_ECX + 8) + 0x14) + 0x8c));
  }
  qsort(*(void **)(in_ECX + 0x28),*(size_t *)(in_ECX + 0x2c),0x14,(_PtFuncCompare *)&LAB_005e94e0);
  uVar5 = FUN_0041d230(s_MythUnit_00a219b8);
  uVar6 = FUN_0041d230(s_AbstractSiegeWeapon_00a219d0);
  if ((DAT_00aa278c & 1) == 0) {
    DAT_00aa278c = DAT_00aa278c | 1;
    DAT_00aa277c = 0;
    DAT_00aa2780 = 0;
    DAT_00aa2784 = 0;
    DAT_00aa2788 = 0;
    DAT_00aa2789 = 0;
    _DAT_00aa2778 = &PTR_LAB_00997b78;
    FUN_004ce1a7(&LAB_005e98d0);
  }
  iVar8 = *(int *)(in_ECX + 0x2c);
  iVar4 = DAT_00aa277c;
  if (DAT_00aa2784 < iVar8) {
    if (DAT_00aa2784 < 1) {
      DAT_00aa2784 = 1;
    }
    for (; DAT_00aa2784 < iVar8; DAT_00aa2784 = DAT_00aa2784 * 2) {
    }
    iVar4 = FUN_00401080(DAT_00aa2784 * 4);
    if (iVar4 == 0) {
      return 0;
    }
    iVar9 = DAT_00aa2780;
    if (iVar8 < DAT_00aa2780) {
      iVar9 = iVar8;
    }
    if (DAT_00aa277c != 0) {
      iVar7 = 0;
      if (0 < iVar9) {
        do {
          *(undefined4 *)(iVar4 + iVar7 * 4) = *(undefined4 *)(DAT_00aa277c + iVar7 * 4);
          iVar7 = iVar7 + 1;
        } while (iVar7 < iVar9);
      }
      FUN_004010a0(DAT_00aa277c);
    }
  }
  DAT_00aa277c = iVar4;
  iVar4 = 0;
  DAT_00aa2780 = iVar8;
  if (0 < *(int *)(in_ECX + 0x2c)) {
    do {
      *(undefined4 *)(DAT_00aa277c + iVar4 * 4) = 0;
      iVar4 = iVar4 + 1;
    } while (iVar4 < *(int *)(in_ECX + 0x2c));
  }
  cVar3 = FUN_005ea7c0(*(undefined4 *)(in_ECX + 0x2c),0);
  if (cVar3 == '\0') {
    return 0;
  }
  iVar8 = *(int *)(in_ECX + 0x2c);
  iVar4 = 0;
  if (0 < iVar8) {
    do {
      iVar9 = 0;
      if (0 < iVar8) {
        local_24 = 0;
        do {
          if (((*(int *)(DAT_00aa277c + iVar9 * 4) == 0) &&
              (iVar8 = FUN_00550620(*(undefined4 *)(local_24 + *(int *)(in_ECX + 0x28))), iVar8 != 0
              )) && ((iVar4 != 0 ||
                     ((cVar3 = FUN_005a87e0(uVar5), cVar3 != '\x01' &&
                      (cVar3 = FUN_005a87e0(uVar6), cVar3 != '\x01')))))) break;
          iVar9 = iVar9 + 1;
          local_24 = local_24 + 0x14;
        } while (iVar9 < *(int *)(in_ECX + 0x2c));
      }
      if (*(int *)(in_ECX + 0x2c) <= iVar9) {
        FUN_005ea7c0(0,0);
        return 0;
      }
      puVar1 = (undefined4 *)(*(int *)(in_ECX + 0x28) + iVar9 * 0x14);
      puVar2 = (undefined4 *)(*(int *)(in_ECX + 0x3c) + iVar4 * 0x14);
      *puVar2 = *puVar1;
      puVar2[1] = puVar1[1];
      puVar2[2] = puVar1[2];
      puVar2[3] = puVar1[3];
      puVar2[4] = puVar1[4];
      *(undefined4 *)(DAT_00aa277c + iVar9 * 4) = 1;
      iVar8 = *(int *)(in_ECX + 0x2c);
      iVar4 = iVar4 + 1;
    } while (iVar4 < iVar8);
  }
  return *(undefined4 *)(in_ECX + 0x40);
}



/* ============================================================
 * Function: FUN_006ddaa0 @ 0x006ddaa0 (size=772)
 * Strings: ZS_Units | ZS_GodPowers | ZS_Players | ZS_TechNodes | ZS_Friends
 * ============================================================ */

void FUN_006ddaa0(void)

{
  undefined4 *in_ECX;
  void *pvStack_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00989e98;
  pvStack_c = ExceptionList;
  ExceptionList = &pvStack_c;
  *in_ECX = &PTR_LAB_009a265c;
  FUN_00495800(0x400);
  *in_ECX = &PTR_LAB_009a2694;
  in_ECX[0x2a] = &PTR_LAB_00997784;
  in_ECX[0x2c] = 0;
  in_ECX[0x2d] = 0;
  in_ECX[0x2e] = in_ECX + 3;
  in_ECX[3] = 0;
  in_ECX[0x2f] = 0;
  in_ECX[0x30] = in_ECX + 2;
  in_ECX[2] = 0;
  in_ECX[0x31] = 0;
  in_ECX[0x32] = 0;
  in_ECX[0x33] = 0;
  in_ECX[0x34] = 0;
  in_ECX[0x35] = 0;
  in_ECX[0x36] = 0x400;
  in_ECX[0x5f] = 0;
  in_ECX[0x60] = 0;
  in_ECX[0x61] = 0;
  in_ECX[0x62] = 0;
  in_ECX[99] = 0;
  in_ECX[100] = 0x400;
  in_ECX[0x8b] = 0;
  in_ECX[0x8c] = 0;
  in_ECX[0x8d] = 0;
  in_ECX[0x8e] = 0;
  in_ECX[0x8f] = 0;
  in_ECX[0x90] = 0x400;
  in_ECX[0xb7] = 0;
  in_ECX[0xb8] = 0;
  in_ECX[0xb9] = 0;
  in_ECX[0xba] = 0;
  in_ECX[0xbb] = 0;
  in_ECX[0xbc] = 0x400;
  local_4._0_1_ = 5;
  local_4._1_3_ = 0;
  in_ECX[0xe9] = &PTR_LAB_009a265c;
  FUN_00505400(1);
  local_4._0_1_ = 6;
  in_ECX[0xe9] = &PTR_FUN_009a2690;
  FUN_00505450();
  local_4._0_1_ = 7;
  in_ECX[0xfb] = &PTR_LAB_009a2688;
  FUN_00505400(1);
  local_4._0_1_ = 8;
  FUN_006dddb0(u_ZS_Units_00a55624);
  local_4._0_1_ = 9;
  in_ECX[0xfb] = &PTR_FUN_009a2680;
  FUN_00505450();
  local_4._0_1_ = 10;
  in_ECX[0x133] = &PTR_LAB_009a2688;
  FUN_00505400(1);
  local_4._0_1_ = 0xb;
  FUN_006dddb0(u_ZS_GodPowers_00a55608);
  local_4._0_1_ = 0xc;
  in_ECX[0x133] = &PTR_FUN_009a2678;
  FUN_00505450();
  local_4._0_1_ = 0xd;
  in_ECX[0x167] = &PTR_LAB_009a265c;
  FUN_00505400(1);
  local_4._0_1_ = 0xe;
  in_ECX[0x167] = &PTR_FUN_009a2690;
  FUN_00505450();
  local_4._0_1_ = 0xf;
  in_ECX[0x174] = &PTR_LAB_009a2688;
  FUN_00505400(1);
  local_4._0_1_ = 0x10;
  FUN_006dddb0(u_ZS_Units_00a55624);
  local_4._0_1_ = 0x11;
  in_ECX[0x174] = &PTR_FUN_009a2680;
  FUN_00505450();
  local_4._0_1_ = 0x12;
  in_ECX[0x1a7] = &PTR_LAB_009a2688;
  FUN_00505400(1);
  local_4._0_1_ = 0x13;
  FUN_006dddb0(u_ZS_Units_00a55624);
  local_4._0_1_ = 0x14;
  in_ECX[0x1a7] = &PTR_FUN_009a2680;
  FUN_00505450();
  local_4._0_1_ = 0x15;
  FUN_006e2d10(u_ZS_Players_00a555f0);
  FUN_00495800(0x400);
  local_4._0_1_ = 0x17;
  FUN_006e3190(u_ZS_TechNodes_00a555d4);
  local_4._0_1_ = 0x18;
  FUN_006e3610(u_ZS_Friends_00a54eac);
  local_4 = CONCAT31(local_4._1_3_,0x19);
  *in_ECX = &PTR_FUN_009a2674;
  in_ECX[0x2a] = &PTR_LAB_009a2668;
  FUN_006de210();
  in_ECX[0x2b] = 0;
  ExceptionList = pvStack_c;
  return;
}



/* ============================================================
 * Function: FUN_006f9540 @ 0x006f9540 (size=159)
 * Strings: techTree
 * ============================================================ */

int FUN_006f9540(void)

{
  char cVar1;
  int iVar2;
  undefined1 *puVar3;
  int iVar4;
  int *in_ECX;
  int iVar5;
  int *local_4;
  
  if (in_ECX[2] == -1) {
    local_4 = in_ECX;
    FUN_004d9ec0(&local_4,s_techTree_00a5748c);
    iVar2 = FUN_00424750(local_4);
    if (iVar2 != 0) {
      FUN_004d58b0(local_4);
      if (iVar2 != 0) {
        if (in_ECX[6] == 0) {
          puVar3 = &DAT_00a9d314;
        }
        else {
          puVar3 = *(undefined1 **)(in_ECX[6] + 8);
        }
        cVar1 = FUN_007faa60(puVar3);
        if (cVar1 == '\0') {
          in_ECX[2] = 0;
          return 0;
        }
      }
    }
    iVar2 = *in_ECX;
    iVar5 = 0;
    if (0 < iVar2) {
      do {
        iVar4 = FUN_006f9540();
        iVar2 = iVar2 + iVar4;
        iVar5 = iVar5 + 1;
      } while (iVar5 < *in_ECX);
    }
    in_ECX[2] = iVar2;
  }
  return in_ECX[2];
}



/* ============================================================
 * Function: FUN_006f95e0 @ 0x006f95e0 (size=166)
 * Strings: techTree
 * ============================================================ */

int FUN_006f95e0(void)

{
  char cVar1;
  int iVar2;
  undefined1 *puVar3;
  int *in_ECX;
  int iVar4;
  int iVar5;
  int *local_4;
  
  if (in_ECX[3] == -1) {
    local_4 = in_ECX;
    FUN_004d9ec0(&local_4,s_techTree_00a5748c);
    iVar2 = FUN_00424750(local_4);
    if ((iVar2 != 0) && (FUN_004d58b0(local_4), iVar2 != 0)) {
      if (in_ECX[6] == 0) {
        puVar3 = &DAT_00a9d314;
      }
      else {
        puVar3 = *(undefined1 **)(in_ECX[6] + 8);
      }
      cVar1 = FUN_007faa60(puVar3);
      if (cVar1 == '\0') {
        in_ECX[3] = 0;
        return 0;
      }
    }
    iVar2 = *in_ECX;
    iVar4 = 0;
    iVar5 = 0;
    if (0 < iVar2) {
      do {
        iVar2 = FUN_006f95e0();
        iVar4 = iVar4 + iVar2;
        iVar2 = *in_ECX;
        iVar5 = iVar5 + 1;
      } while (iVar5 < iVar2);
    }
    if (iVar2 == 0) {
      iVar4 = iVar4 + 1;
    }
    in_ECX[3] = iVar4;
  }
  return in_ECX[3];
}



/* ============================================================
 * Function: FUN_00703920 @ 0x00703920 (size=2070)
 * Strings: Script Resource Gatherer Percentages (weight=%.2f): | Calculated Cost Resource Gatherer Percentages (weight=%.2f): | Resource[%02d] '%s':  %f. | Actual Resource Gatherer Percentages: | Desired Resource Breakdowns: | Current Gatherer Distribution: %d total gatherers. | RB[%02d]:  ID=%d, Type=%s, SubType=%s, #Plans=%d, PlanPri=%d, Perc=%f, BaseID=%d. | Resource[%02d] '%s':  %d. | Plan Breakdown: %d gather plans, %d gatherers. | 1  Minute Income: Gold=%.2f, Wood=%.2f, Food=%.2f, Favor=%.2f.
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 * FUN_00703920(int param_1)

{
  char cVar1;
  int *piVar2;
  int iVar3;
  int iVar4;
  undefined4 uVar5;
  undefined4 uVar6;
  int in_ECX;
  uint uVar7;
  uint uVar8;
  undefined1 *puVar9;
  int iVar10;
  int iVar11;
  char *pcVar12;
  float10 fVar13;
  undefined8 uVar14;
  double dVar15;
  undefined8 uVar16;
  int iVar17;
  undefined4 uVar18;
  char *pcVar19;
  undefined4 uVar20;
  undefined4 local_10;
  
  if (-1 < param_1) {
    if (param_1 == 0) {
      FUN_00701f00(0);
      goto LAB_007040f5;
    }
    iVar10 = 0;
    do {
      if (param_1 + -1 == iVar10) {
        if ((-1 < iVar10) && (iVar10 < *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x3c))) {
          FUN_0072c5e0(iVar10);
        }
        FUN_00701e00(0,iVar10);
        goto LAB_00703e75;
      }
      iVar10 = iVar10 + 1;
    } while (iVar10 < 4);
    if (param_1 == 5) {
      FUN_00701f00(1);
      goto LAB_007040f5;
    }
    iVar10 = 0;
    do {
      if (param_1 + -6 == iVar10) {
        if ((-1 < iVar10) && (iVar10 < *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x3c))) {
          FUN_0072c5e0(iVar10);
        }
        FUN_00701e00(1,iVar10);
        goto LAB_00703e75;
      }
      iVar10 = iVar10 + 1;
    } while (iVar10 < 4);
    if (param_1 == 10) {
      pcVar19 = s_Actual_Resource_Gatherer_Percent_00a57980;
      goto LAB_00704053;
    }
    iVar10 = 0;
    do {
      if (param_1 + -0xb == iVar10) {
        if ((-1 < iVar10) && (iVar10 < *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x3c))) {
          FUN_0072c5e0(iVar10);
        }
        FUN_00701e00(2,iVar10);
        goto LAB_00703e75;
      }
      iVar10 = iVar10 + 1;
    } while (iVar10 < 4);
    if (param_1 == 0xf) {
      uVar7 = 0xffffffff;
      pcVar19 = s_Desired_Resource_Breakdowns__00a57960;
      do {
        pcVar12 = pcVar19;
        if (uVar7 == 0) break;
        uVar7 = uVar7 - 1;
        pcVar12 = pcVar19 + 1;
        cVar1 = *pcVar19;
        pcVar19 = pcVar12;
      } while (cVar1 != '\0');
      uVar7 = ~uVar7;
      pcVar19 = pcVar12 + -uVar7;
      pcVar12 = (char *)&DAT_00ad3e58;
      for (uVar8 = uVar7 >> 2; uVar8 != 0; uVar8 = uVar8 - 1) {
        *(undefined4 *)pcVar12 = *(undefined4 *)pcVar19;
        pcVar19 = pcVar19 + 4;
        pcVar12 = pcVar12 + 4;
      }
      for (uVar7 = uVar7 & 3; uVar7 != 0; uVar7 = uVar7 - 1) {
        *pcVar12 = *pcVar19;
        pcVar19 = pcVar19 + 1;
        pcVar12 = pcVar12 + 1;
      }
      return &DAT_00ad3e58;
    }
    iVar10 = *(int *)(in_ECX + 0x154);
    iVar3 = 0;
    if (0 < iVar10) {
      do {
        if (param_1 + -0x10 == iVar3) {
          iVar11 = iVar3 * 0x1c;
          iVar4 = *(int *)(*(int *)(in_ECX + 0x150) + 4 + iVar11);
          iVar10 = *(int *)(in_ECX + 0x150) + iVar11;
          if ((iVar4 < 0) ||
             (iVar17 = *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x3c), iVar17 <= iVar4)) {
            local_10 = 0;
          }
          else if (iVar4 < iVar17) {
            local_10 = FUN_0061f4b0();
          }
          else {
            local_10 = 0;
          }
          uVar18 = *(undefined4 *)(iVar10 + 0x18);
          iVar17 = *(int *)(iVar10 + 0x10);
          uVar5 = *(undefined4 *)(iVar10 + 0xc);
          iVar4 = *(int *)(in_ECX + 0x150);
          dVar15 = (double)*(float *)(iVar10 + 0x14);
          uVar20 = FUN_005bc580(*(undefined4 *)(iVar10 + 8),uVar5,iVar17,dVar15,uVar18);
          uVar16 = CONCAT44(uVar5,uVar20);
          uVar14 = CONCAT44(local_10,*(undefined4 *)(iVar4 + iVar11));
          pcVar19 = s_RB__02d___ID__d__Type__s__SubTyp_00a578d8;
          goto LAB_00703e40;
        }
        iVar3 = iVar3 + 1;
      } while (iVar3 < iVar10);
    }
    iVar10 = (param_1 + -0x10) - iVar10;
    if (iVar10 == 0) {
      param_1 = FUN_005b9380();
      pcVar19 = s_Current_Gatherer_Distribution____00a5792c;
      goto LAB_0070411c;
    }
    iVar3 = 0;
    do {
      if (iVar10 + -1 == iVar3) {
        if ((iVar3 < 0) ||
           (iVar10 = *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x3c), iVar10 <= iVar3)) {
          uVar5 = 0;
        }
        else if (iVar3 < iVar10) {
          uVar5 = FUN_0061f4b0();
        }
        else {
          uVar5 = 0;
        }
        uVar18 = FUN_005b93a0(iVar3);
        FUN_00659bb0(&DAT_00ad3e58,0x400,s_Resource__02d____s____d__00a578bc,iVar3,uVar5,uVar18);
        return &DAT_00ad3e58;
      }
      iVar3 = iVar3 + 1;
    } while (iVar3 < 4);
    if ((DAT_00ad4b9c & 1) == 0) {
      DAT_00ad4b9c = DAT_00ad4b9c | 1;
      DAT_00ad4ba4 = 0;
      DAT_00ad4ba8 = 0;
      DAT_00ad4bac = 0;
      DAT_00ad4bb0 = 0;
      DAT_00ad4bb1 = 0;
      _DAT_00ad4ba0 = &PTR_FUN_0099ed54;
      FUN_004ce1a7(&LAB_00704140);
    }
    iVar3 = DAT_00ad4ba4;
    if (DAT_00ad4bac < 0) {
      DAT_00ad4bac = 1;
      iVar3 = FUN_00401080(4);
      if (iVar3 != 0) {
        uVar7 = (0 < (int)DAT_00ad4ba8) - 1 & DAT_00ad4ba8;
        if (DAT_00ad4ba4 != 0) {
          iVar4 = 0;
          if (0 < (int)uVar7) {
            do {
              *(undefined4 *)(iVar3 + iVar4 * 4) = *(undefined4 *)(DAT_00ad4ba4 + iVar4 * 4);
              iVar4 = iVar4 + 1;
            } while (iVar4 < (int)uVar7);
          }
          FUN_004010a0(DAT_00ad4ba4);
        }
        goto LAB_00703cb9;
      }
    }
    else {
LAB_00703cb9:
      DAT_00ad4ba4 = iVar3;
      DAT_00ad4ba8 = 0;
    }
    FUN_005c0bf0(&DAT_00ad4ba0,0xffffffff,0xffffffff,0xffffffff);
    if (iVar10 == 5) {
      FUN_005b0b70(*(undefined4 *)(in_ECX + 4),*(int *)(in_ECX + 0x1bc) + 0x16,2);
      goto LAB_007040f5;
    }
    iVar3 = 0;
    if (0 < (int)DAT_00ad4ba8) {
      do {
        if (iVar10 + -6 == iVar3) {
          iVar10 = *(int *)(DAT_00ad4ba4 + iVar3 * 4);
          if (*(int *)(iVar10 + 0xd8) < 1) {
LAB_00703e75:
            FUN_00659bb0();
            return &DAT_00ad3e58;
          }
          piVar2 = *(int **)(iVar10 + 0xd4);
          iVar4 = *piVar2;
          iVar17 = piVar2[2];
          iVar11 = piVar2[3];
          uVar18 = *(undefined4 *)(iVar10 + 0x1c);
          if (((iVar4 < 0) ||
              (iVar3 = *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x144), iVar3 <= iVar4)) ||
             (iVar3 <= iVar4)) {
            puVar9 = (undefined1 *)0x0;
          }
          else {
            iVar3 = *(int *)(*(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x140) + iVar4 * 4);
            if (iVar3 == 0) {
              puVar9 = &DAT_00a9d314;
            }
            else {
              puVar9 = *(undefined1 **)(iVar3 + 8);
            }
          }
          uVar5 = *(undefined4 *)(iVar10 + 4);
          iVar3 = *(int *)(iVar10 + 0xc);
          uVar20 = *(undefined4 *)(iVar10 + 0x20);
          uVar16 = CONCAT44(piVar2[1],puVar9);
          uVar6 = FUN_007f11f0(iVar4,1);
          dVar15 = (double)CONCAT44(uVar20,iVar11);
          uVar14 = CONCAT44(uVar6,uVar5);
          pcVar19 = s_PlanID__d____s____d___s__units___00a57804;
LAB_00703e40:
          FUN_00659bb0(&DAT_00ad3e58,0x400,pcVar19,iVar3,uVar14,uVar16,iVar17,dVar15,uVar18);
          return &DAT_00ad3e58;
        }
        iVar3 = iVar3 + 1;
      } while (iVar3 < (int)DAT_00ad4ba8);
    }
    param_1 = (iVar10 + -6) - DAT_00ad4ba8;
    if (param_1 == 0) {
      uVar20 = 0;
      uVar18 = 0x42700000;
      uVar5 = FUN_005bcb70(0x42700000,0);
      fVar13 = (float10)FUN_005b6a50(uVar5,uVar18,uVar20);
      FUN_005bca50(0x42700000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50();
      FUN_005bc930(0x42700000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50();
      uVar14 = 0x42700000;
      uVar5 = FUN_005bc810(0x42700000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50(uVar5,uVar14);
      dVar15 = (double)fVar13;
      pcVar19 = s_1_Minute_Income__Gold___2f__Wood_00a5784c;
LAB_0070402b:
      FUN_00659bb0(&DAT_00ad3e58,0x400,pcVar19,dVar15);
      return &DAT_00ad3e58;
    }
    if (param_1 == 1) {
      uVar20 = 0;
      uVar18 = 0x42f00000;
      uVar5 = FUN_005bcb70(0x42f00000,0);
      fVar13 = (float10)FUN_005b6a50(uVar5,uVar18,uVar20);
      FUN_005bca50(0x42f00000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50();
      FUN_005bc930(0x42f00000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50();
      uVar14 = 0x42f00000;
      uVar5 = FUN_005bc810(0x42f00000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50(uVar5,uVar14);
      dVar15 = (double)fVar13;
      pcVar19 = s_2_Minute_Income__Gold___2f__Wood_00a57790;
      goto LAB_0070402b;
    }
    if (param_1 == 2) {
      uVar20 = 0;
      uVar18 = 0x43960000;
      uVar5 = FUN_005bcb70(0x43960000,0);
      fVar13 = (float10)FUN_005b6a50(uVar5,uVar18,uVar20);
      FUN_005bca50(0x43960000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50();
      FUN_005bc930(0x43960000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50();
      uVar14 = 0x43960000;
      uVar5 = FUN_005bc810(0x43960000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50(uVar5,uVar14);
      dVar15 = (double)fVar13;
      pcVar19 = s_5_Minute_Income__Gold___2f__Wood_00a57750;
      goto LAB_0070402b;
    }
    if (param_1 == 3) {
      uVar20 = 0;
      uVar18 = 0x44160000;
      uVar5 = FUN_005bcb70(0x44160000,0);
      fVar13 = (float10)FUN_005b6a50(uVar5,uVar18,uVar20);
      FUN_005bca50(0x44160000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50();
      FUN_005bc930(0x44160000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50();
      uVar14 = 0x44160000;
      uVar5 = FUN_005bc810(0x44160000,0,(double)fVar13);
      fVar13 = (float10)FUN_005b6a50(uVar5,uVar14);
      dVar15 = (double)fVar13;
      pcVar19 = s_10_Minute_Income__Gold___2f__Woo_00a57710;
      goto LAB_0070402b;
    }
    if (param_1 == 4) {
      pcVar19 = s_AI_Cost_Weights__00a576fc;
LAB_00704053:
      FUN_00659bb0(&DAT_00ad3e58,0x400,pcVar19);
      return &DAT_00ad3e58;
    }
    if (param_1 == 5) {
      uVar5 = FUN_005bc810();
      FUN_005b31d0(uVar5);
LAB_007040f5:
      FUN_00659bb0();
      return &DAT_00ad3e58;
    }
    if (param_1 == 6) {
      uVar5 = FUN_005bc930();
      FUN_005b31d0(uVar5);
      goto LAB_007040f5;
    }
    if (param_1 == 7) {
      uVar5 = FUN_005bca50();
      FUN_005b31d0(uVar5);
      goto LAB_007040f5;
    }
    if (param_1 == 8) {
      uVar5 = FUN_005bcb70();
      FUN_005b31d0(uVar5);
      goto LAB_007040f5;
    }
    param_1 = param_1 + -9;
  }
  pcVar19 = s_Invalid_index_of__d__00a576a4;
LAB_0070411c:
  FUN_00659bb0(&DAT_00ad3e58,0x400,pcVar19,param_1);
  return &DAT_00ad3e58;
}



/* ============================================================
 * Function: FUN_007e6b80 @ 0x007e6b80 (size=801)
 * Strings: D:\titan\protopowerspiders.cpp
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

uint FUN_007e6b80(undefined4 param_1,float *param_2,char param_3)

{
  int *piVar1;
  int *piVar2;
  int iVar3;
  float fVar4;
  char cVar5;
  int iVar6;
  uint uVar7;
  int in_ECX;
  float10 fVar8;
  unkbyte10 Var9;
  undefined4 uVar10;
  undefined4 uVar11;
  undefined1 local_22;
  float local_20;
  int local_1c;
  undefined4 local_18;
  int local_10;
  float local_c;
  float local_8;
  float local_4;
  
  uVar7 = *(uint *)(in_ECX + 0x194);
  if (((((-1 < (int)uVar7) && (-1 < *(int *)(in_ECX + 0x198))) && (-1 < *(int *)(in_ECX + 0x19c)))
      && ((-1 < *(int *)(in_ECX + 0x1a0) &&
          (piVar1 = *(int **)(DAT_00a9d244 + 0x140), uVar7 = DAT_00a9d244, piVar1 != (int *)0x0))))
     && (piVar2 = (int *)piVar1[0x3e], piVar2 != (int *)0x0)) {
    iVar3 = *(int *)(in_ECX + 100);
    iVar6 = CONCAT31((int3)((uint)iVar3 >> 8),param_3);
    local_18 = 0;
    if (param_3 != '\0') {
      local_18 = 2;
    }
    local_22 = 1;
    local_10 = 0;
    if (0 < *(int *)(in_ECX + 0x184)) {
      do {
        local_1c = 0;
        do {
          local_c = *param_2;
          local_8 = param_2[1];
          local_4 = param_2[2];
          if (param_3 == '\0') {
            fVar8 = (float10)FUN_0068f280(1,0,*(undefined4 *)(in_ECX + 0x44),
                                          s_D__titan_protopowerspiders_cpp_00a6b9bc,0xcc);
            uVar11 = 0xd8;
            uVar10 = 1;
          }
          else {
            fVar8 = (float10)FUN_0068f280(2,0,*(undefined4 *)(in_ECX + 0x44),
                                          s_D__titan_protopowerspiders_cpp_00a6b9bc,200);
            uVar11 = 0xd4;
            uVar10 = 2;
          }
          local_20 = (float)fVar8;
          Var9 = FUN_0068f280(uVar10,0,DAT_00a6b9e0,s_D__titan_protopowerspiders_cpp_00a6b9bc,uVar11
                             );
          fVar8 = (float10)fsin(Var9);
          local_c = (float)(fVar8 * (float10)local_20 + (float10)local_c);
          fVar8 = (float10)fcos(Var9);
          local_4 = (float)(fVar8 * (float10)local_20 + (float10)local_4);
          if (*(char *)(in_ECX + 0x68) != '\0') {
            if (local_c < 0.0) {
              local_c = 0.0;
            }
            if (local_4 < 0.0) {
              local_4 = 0.0;
            }
            fVar4 = (float)piVar2[4] * (float)piVar2[6];
            if (fVar4 < local_c) {
              local_c = fVar4;
            }
            fVar4 = (float)piVar2[6] * (float)piVar2[5];
            if (fVar4 < local_4) {
              local_4 = fVar4;
            }
          }
          if ((DAT_00aecf9c & 1) == 0) {
            DAT_00aecf9c = DAT_00aecf9c | 1;
            _DAT_00aecf90 = DAT_00a6b9f8;
            _DAT_00aecf94 = DAT_00a6b9fc;
            _DAT_00aecf98 = DAT_00a6ba00;
            FUN_004ce1a7(&DAT_007e6ec0);
          }
          if ((DAT_00aecf9c & 2) == 0) {
            DAT_00aecf9c = DAT_00aecf9c | 2;
            _DAT_00aecf80 = DAT_00a6b9e8;
            _DAT_00aecf84 = DAT_00a6b9ec;
            _DAT_00aecf88 = DAT_00a6b9f0;
            FUN_004ce1a7(&DAT_007e6eb0);
          }
          uVar10 = ftol();
          uVar11 = ftol();
          cVar5 = (**(code **)(*piVar2 + 0x24))(uVar10,uVar11);
        } while (((cVar5 != '\0') ||
                 ((iVar3 != 2 &&
                  (cVar5 = (**(code **)(*piVar1 + 0x2c))
                                     (*(undefined4 *)(in_ECX + 0x194),param_1,&local_c,&DAT_00aecf90
                                      ,&DAT_00aecf80,iVar3 == 0,local_18,0), cVar5 == '\0')))) &&
                (local_1c = local_1c + 1, local_1c < 10));
        if (local_1c == 10) {
          local_22 = 0;
        }
        iVar6 = local_10 + 1;
        local_10 = iVar6;
      } while (iVar6 < *(int *)(in_ECX + 0x184));
    }
    return CONCAT31((int3)((uint)iVar6 >> 8),local_22);
  }
  return uVar7 & 0xffffff00;
}



/* ============================================================
 * Function: FUN_007ee6e0 @ 0x007ee6e0 (size=793)
 * Strings: D:\titan\protopowertempunit.cpp
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

int FUN_007ee6e0(undefined4 param_1,float *param_2,int *param_3,char param_4)

{
  int *piVar1;
  int *piVar2;
  int *piVar3;
  int iVar4;
  float fVar5;
  int *piVar6;
  undefined1 uVar7;
  char cVar8;
  undefined4 in_EAX;
  uint3 uVar10;
  int iVar9;
  int in_ECX;
  float10 fVar11;
  unkbyte10 Var12;
  undefined4 uVar13;
  undefined4 uVar14;
  float local_24;
  int local_20;
  undefined4 local_1c;
  int local_14;
  float local_c;
  float local_8;
  float local_4;
  
  piVar6 = param_3;
  uVar10 = (uint3)((uint)in_EAX >> 8);
  if (param_3 == (int *)0x0) {
    return (uint)uVar10 << 8;
  }
  if (*param_3 < 0) {
    return (uint)uVar10 << 8;
  }
  piVar2 = *(int **)(DAT_00a9d244 + 0x140);
  uVar10 = (uint3)((uint)DAT_00a9d244 >> 8);
  if (piVar2 == (int *)0x0) {
    return (uint)uVar10 << 8;
  }
  piVar3 = (int *)piVar2[0x3e];
  if (piVar3 == (int *)0x0) {
    return (uint)uVar10 << 8;
  }
  iVar4 = *(int *)(in_ECX + 100);
  iVar9 = CONCAT31((int3)((uint)iVar4 >> 8),param_4);
  local_1c = 0;
  if (param_4 != '\0') {
    local_1c = 2;
  }
  piVar1 = param_3 + 2;
  param_3._0_1_ = 1;
  local_14 = 0;
  uVar7 = 1;
  if (0 < *piVar1) {
    do {
      param_3._0_1_ = uVar7;
      local_20 = 0;
      do {
        local_c = *param_2;
        local_8 = param_2[1];
        local_4 = param_2[2];
        if (param_4 == '\0') {
          fVar11 = (float10)FUN_0068f280(1,piVar6[3],piVar6[4],
                                         s_D__titan_protopowertempunit_cpp_00a6c4f0,0x1c4);
          uVar14 = 0x1d0;
          uVar13 = 1;
        }
        else {
          fVar11 = (float10)FUN_0068f280(2,piVar6[3],piVar6[4],
                                         s_D__titan_protopowertempunit_cpp_00a6c4f0,0x1c0);
          uVar14 = 0x1cc;
          uVar13 = 2;
        }
        local_24 = (float)fVar11;
        Var12 = FUN_0068f280(uVar13,0,DAT_00a6c510,s_D__titan_protopowertempunit_cpp_00a6c4f0,uVar14
                            );
        fVar11 = (float10)fsin(Var12);
        local_c = (float)(fVar11 * (float10)local_24 + (float10)local_c);
        fVar11 = (float10)fcos(Var12);
        local_4 = (float)(fVar11 * (float10)local_24 + (float10)local_4);
        if (*(char *)(in_ECX + 0x68) != '\0') {
          if (local_c < 0.0) {
            local_c = 0.0;
          }
          if (local_4 < 0.0) {
            local_4 = 0.0;
          }
          fVar5 = (float)piVar3[4] * (float)piVar3[6];
          if (fVar5 < local_c) {
            local_c = fVar5;
          }
          fVar5 = (float)piVar3[6] * (float)piVar3[5];
          if (fVar5 < local_4) {
            local_4 = fVar5;
          }
        }
        if ((DAT_00aed1d4 & 1) == 0) {
          DAT_00aed1d4 = DAT_00aed1d4 | 1;
          _DAT_00aed1c8 = DAT_00a6c538;
          _DAT_00aed1cc = DAT_00a6c53c;
          _DAT_00aed1d0 = DAT_00a6c540;
          FUN_004ce1a7(&DAT_007eea10);
        }
        if ((DAT_00aed1d4 & 2) == 0) {
          DAT_00aed1d4 = DAT_00aed1d4 | 2;
          _DAT_00aed1b8 = DAT_00a6c518;
          _DAT_00aed1bc = DAT_00a6c51c;
          _DAT_00aed1c0 = DAT_00a6c520;
          FUN_004ce1a7(&DAT_007eea00);
        }
        uVar13 = ftol();
        uVar14 = ftol();
        cVar8 = (**(code **)(*piVar3 + 0x24))(uVar13,uVar14);
        if (cVar8 == '\0') {
          iVar9 = *piVar6;
        }
        else {
          iVar9 = piVar6[1];
        }
      } while (((iVar4 != 2) &&
               (cVar8 = (**(code **)(*piVar2 + 0x2c))
                                  (iVar9,param_1,&local_c,&DAT_00aed1c8,&DAT_00aed1b8,iVar4 == 0,
                                   local_1c,0), cVar8 == '\0')) &&
              (local_20 = local_20 + 1, local_20 < 10));
      if (local_20 == 10) {
        param_3._0_1_ = 0;
      }
      iVar9 = local_14 + 1;
      local_14 = iVar9;
      uVar7 = param_3._0_1_;
    } while (iVar9 < piVar6[2]);
  }
  return CONCAT31((int3)((uint)iVar9 >> 8),param_3._0_1_);
}



/* ============================================================
 * Function: FUN_007f87d0 @ 0x007f87d0 (size=851)
 * Strings: techtree-Node%d | D:\titan\gadtechtree.cpp | ui\black
 * ============================================================ */

undefined4 FUN_007f87d0(char param_1)

{
  int iVar1;
  int iVar2;
  int iVar3;
  int *piVar4;
  undefined1 *puVar5;
  undefined4 *puVar6;
  int *piVar7;
  undefined4 uVar8;
  undefined4 uVar9;
  int in_ECX;
  int unaff_retaddr;
  int local_54;
  undefined1 local_50 [64];
  undefined1 uStack_10;
  void *local_c;
  undefined1 *puStack_8;
  int local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00990868;
  local_c = ExceptionList;
  if (DAT_00a9e5a0 == 0) {
    uVar8 = 0;
  }
  else if (*(int *)(DAT_00a9e5a0 + 0x50c4) == 0) {
    uVar8 = 0;
  }
  else {
    ExceptionList = &local_c;
    iVar3 = FUN_007fa010();
    if (iVar3 == -1) {
      uVar8 = 0;
    }
    else {
      FUN_004fbd10();
      local_4 = 0;
      FUN_004f3a10(&local_54,s_techtree_Node_d_00a6cd30,iVar3);
      iVar1 = *(int *)(in_ECX + 0x19c);
      iVar2 = *(int *)(iVar1 + iVar3 * 4);
      if (iVar2 == DAT_00a9d068) {
        if (local_54 == 0) {
          puVar5 = &DAT_00a9d314;
        }
        else {
          puVar5 = *(undefined1 **)(local_54 + 8);
        }
        puVar6 = (undefined4 *)
                 FUN_004d58e0(local_50,puVar5,*(undefined4 *)(in_ECX + 0x148),
                              s_D__titan_gadtechtree_cpp_00a6cd14,0x3dc);
        *(undefined4 *)(iVar1 + iVar3 * 4) = *puVar6;
        iVar2 = *(int *)(*(int *)(in_ECX + 0x19c) + iVar3 * 4);
        piVar4 = (int *)FUN_00424750(iVar2);
      }
      else {
        piVar4 = (int *)FUN_00424750(iVar2);
      }
      if (piVar4 != (int *)0x0) {
        FUN_004d58b0(iVar2);
        FUN_004d4710(0xc);
        piVar7 = (int *)(**(code **)(**(int **)(DAT_00a9e5a0 + 0x50c4) + 0x14))(1);
        if (piVar7 == (int *)0x0) {
          local_4 = 0xffffffff;
          FUN_004f31b0();
          ExceptionList = local_c;
          return 0;
        }
        (**(code **)(*piVar7 + 0x6c))(s_ui_black_00a6cd08,0xffffffff);
        FUN_004d42c0(piVar7);
        (**(code **)(*piVar4 + 4))();
        if (param_1 == '\0') {
          uVar8 = FUN_00500b60(0x400,(*(int *)(*(int *)(in_ECX + 0x208) + unaff_retaddr * 4) * 0x4a
                                     - *(int *)(in_ECX + 0x1fc)) + 0x2c,
                               (unaff_retaddr * 0x59 - *(int *)(in_ECX + 0x200)) + 0x24);
          local_c._0_1_ = 5;
          uVar9 = FUN_00500b60(0x400,(*(int *)(*(int *)(in_ECX + 0x208) + unaff_retaddr * 4) * 0x4a
                                     - *(int *)(in_ECX + 0x1fc)) + 0x2a,
                               (unaff_retaddr * 0x59 - *(int *)(in_ECX + 0x200)) + 0x18);
          local_c._0_1_ = 6;
          uVar8 = FUN_005010c0(uVar9,uVar8);
          local_c = (void *)CONCAT31(local_c._1_3_,7);
          (**(code **)(*piVar4 + 0x34))(uVar8);
          uStack_10 = 8;
          FUN_00679b10();
          uStack_10 = 6;
          FUN_00679b10();
          uStack_10 = 5;
          FUN_00679b10();
        }
        else {
          uVar8 = FUN_00500b60(0x400,(*(int *)(*(int *)(in_ECX + 0x208) + unaff_retaddr * 4) * 0x4a
                                     - *(int *)(in_ECX + 0x1fc)) + 0x2c,
                               (unaff_retaddr * 0x59 - *(int *)(in_ECX + 0x200)) + -0x28);
          local_c._0_1_ = 1;
          uVar9 = FUN_00500b60(0x400,(*(int *)(*(int *)(in_ECX + 0x208) + unaff_retaddr * 4) * 0x4a
                                     - *(int *)(in_ECX + 0x1fc)) + 0x2a,
                               (local_4 * 0x59 - *(int *)(in_ECX + 0x200)) + -0x34);
          local_c._0_1_ = 2;
          uVar8 = FUN_005010c0(uVar9,uVar8);
          local_c = (void *)CONCAT31(local_c._1_3_,3);
          (**(code **)(*piVar4 + 0x34))(uVar8);
          uStack_10 = 4;
          FUN_00679b10();
          uStack_10 = 2;
          FUN_00679b10();
          uStack_10 = 1;
          FUN_00679b10();
        }
        uStack_10 = 0;
        FUN_00679b10();
        (**(code **)(*piVar4 + 0x48))();
      }
      local_4 = 0xffffffff;
      FUN_004f31b0();
      uVar8 = 1;
    }
  }
  ExceptionList = local_c;
  return uVar8;
}



/* ============================================================
 * Function: FUN_007f8b30 @ 0x007f8b30 (size=1256)
 * Strings: techtree-Node%d | D:\titan\gadtechtree.cpp | Black
 * ============================================================ */

undefined4 FUN_007f8b30(int param_1,int param_2)

{
  int *piVar1;
  int iVar2;
  int iVar3;
  int *piVar4;
  undefined4 *puVar5;
  undefined4 uVar6;
  int in_ECX;
  bool bVar7;
  undefined4 uStack_8c;
  undefined1 **ppuStack_88;
  undefined1 *puStack_84;
  int *piStack_80;
  char *pcStack_7c;
  int iStack_78;
  int local_64;
  int *piStack_60;
  undefined1 *local_5c;
  undefined4 local_58;
  undefined4 local_54;
  undefined4 local_50;
  undefined1 uStack_20;
  undefined1 uStack_1c;
  uint uStack_14;
  int iStack_10;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_009908e8;
  local_c = ExceptionList;
  iVar2 = *(int *)(in_ECX + 0x208);
  iVar3 = *(int *)(in_ECX + 0x1fc);
  param_1 = param_1 / 2;
  if (((((*(int *)(iVar2 + param_2 * 4) - param_1) * 0x4a - iVar3) + 0x2a < -0x40) &&
      (((*(int *)(iVar2 + param_2 * 4) + param_1) * 0x4a - iVar3) + 0x2a < -0x40)) ||
     ((0x440 < ((*(int *)(iVar2 + param_2 * 4) - param_1) * 0x4a - iVar3) + 0x2a &&
      (0x440 < ((*(int *)(iVar2 + param_2 * 4) + param_1) * 0x4a - iVar3) + 0x2a)))) {
    uVar6 = 0;
  }
  else {
    iStack_78 = 0x7f8bdb;
    ExceptionList = &local_c;
    iVar2 = FUN_007fa010();
    if (iVar2 == -1) {
      uVar6 = 0;
    }
    else {
      iStack_78 = 0x7f8bf2;
      FUN_004fbd10();
      piStack_80 = &local_64;
      pcStack_7c = s_techtree_Node_d_00a6cd30;
      local_4 = 0;
      puStack_84 = (undefined1 *)0x7f8c0a;
      iStack_78 = iVar2;
      FUN_004f3a10();
      iStack_78 = 0x7f8c1b;
      iVar3 = FUN_004d74a0();
      if (iVar3 == 0) {
        if (local_64 == 0) {
          puStack_84 = &DAT_00a9d314;
        }
        else {
          puStack_84 = *(undefined1 **)(local_64 + 8);
        }
        piStack_80 = *(int **)(in_ECX + 0x148);
        iVar3 = *(int *)(in_ECX + 0x19c);
        iStack_78 = 0x415;
        pcStack_7c = s_D__titan_gadtechtree_cpp_00a6cd14;
        ppuStack_88 = &local_5c;
        uStack_8c = 0x7f8c71;
        puVar5 = (undefined4 *)FUN_004d58e0();
        *(undefined4 *)(iVar3 + iVar2 * 4) = *puVar5;
        uVar6 = *(undefined4 *)(*(int *)(in_ECX + 0x19c) + iVar2 * 4);
        uStack_8c = uVar6;
        piVar4 = (int *)FUN_00424750();
        iStack_78 = uVar6;
      }
      else {
        uVar6 = *(undefined4 *)(*(int *)(in_ECX + 0x19c) + iVar2 * 4);
        pcStack_7c = (char *)0x7f8c2e;
        iStack_78 = uVar6;
        piVar4 = (int *)FUN_00424750();
        iStack_78 = uVar6;
      }
      if (piVar4 != (int *)0x0) {
        pcStack_7c = (char *)0x7f8c99;
        FUN_004d58b0();
        iStack_78 = 0xc;
        pcStack_7c = (char *)0x7f8ca5;
        FUN_004d4710();
        local_58 = 0;
        local_54 = 0;
        local_50 = 0;
        iStack_78 = 1;
        pcStack_7c = (char *)0x7f8cd0;
        piStack_60 = (int *)(**(code **)(**(int **)(DAT_00a9e5a0 + 0x50c4) + 0x14))();
        if (piStack_60 == (int *)0x0) {
          local_4 = 0xffffffff;
          iStack_78 = 0x7f8ce9;
          FUN_004f31b0();
          ExceptionList = local_c;
          return 0;
        }
        iVar2 = *piStack_60;
        iStack_78 = 0;
        pcStack_7c = (char *)0xffffffff;
        piStack_80 = (int *)s_Black_00a26360;
        local_5c = (undefined1 *)&uStack_8c;
        FUN_008fe0b0(&local_58);
        piVar1 = piStack_60;
        (**(code **)(iVar2 + 0x68))();
        FUN_004d42c0(piVar1);
        (**(code **)(*piVar4 + 4))();
        if (uStack_14 == 1) {
          uStack_14 = FUN_00500b60(0x400,(*(int *)(*(int *)(in_ECX + 0x208) + param_2 * 4) * 0x4a -
                                         *(int *)(in_ECX + 0x1fc)) + 0x2c,
                                   (param_2 * 0x59 - *(int *)(in_ECX + 0x200)) + 0x26);
          uStack_1c = 1;
          uVar6 = FUN_00500b60(0x400,(*(int *)(*(int *)(in_ECX + 0x208) + param_2 * 4) * 0x4a -
                                     *(int *)(in_ECX + 0x1fc)) + 0x2a,
                               (param_2 * 0x59 - *(int *)(in_ECX + 0x200)) + 0x24);
          uStack_1c = 2;
          uVar6 = FUN_005010c0(uVar6,uStack_14);
          uStack_1c = 3;
          (**(code **)(*piVar4 + 0x34))(uVar6);
          uStack_20 = 4;
          FUN_00679b10();
          uStack_20 = 2;
          FUN_00679b10();
          uStack_20 = 1;
          FUN_00679b10();
        }
        else {
          uStack_14 = uStack_14 & 0x80000001;
          bVar7 = uStack_14 == 0;
          if ((int)uStack_14 < 0) {
            bVar7 = (uStack_14 - 1 | 0xfffffffe) == 0xffffffff;
          }
          if (bVar7) {
            uStack_14 = FUN_00500b60(0x400,((*(int *)(*(int *)(in_ECX + 0x208) + param_2 * 4) +
                                            iStack_10) * 0x4a - *(int *)(in_ECX + 0x1fc)) + -0x1e,
                                     (param_2 * 0x59 - *(int *)(in_ECX + 0x200)) + 0x26);
            uStack_1c = 5;
            uVar6 = FUN_00500b60(0x400,((*(int *)(*(int *)(in_ECX + 0x208) + param_2 * 4) -
                                        iStack_10) * 0x4a - *(int *)(in_ECX + 0x1fc)) + 0x2a,
                                 (param_2 * 0x59 - *(int *)(in_ECX + 0x200)) + 0x24);
            uStack_1c = 6;
            uVar6 = FUN_005010c0(uVar6,uStack_14);
            uStack_1c = 7;
            (**(code **)(*piVar4 + 0x34))(uVar6);
            uStack_20 = 8;
            FUN_00679b10();
            uStack_20 = 6;
            FUN_00679b10();
            uStack_20 = 5;
            FUN_00679b10();
          }
          else {
            uStack_14 = FUN_00500b60(0x400,((*(int *)(*(int *)(in_ECX + 0x208) + param_2 * 4) +
                                            iStack_10) * 0x4a - *(int *)(in_ECX + 0x1fc)) + 0x2c,
                                     (param_2 * 0x59 - *(int *)(in_ECX + 0x200)) + 0x26);
            uStack_1c = 9;
            uVar6 = FUN_00500b60(0x400,((*(int *)(*(int *)(in_ECX + 0x208) + param_2 * 4) -
                                        iStack_10) * 0x4a - *(int *)(in_ECX + 0x1fc)) + 0x2a,
                                 (param_2 * 0x59 - *(int *)(in_ECX + 0x200)) + 0x24);
            uStack_1c = 10;
            uVar6 = FUN_005010c0(uVar6,uStack_14);
            uStack_1c = 0xb;
            (**(code **)(*piVar4 + 0x34))(uVar6);
            uStack_20 = 0xc;
            FUN_00679b10();
            uStack_20 = 10;
            FUN_00679b10();
            uStack_20 = 9;
            FUN_00679b10();
          }
        }
        uStack_20 = 0;
        FUN_00679b10();
        (**(code **)(*piVar4 + 0x48))();
      }
      local_4 = 0xffffffff;
      iStack_78 = 0x7f9001;
      FUN_004f31b0();
      uVar6 = 1;
    }
  }
  ExceptionList = local_c;
  return uVar6;
}



/* ============================================================
 * Function: FUN_007fac60 @ 0x007fac60 (size=2277)
 * Strings: techtree-Highlight%d | D:\titan\gadtechtree.cpp | ui\orange
 * ============================================================ */

undefined4 FUN_007fac60(int param_1)

{
  int iVar1;
  int iVar2;
  int *piVar3;
  int *piVar4;
  undefined4 uVar5;
  undefined1 *puVar6;
  undefined4 *puVar7;
  int in_ECX;
  int iVar8;
  int iVar9;
  undefined4 *puVar10;
  int local_78;
  int local_74;
  undefined1 local_70 [4];
  undefined4 local_6c [8];
  undefined4 auStack_4c [4];
  int iStack_3c;
  int iStack_38;
  undefined1 uStack_10;
  void *pvStack_c;
  undefined1 *puStack_8;
  uint local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00990a50;
  pvStack_c = ExceptionList;
  if (DAT_00a9e5a0 == 0) {
    return 0;
  }
  if (*(int *)(DAT_00a9e5a0 + 0x50c4) == 0) {
    return 0;
  }
  if (DAT_00a9d244 == 0) {
    return 0;
  }
  local_74 = *(int *)(DAT_00a9d244 + 0xd4c);
  if (local_74 == 0) {
    return 0;
  }
  ExceptionList = &pvStack_c;
  iVar2 = FUN_007fb5b0();
  if (iVar2 == -1) {
    ExceptionList = pvStack_c;
    return 0;
  }
  puVar7 = (undefined4 *)(param_1 + 0x30);
  puVar10 = local_6c;
  for (iVar8 = 8; iVar8 != 0; iVar8 = iVar8 + -1) {
    *puVar10 = *puVar7;
    puVar7 = puVar7 + 1;
    puVar10 = puVar10 + 1;
  }
  local_4 = 0;
  FUN_00501520(0x3f8ccccd,0x3f8ccccd);
  FUN_004fbd10();
  local_4 = CONCAT31(local_4._1_3_,1);
  FUN_004f3a10(&local_78,s_techtree_Highlight_d_00a6cd94,iVar2);
  iVar8 = *(int *)(in_ECX + 0x1b0);
  iVar9 = *(int *)(iVar8 + iVar2 * 4);
  if (iVar9 == DAT_00a9d068) {
    if (local_78 == 0) {
      puVar6 = &DAT_00a9d314;
    }
    else {
      puVar6 = *(undefined1 **)(local_78 + 8);
    }
    puVar7 = (undefined4 *)
             FUN_004d58e0(local_70,puVar6,*(undefined4 *)(in_ECX + 0x148),
                          s_D__titan_gadtechtree_cpp_00a6cd14,0x819);
    *(undefined4 *)(iVar8 + iVar2 * 4) = *puVar7;
    iVar9 = *(int *)(*(int *)(in_ECX + 0x1b0) + iVar2 * 4);
    piVar3 = (int *)FUN_00424750(iVar9);
  }
  else {
    piVar3 = (int *)FUN_00424750(iVar9);
  }
  if (piVar3 != (int *)0x0) {
    FUN_004d58b0(iVar9);
    FUN_004d4710(0xb);
    piVar4 = (int *)(**(code **)(**(int **)(DAT_00a9e5a0 + 0x50c4) + 0x14))(1);
    if (piVar4 == (int *)0x0) {
      local_4 = local_4 & 0xffffff00;
      FUN_004f31b0();
      local_4 = 2;
      goto LAB_007fb3dc;
    }
    (**(code **)(*piVar4 + 0x6c))(s_ui_orange_00a6cd88,0xffffffff);
    FUN_004d42c0(piVar4);
    (**(code **)(*piVar3 + 4))();
    (**(code **)(*piVar3 + 0x34))(&local_74);
    (**(code **)(*piVar3 + 0x48))();
  }
  iVar2 = param_1;
  iVar8 = FUN_006f8e50(*(undefined4 *)(param_1 + 0x1a8));
  if (iVar8 == 0) {
    local_4 = local_4 & 0xffffff00;
    FUN_004f31b0();
    local_4 = 3;
  }
  else {
    iVar8 = FUN_007f8630(iVar8);
    uVar5 = *(undefined4 *)(*(int *)(in_ECX + 0x188) + iVar8 * 4);
    iVar8 = FUN_00424750(uVar5);
    if (iVar8 == 0) {
LAB_007fb4f5:
      local_4 = local_4 & 0xffffff00;
      FUN_004f31b0();
      local_4 = 0x1b;
      FUN_00679b10();
      local_4 = 0xffffffff;
      FUN_00679b10();
      ExceptionList = pvStack_c;
      return 1;
    }
    FUN_004d58b0(uVar5);
    puVar7 = (undefined4 *)(iVar8 + 0x30);
    puVar10 = auStack_4c;
    for (iVar9 = 8; iVar9 != 0; iVar9 = iVar9 + -1) {
      *puVar10 = *puVar7;
      puVar7 = puVar7 + 1;
      puVar10 = puVar10 + 1;
    }
    local_4._0_1_ = 4;
    iVar8 = FUN_007fb5b0();
    if (iVar8 == -1) {
      local_4._0_1_ = 5;
      FUN_00679b10();
      local_4._0_1_ = 1;
      FUN_00679b10();
      local_4 = (uint)local_4._1_3_ << 8;
      FUN_004f31b0();
      local_4 = 6;
    }
    else {
      FUN_004fbd10();
      local_4 = CONCAT31(local_4._1_3_,7);
      FUN_004f3a10(&param_1,s_techtree_Highlight_d_00a6cd94,iVar8);
      iVar9 = *(int *)(in_ECX + 0x1b0);
      iVar1 = *(int *)(iVar9 + iVar8 * 4);
      if (iVar1 == DAT_00a9d068) {
        if (param_1 == 0) {
          puVar6 = &DAT_00a9d314;
        }
        else {
          puVar6 = *(undefined1 **)(param_1 + 8);
        }
        puVar7 = (undefined4 *)
                 FUN_004d58e0(local_70,puVar6,*(undefined4 *)(in_ECX + 0x148),
                              s_D__titan_gadtechtree_cpp_00a6cd14,0x847);
        *(undefined4 *)(iVar9 + iVar8 * 4) = *puVar7;
        iVar1 = *(int *)(*(int *)(in_ECX + 0x1b0) + iVar8 * 4);
        piVar3 = (int *)FUN_00424750(iVar1);
      }
      else {
        piVar3 = (int *)FUN_00424750(iVar1);
      }
      if (piVar3 != (int *)0x0) {
        FUN_004d58b0(iVar1);
        FUN_004d4710(0xd);
        piVar4 = (int *)(**(code **)(**(int **)(DAT_00a9e5a0 + 0x50c4) + 0x14))(1);
        if (piVar4 == (int *)0x0) {
          local_4._0_1_ = 4;
          FUN_004f31b0();
          local_4._0_1_ = 8;
          FUN_00679b10();
          local_4._0_1_ = 1;
          FUN_00679b10();
          local_4 = (uint)local_4._1_3_ << 8;
          FUN_004f31b0();
          local_4 = 9;
          goto LAB_007fb3dc;
        }
        (**(code **)(*piVar4 + 0x6c))(s_ui_orange_00a6cd88,0xffffffff);
        FUN_004d42c0(piVar4);
        (**(code **)(*piVar3 + 4))();
        uVar5 = FUN_00501160(iStack_3c + -0x20,iStack_38,iStack_3c + -0x1e,iStack_38 + 0xc);
        pvStack_c = (void *)CONCAT31(pvStack_c._1_3_,10);
        (**(code **)(*piVar3 + 0x34))(uVar5);
        uStack_10 = 0xb;
        FUN_00679b10();
        uStack_10 = 7;
        FUN_00679b10();
        (**(code **)(*piVar3 + 0x48))();
      }
      iVar8 = FUN_007fb5b0();
      if (iVar8 == -1) {
        local_4._0_1_ = 4;
        FUN_004f31b0();
        local_4._0_1_ = 0xc;
        FUN_00679b10();
        local_4._0_1_ = 1;
        FUN_00679b10();
        local_4 = (uint)local_4._1_3_ << 8;
        FUN_004f31b0();
        local_4 = 0xd;
      }
      else {
        FUN_004f3a10(&param_1,s_techtree_Highlight_d_00a6cd94,iVar8);
        iVar9 = *(int *)(in_ECX + 0x1b0);
        iVar1 = *(int *)(iVar9 + iVar8 * 4);
        if (iVar1 == DAT_00a9d068) {
          if (param_1 == 0) {
            puVar6 = &DAT_00a9d314;
          }
          else {
            puVar6 = *(undefined1 **)(param_1 + 8);
          }
          puVar7 = (undefined4 *)
                   FUN_004d58e0(local_70,puVar6,*(undefined4 *)(in_ECX + 0x148),
                                s_D__titan_gadtechtree_cpp_00a6cd14,0x86b);
          *(undefined4 *)(iVar9 + iVar8 * 4) = *puVar7;
          iVar1 = *(int *)(*(int *)(in_ECX + 0x1b0) + iVar8 * 4);
          piVar3 = (int *)FUN_00424750(iVar1);
        }
        else {
          piVar3 = (int *)FUN_00424750(iVar1);
        }
        if (piVar3 != (int *)0x0) {
          FUN_004d58b0(iVar1);
          FUN_004d4710(0xd);
          piVar4 = (int *)(**(code **)(**(int **)(DAT_00a9e5a0 + 0x50c4) + 0x14))(1);
          if (piVar4 == (int *)0x0) {
            local_4._0_1_ = 4;
            FUN_004f31b0();
            local_4._0_1_ = 0xe;
            FUN_00679b10();
            local_4._0_1_ = 1;
            FUN_00679b10();
            local_4 = (uint)local_4._1_3_ << 8;
            FUN_004f31b0();
            local_4 = 0xf;
            goto LAB_007fb3dc;
          }
          (**(code **)(*piVar4 + 0x6c))(s_ui_orange_00a6cd88,0xffffffff);
          FUN_004d42c0(piVar4);
          (**(code **)(*piVar3 + 4))();
          uVar5 = FUN_00501160(*(int *)(iVar2 + 0x48) + -0x20,iStack_38 + 0xc,
                               *(int *)(iVar2 + 0x48) + -0x1e,*(undefined4 *)(iVar2 + 0x3c));
          pvStack_c = (void *)CONCAT31(pvStack_c._1_3_,0x10);
          (**(code **)(*piVar3 + 0x34))(uVar5);
          uStack_10 = 0x11;
          FUN_00679b10();
          uStack_10 = 7;
          FUN_00679b10();
          (**(code **)(*piVar3 + 0x48))();
        }
        iVar8 = FUN_007fb5b0();
        if (iVar8 != -1) {
          FUN_004f3a10(&param_1,s_techtree_Highlight_d_00a6cd94,iVar8);
          iVar9 = *(int *)(in_ECX + 0x1b0);
          iVar1 = *(int *)(iVar9 + iVar8 * 4);
          if (iVar1 == DAT_00a9d068) {
            if (param_1 == 0) {
              puVar6 = &DAT_00a9d314;
            }
            else {
              puVar6 = *(undefined1 **)(param_1 + 8);
            }
            puVar7 = (undefined4 *)
                     FUN_004d58e0(local_70,puVar6,*(undefined4 *)(in_ECX + 0x148),
                                  s_D__titan_gadtechtree_cpp_00a6cd14,0x890);
            *(undefined4 *)(iVar9 + iVar8 * 4) = *puVar7;
            iVar1 = *(int *)(*(int *)(in_ECX + 0x1b0) + iVar8 * 4);
            piVar3 = (int *)FUN_00424750(iVar1);
          }
          else {
            piVar3 = (int *)FUN_00424750(iVar1);
          }
          if (piVar3 != (int *)0x0) {
            FUN_004d58b0(iVar1);
            FUN_004d4710(0xd);
            piVar4 = (int *)(**(code **)(**(int **)(DAT_00a9e5a0 + 0x50c4) + 0x14))(1);
            if (piVar4 == (int *)0x0) {
              local_4._0_1_ = 4;
              FUN_004f31b0();
              local_4._0_1_ = 0x14;
              FUN_00679b10();
              local_4._0_1_ = 1;
              FUN_00679b10();
              local_4 = (uint)local_4._1_3_ << 8;
              FUN_004f31b0();
              local_4 = 0x15;
              goto LAB_007fb3dc;
            }
            (**(code **)(*piVar4 + 0x6c))(s_ui_orange_00a6cd88,0xffffffff);
            FUN_004d42c0(piVar4);
            (**(code **)(*piVar3 + 4))();
            iVar8 = *(int *)(iVar2 + 0x48) + -0x20;
            if (iVar8 < iStack_3c + -0x20) {
              uVar5 = FUN_00501160(iVar8,iStack_38 + 0xc,iStack_3c + -0x1e,iStack_38 + 0xe);
              pvStack_c = (void *)CONCAT31(pvStack_c._1_3_,0x16);
              (**(code **)(*piVar3 + 0x34))(uVar5);
              uStack_10 = 0x17;
              FUN_00679b10();
            }
            else {
              uVar5 = FUN_00501160(iStack_3c + -0x20,iStack_38 + 0xc,*(int *)(iVar2 + 0x48) + -0x1e,
                                   iStack_38 + 0xe);
              pvStack_c = (void *)CONCAT31(pvStack_c._1_3_,0x18);
              (**(code **)(*piVar3 + 0x34))(uVar5);
              uStack_10 = 0x19;
              FUN_00679b10();
            }
            uStack_10 = 7;
            FUN_00679b10();
            (**(code **)(*piVar3 + 0x48))();
          }
          local_4._0_1_ = 4;
          FUN_004f31b0();
          local_4._0_1_ = 0x1a;
          FUN_00679b10();
          local_4 = CONCAT31(local_4._1_3_,1);
          FUN_00679b10();
          goto LAB_007fb4f5;
        }
        local_4._0_1_ = 4;
        FUN_004f31b0();
        local_4._0_1_ = 0x12;
        FUN_00679b10();
        local_4._0_1_ = 1;
        FUN_00679b10();
        local_4 = (uint)local_4._1_3_ << 8;
        FUN_004f31b0();
        local_4 = 0x13;
      }
    }
  }
LAB_007fb3dc:
  FUN_00679b10();
  local_4 = 0xffffffff;
  FUN_00679b10();
  ExceptionList = pvStack_c;
  return 0;
}



/* ============================================================
 * Function: FUN_00824b40 @ 0x00824b40 (size=558)
 * Strings: BAIPlanGodPower::update : %s - cast god power | Explore
 * ============================================================ */

undefined1 FUN_00824b40(void)

{
  char cVar1;
  int iVar2;
  int iVar3;
  undefined4 uVar4;
  int *in_ECX;
  undefined4 uVar5;
  undefined4 uVar6;
  undefined4 uVar7;
  undefined4 uVar8;
  undefined4 local_18;
  undefined4 local_14;
  undefined4 local_10;
  undefined1 local_c [12];
  
  FUN_008420b0(local_c,5,0);
  FUN_008420b0(&local_18,5,1);
  iVar2 = FUN_00841c20(4,0);
  if (iVar2 == -1) {
    return 0;
  }
  iVar3 = FUN_00523fc0(*(undefined4 *)(in_ECX[2] + 4));
  if (iVar3 == 0) {
    return 0;
  }
  cVar1 = FUN_00553ac0(local_c);
  if (cVar1 == '\0') {
    return 0;
  }
  cVar1 = FUN_00553ac0(&local_18);
  if (cVar1 != '\0') {
    if (iVar2 == 3) {
      cVar1 = (**(code **)(*in_ECX + 0xa0))();
      if (cVar1 == '\0') {
        return 0;
      }
      FUN_007035d0(in_ECX[2],s_BAIPlanGodPower__update____s___c_00a6f848,in_ECX[1]);
      (**(code **)(*in_ECX + 4))(0);
      return 1;
    }
    if (iVar2 == 10) {
      (**(code **)(*in_ECX + 4))(0x13);
      return 1;
    }
  }
  iVar2 = FUN_00841c20(0x1e,0);
  if (iVar2 == -1) {
    iVar2 = FUN_007f0fc0();
    if (iVar2 == 0) {
      return 0;
    }
    iVar2 = FUN_005bfc80(s_Explore_00a21624,7,in_ECX,0);
    if (iVar2 == 0) {
      return 0;
    }
    iVar3 = *(int *)(in_ECX[2] + 8);
    if (iVar3 == 0) {
      return 0;
    }
    FUN_007f05e0(100);
    FUN_007f1c50(&local_18);
    FUN_00841f90(1,0,0);
    FUN_00841f90(5,0,0);
    FUN_00841f90(0xd,0,1);
    FUN_00842130(0xe,0,local_18,local_14,local_10);
    FUN_007f1d00(*(undefined4 *)(*(int *)(iVar3 + 0xfc) + 8));
    uVar8 = 1;
    uVar7 = 1;
    uVar6 = 1;
    uVar5 = 1;
    uVar4 = FUN_005ccd60(6,0);
    FUN_007f1e40(uVar4,uVar5,uVar6,uVar7,uVar8);
    FUN_007f0610(1,1);
    cVar1 = FUN_00842210(0x1e,&DAT_00af089c,1);
    if (cVar1 == '\0') {
      return 0;
    }
    FUN_00841e10(0x1e,0,*(undefined4 *)(iVar2 + 0xc));
  }
  return 1;
}



/* ============================================================
 * Function: FUN_00824d70 @ 0x00824d70 (size=533)
 * Strings: aiPlanGodPower::update  -- failed to start placement for god power. | aiPlanGodPower::update  -- failed to place god power.
 * ============================================================ */

char FUN_00824d70(void)

{
  char cVar1;
  int iVar2;
  int iVar3;
  undefined4 uVar4;
  int *in_ECX;
  int local_1c;
  undefined4 local_18;
  undefined4 local_14;
  undefined4 local_10;
  undefined1 local_c [12];
  
  local_1c = 0;
  do {
    if ((&DAT_00af0c48)[local_1c] == '\0') {
      iVar2 = FUN_00841c20(0xb,local_1c);
      if (iVar2 == -1) {
        return '\0';
      }
      iVar2 = FUN_005b2080(iVar2);
      if (iVar2 == 0) {
        return '\0';
      }
      iVar3 = *(int *)(iVar2 + 0xc4);
      if (iVar3 == 1) {
        return '\x01';
      }
      if (iVar3 == 4) {
        FUN_007035d0(in_ECX[2],s_aiPlanGodPower__update____failed_00a6f878);
        return '\0';
      }
      if (iVar3 == 3) {
        FUN_007035d0(in_ECX[2],s_aiPlanGodPower__update____failed_00a6f9a0);
        return '\0';
      }
      if (iVar3 == 2) {
        iVar3 = FUN_00505fe0(*(undefined4 *)(iVar2 + 0xd0));
        if (iVar3 == 0) {
LAB_00824f63:
          FUN_00817390(*(undefined4 *)(iVar2 + 0xc0));
          return '\0';
        }
        local_18 = DAT_00a6f9d8;
        local_14 = DAT_00a6f9dc;
        local_10 = DAT_00a6f9e0;
        FUN_0063dee0(local_c,&DAT_00a6f9d8);
        cVar1 = (**(code **)(**(int **)(DAT_00a9d244 + 0x140) + 0x2c))
                          (*(undefined4 *)(iVar2 + 0xd0),*(undefined4 *)(in_ECX[2] + 4),
                           (undefined4 *)(iVar2 + 0x60),&local_18,local_c,2,5,0);
        if (cVar1 == '\0') goto LAB_00824f63;
        FUN_00842130(5,local_1c,*(undefined4 *)(iVar2 + 0x60),*(undefined4 *)(iVar2 + 100),
                     *(undefined4 *)(iVar2 + 0x68));
        (&DAT_00af0c48)[local_1c] = 1;
      }
    }
    local_1c = local_1c + 1;
    if (1 < local_1c) {
      cVar1 = (**(code **)(*in_ECX + 0xa0))();
      uVar4 = FUN_00841c20(0xb,0);
      FUN_00817390(uVar4);
      uVar4 = FUN_00841c20(0xb,1);
      FUN_00817390(uVar4);
      DAT_00af0c48 = 0;
      DAT_00af0c49 = 0;
      if (cVar1 != '\0') {
        (**(code **)(*in_ECX + 4))(1);
      }
      return cVar1;
    }
  } while( true );
}



/* ============================================================
 * Function: FUN_00924e80 @ 0x00924e80 (size=4367)
 * Strings: kbTechTreeGetNumberMatrixUnitTypeIDs | Syscall config error - Unable to add the '%s' syscall. | int kbTechTreeGetNumberMatrixUnitTypeIDs( void ): Returns the number of matrix unit type IDs. | kbTechTreeGetMatrixUnitTypeIDByIndex | Syscall config error - Unable to add integer parm %d for syscall '%s'. | int kbTechTreeGetMatrixUnitTypeIDByIndex( int index ): Returns the matrix unit typeID at the given index. | kbTechTreeGetTotalUnitIDsByMatrix | kbTechTreeGetUnitIDByMatrixIndex | kbTechTreeGetTotalUnitIDsByFunction | kbTechTreeGetUnitIDTypeByFunctionIndex | kbTechTreeGetNumberDropsiteUnitIDsByResource | kbTechTreeClearDropsiteUnitIDsByResource
 * ============================================================ */

undefined4 FUN_00924e80(int param_1)

{
  char cVar1;
  undefined4 uVar2;
  
  if (param_1 == 0) {
    return 0;
  }
  cVar1 = FUN_0059be80(s_kbTechTreeGetNumberMatrixUnitTyp_00a88310,FUN_009244c0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetNumberMatrixUnitTyp_00a88310);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetNumberMatrixUni_00a882b0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetMatrixUnitTypeIDByI_00a88288,&LAB_009244d0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetMatrixUnitTypeIDByI_00a88288);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetMatrixUnitTypeI_00a8821c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetTotalUnitIDsByMatri_00a881f8,&LAB_00924540,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetTotalUnitIDsByMatri_00a881f8);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetTotalUnitIDsByM_00a88148);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetUnitIDByMatrixIndex_00a88124,&LAB_00924560,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetUnitIDByMatrixIndex_00a88124);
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
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetUnitIDByMatrixI_00a88070);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetTotalUnitIDsByFunct_00a8804c,&LAB_00924590,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetTotalUnitIDsByFunct_00a8804c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetTotalUnitIDsByF_00a87fc8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetUnitIDTypeByFunctio_00a87fa0,&LAB_009245b0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetUnitIDTypeByFunctio_00a87fa0);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetUnitIDTypeByFun_00a87f0c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetNumberDropsiteUnitI_00a87edc,&LAB_009245d0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetNumberDropsiteUnitI_00a87edc);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetNumberDropsiteU_00a87e48);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeClearDropsiteUnitIDsBy_00a87e1c,&LAB_009245f0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeClearDropsiteUnitIDsBy_00a87e1c);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_bool_kbTechTreeClearDropsiteUnit_00a87da0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeAddDropsiteUnitIDByRes_00a87d78,&LAB_00924610,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeAddDropsiteUnitIDByRes_00a87d78);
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
  cVar1 = FUN_0059c210(s_bool_kbTechTreeAddDropsiteUnitID_00a87cf8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetDropsiteUnitIDByRes_00a87cd0,&LAB_00924630,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetDropsiteUnitIDByRes_00a87cd0);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetDropsiteUnitIDB_00a87c3c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetUnitIDByTrain_00a87c20,&LAB_00924650,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetUnitIDByTrain_00a87c20);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetUnitIDByTrain__i_00a87b98);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetNumberTrainProtos_00a87b78,&LAB_00924670,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetNumberTrainProtos_00a87b78);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetNumberTrainProt_00a87b00);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetUnitIDByTrainIndex_00a87ae0,&LAB_009246a0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetUnitIDByTrainIndex_00a87ae0);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetUnitIDByTrainIn_00a87a44);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetNumberObtainProtos_00a87a24,&LAB_009246c0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetNumberObtainProtos_00a87a24);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetNumberObtainPro_00a879a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetUnitIDByObtainIndex_00a87984,&LAB_009246f0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetUnitIDByObtainIndex_00a87984);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetUnitIDByObtainI_00a878e4);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbGetTechName_00a878d4,&LAB_00924710,0x10);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_kbGetTechName_00a878d4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_string_kbGetTechName__int_techID_00a8788c);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbGetProtoUnitName_00a87878,&LAB_00924760,0x10);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_kbGetProtoUnitName_00a87878);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_string_kbGetProtoUnitName__int_p_00a87820);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbGetUnitBaseTypeID_00a8780c,&LAB_00924780,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_kbGetUnitBaseTypeID_00a8780c)
    ;
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbGetUnitBaseTypeID__int_uni_00a877bc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbGetUnitTypeName_00a877a8,&LAB_009247d0,0x10);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_kbGetUnitTypeName_00a877a8);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_string_kbGetUnitTypeName__int_un_00a87758);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetUnitUpgradeTechTota_00a87734,&LAB_00924820,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetUnitUpgradeTechTota_00a87734);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetUnitUpgradeTech_00a876bc);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetUnitUpgradeTech_00a8769c,&LAB_00924840,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetUnitUpgradeTech_00a8769c);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetUnitUpgradeTech_00a87628);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetCheapestUnitUpgrade_00a87604,&LAB_00924860,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetCheapestUnitUpgrade_00a87604);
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
  cVar1 = FUN_0059c030(0);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb2c,0,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetCheapestUnitUpg_00a87560);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetRandomUnitUpgrade_00a87540,&LAB_009249f0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetRandomUnitUpgrade_00a87540);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetRandomUnitUpgra_00a87518);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeIsMinorGod_00a87500,&LAB_00924a30,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,s_kbTechTreeIsMinorGod_00a87500
                );
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_bool_kbTechTreeIsMinorGod__int_t_00a874a8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetGPTechID_00a87490,&LAB_00924a50,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetGPTechID_00a87490);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetGPTechID__int_m_00a87424);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeAddMinorGodPref_00a87408,&LAB_00924aa0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeAddMinorGodPref_00a87408);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_bool_kbTechTreeAddMinorGodPref__i_00a873a0);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeRemoveMinorGodPref_00a87380,&LAB_00924bb0,8);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeRemoveMinorGodPref_00a87380);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_bool_kbTechTreeRemoveMinorGodPre_00a87318);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetMinorGodMythUnitTot_00a872f4,&LAB_00924cc0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetMinorGodMythUnitTot_00a872f4);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c010(0xffffffff);
  if (cVar1 == '\0') {
    uVar2 = FUN_0059c390();
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009fea54,0xffffffff,uVar2);
    FUN_0059c3b0();
  }
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetMinorGodMythUni_00a87270);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetMinorGodMythUnitByI_00a87248,&LAB_00924d50,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetMinorGodMythUnitByI_00a87248);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetMinorGodMythUni_00a871d8);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  cVar1 = FUN_0059be80(s_kbTechTreeGetMinorGodChoices_00a871b8,FUN_00924df0,2);
  if (cVar1 == '\0') {
    FUN_0059dbc0(param_1,s_Syscall_config_error___Unable_to_009feb70,
                 s_kbTechTreeGetMinorGodChoices_00a871b8);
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
  cVar1 = FUN_0059c210(s_int_kbTechTreeGetMinorGodChoices_00a87128);
  if (cVar1 == '\0') {
    FUN_0059c3b0();
  }
  FUN_0059c270();
  return 1;
}



