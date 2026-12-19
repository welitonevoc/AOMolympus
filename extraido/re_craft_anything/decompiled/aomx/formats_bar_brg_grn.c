// Auto-decompiled by Ghidra 12.1.4 ARM64 | Program: aomxnocd.exe | Subsystem: formats_bar_brg_grn

/* ============================================================
 * Function: FUN_00462dd0 @ 0x00462dd0 (size=7832)
 * Strings: Software\Microsoft\Microsoft Games\Age of Mythology Expansion Pack\1.0 | textures2.bar | textures\ | textures.bar | models2.bar | models\ | models.bar | anim2.bar | anim\ | data2.bar | data\ | sounds2.bar
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4
FUN_00462dd0(undefined4 param_1,undefined4 param_2,char *param_3,undefined4 param_4,
            undefined4 param_5,undefined4 param_6,undefined4 param_7,undefined4 param_8,
            undefined4 param_9,undefined4 param_10)

{
  undefined1 uVar1;
  char cVar2;
  char cVar3;
  undefined4 uVar4;
  undefined4 uVar5;
  HRESULT HVar6;
  undefined4 *puVar7;
  int iVar8;
  DWORD DVar9;
  int *piVar10;
  char *pcVar11;
  char *pcVar12;
  undefined1 *puVar13;
  int iVar14;
  uint uVar15;
  int iVar16;
  int iVar17;
  undefined4 *local_38c;
  undefined1 local_388 [4];
  undefined1 local_384 [4];
  undefined1 local_380 [4];
  undefined1 local_37c [11];
  char local_371 [5];
  uint uStack_36c;
  undefined1 local_366;
  undefined1 local_365;
  int iStack_364;
  int iStack_360;
  DWORD local_35c;
  int local_358;
  int local_354;
  int local_350;
  uint auStack_34c [2];
  undefined1 local_344 [4];
  undefined1 local_340 [4];
  char acStack_33c [296];
  undefined1 local_214 [520];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0096d309;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  cVar2 = FUN_00462cd0();
  if (cVar2 == '\0') {
    ExceptionList = local_c;
    return 0;
  }
  timeBeginPeriod(1);
  local_35c = timeGetTime();
  FUN_004fbd40();
  local_4 = 0;
  uVar4 = FUN_004fcc40();
  FUN_0067bad0(0xffffffff,uVar4);
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  FUN_004cce70();
  FUN_006b7ef0(&LAB_00462380,0,0);
  FUN_006b7f10(&LAB_004623d0,0,0);
  FUN_004fbd10();
  local_4 = 1;
  FUN_004fbd10();
  local_4._0_1_ = 2;
  FUN_004fbd10();
  local_4._0_1_ = 3;
  FUN_004fbd10();
  local_4._0_1_ = 4;
  FUN_00464fc0(local_388,local_37c,param_5,param_6,local_384);
  FUN_004fcc30();
  cVar2 = FUN_00464ca0(param_2,param_4,param_7,param_8,param_9,param_10);
  if (cVar2 == '\0') {
    FUN_004624d0();
    local_4._0_1_ = 3;
    thunk_FUN_004fd150();
    local_4._0_1_ = 2;
    thunk_FUN_004fd150();
    local_4 = CONCAT31(local_4._1_3_,1);
    thunk_FUN_004fd150();
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
    ExceptionList = local_c;
    return 0;
  }
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 5;
  FUN_005186c0(uVar4,u_textures__00a0dfac,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 6;
  FUN_005186c0(uVar4,u_textures__00a0dfac,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 7;
  FUN_005186c0(uVar4,u_models__00a0df80,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 8;
  FUN_005186c0(uVar4,u_models__00a0df80,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 9;
  FUN_005186c0(uVar4,u_anim__00a0df5c,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 10;
  FUN_005186c0(uVar4,u_data__00a0df44,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 0xb;
  FUN_005186c0(uVar4,u_sound__00a0df28,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 0xc;
  FUN_005186c0(uVar4,u_sound__00a0df28,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 0xd;
  FUN_005186c0(uVar4,u_startup__00a0def4,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 0xe;
  FUN_005186c0(uVar4,u_scenario__00a0ded0,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 0xf;
  FUN_005186c0(uVar4,u_scenario__00a0ded0,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 0x10;
  FUN_005186c0(uVar4,u_god_powers__00a0de98,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  uVar4 = FUN_004fbd60();
  local_4._0_1_ = 0x11;
  FUN_005186c0(uVar4,u_ppdata__00a0de7c,param_5);
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  FUN_00465c20();
  FUN_004fcc30();
  FUN_004fcf40();
  FUN_004fcc30();
  FUN_004fcf40();
  FUN_004fbd10();
  local_4._0_1_ = 0x12;
  FUN_004fbdf0();
  FUN_004fc350();
  FUN_00519460(local_380,0);
  FUN_004fc350();
  FUN_00519460(local_380,0);
  local_358 = 0;
  local_354 = 0;
  FUN_0067b840(local_344,local_340,&local_358);
  if ((local_358 == 4) && ((local_354 == 10 || (local_354 == 0x5a)))) {
    DAT_00a9f709 = 1;
    local_371[0] = '\x01';
  }
  else {
    DAT_00a9f709 = 0;
    local_371[0] = '\0';
  }
  FUN_00659c10(local_214,0x104,u__sRTS3mmlog_txt_00a0de24);
  FUN_007a1070(&LAB_00462b00,0);
  FUN_004fbd60();
  local_4._0_1_ = 0x13;
  uVar4 = FUN_004fcc30();
  uVar5 = FUN_004fcc30();
  FUN_004d0770(uVar5,uVar4);
  local_4 = CONCAT31(local_4._1_3_,0x12);
  thunk_FUN_004fd150();
  FUN_005459f0();
  FUN_005459f0();
  local_350 = 0;
  local_365 = 0;
  local_366 = 0;
  FUN_005401e0(&local_350,&local_365,&local_366);
  if (local_350 == 0) {
    FUN_005401e0(2,0,0);
  }
  FUN_004661c0();
  FUN_00465c20();
  FUN_004fbd40();
  local_4._0_1_ = 0x14;
  FUN_004fcc30();
  cVar2 = FUN_006b6680(DAT_00a9bf50,DAT_00a9bf6c,0xb1,0,0x403,0x402,0x406,0x407);
  local_4._0_1_ = 0x12;
  thunk_FUN_004fd150();
  if (cVar2 == '\0') {
    FUN_004624d0();
    local_4._0_1_ = 4;
    thunk_FUN_004fd150();
    local_4._0_1_ = 3;
    thunk_FUN_004fd150();
    local_4._0_1_ = 2;
    thunk_FUN_004fd150();
    local_4 = CONCAT31(local_4._1_3_,1);
    thunk_FUN_004fd150();
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
    ExceptionList = local_c;
    return 0;
  }
  HVar6 = CoInitialize((LPVOID)0x0);
  if (HVar6 < 0) {
    FUN_004623f0();
    FUN_004624d0();
    local_4._0_1_ = 4;
    thunk_FUN_004fd150();
    local_4._0_1_ = 3;
    thunk_FUN_004fd150();
    local_4._0_1_ = 2;
    thunk_FUN_004fd150();
    local_4 = CONCAT31(local_4._1_3_,1);
    thunk_FUN_004fd150();
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
    ExceptionList = local_c;
    return 0;
  }
  uVar4 = FUN_004fcc30();
  FUN_006b6390(uVar4);
  FUN_006b5bb0(&LAB_00462bf0);
  FUN_006b5bc0(&LAB_00462ca0);
  FUN_006b5ba0(&LAB_00462350);
  FUN_006b5b60(&LAB_00462360);
  FUN_006b5b70(&LAB_00462370);
  DAT_00a9bf50 = param_1;
  _DAT_00a9bf48 = param_1;
  FUN_00465c20();
  DAT_00a9bf70 = (*(code *)PTR_FUN_00a9a094)(0);
  puVar7 = (undefined4 *)FUN_00401080();
  local_4._0_1_ = 0x15;
  local_38c = puVar7;
  if (puVar7 == (undefined4 *)0x0) {
    _DAT_00a9a19c = (undefined4 *)0x0;
  }
  else {
    FUN_004fd390();
    *puVar7 = &PTR_FUN_00999a98;
    _DAT_00a9a19c = puVar7;
  }
  local_4._0_1_ = 0x12;
  DAT_00a9e5a0 = _DAT_00a9a19c;
  DAT_00aa974c = _DAT_00a9a19c;
  puVar7 = (undefined4 *)FUN_00401080();
  local_4._0_1_ = 0x16;
  local_38c = puVar7;
  if (puVar7 == (undefined4 *)0x0) {
    DAT_00aa1ebc = (undefined4 *)0x0;
  }
  else {
    FUN_00594fe0();
    *puVar7 = &PTR_LAB_00999a4c;
    DAT_00aa1ebc = puVar7;
  }
  local_4._0_1_ = 0x12;
  uVar1 = (undefined1)local_4;
  local_4._0_1_ = 0x12;
  if (DAT_00aa1ebc == (undefined4 *)0x0) {
    (*(code *)PTR_FUN_00a9a0a4)(0,u_Failed_to_create_Config_system_00a0dd88,u_Error_00a0ddc8,0x10);
    FUN_004624d0();
    local_4._0_1_ = 4;
    thunk_FUN_004fd150();
    local_4._0_1_ = 3;
    thunk_FUN_004fd150();
    local_4._0_1_ = 2;
    thunk_FUN_004fd150();
    local_4 = CONCAT31(local_4._1_3_,1);
    thunk_FUN_004fd150();
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
    ExceptionList = local_c;
    return 0;
  }
  local_4._0_1_ = uVar1;
  FUN_00465c20();
  puVar7 = DAT_00aa1ebc;
  iVar8 = DAT_00aa1ebc[0xb];
  if (((iVar8 + 1 <= (int)DAT_00aa1ebc[0xc]) || (*(char *)((int)DAT_00aa1ebc + 0x35) == '\0')) &&
     (cVar2 = FUN_0055d570(iVar8 + 1,0), cVar2 != '\0')) {
    iVar14 = puVar7[10];
    *(undefined **)(iVar14 + iVar8 * 8) = &DAT_00a48148;
    *(undefined4 *)(iVar14 + 4 + iVar8 * 8) = 0x7f;
  }
  puVar7 = DAT_00aa1ebc;
  iVar8 = DAT_00aa1ebc[0xb];
  if (((iVar8 + 1 <= (int)DAT_00aa1ebc[0xc]) || (*(char *)((int)DAT_00aa1ebc + 0x35) == '\0')) &&
     (cVar2 = FUN_0055d570(iVar8 + 1,0), cVar2 != '\0')) {
    iVar14 = puVar7[10];
    *(undefined **)(iVar14 + iVar8 * 8) = &DAT_00a31ee8;
    *(undefined4 *)(iVar14 + 4 + iVar8 * 8) = 0x10e;
  }
  puVar7 = DAT_00aa1ebc;
  iVar8 = DAT_00aa1ebc[0xb];
  if (((iVar8 + 1 <= (int)DAT_00aa1ebc[0xc]) || (*(char *)((int)DAT_00aa1ebc + 0x35) == '\0')) &&
     (cVar2 = FUN_0055d570(iVar8 + 1,0), cVar2 != '\0')) {
    iVar14 = puVar7[10];
    *(undefined **)(iVar14 + iVar8 * 8) = &DAT_009e8638;
    *(undefined4 *)(iVar14 + 4 + iVar8 * 8) = 0x25;
  }
  FUN_00595150();
  iVar8 = *(int *)(*(int *)(DAT_00aa1ebc[0xf] + 0x1f8) + 0x14c);
  if (((iVar8 == -1) || (iVar8 = DAT_00aa1ebc[2] + iVar8 * 0x24, iVar8 == 0)) ||
     ((*(byte *)(iVar8 + 0x18) & 8) != 0)) {
    FUN_00500130();
    FUN_004fcc30();
    FUN_004fcf40();
  }
  iVar8 = *(int *)(*(int *)(DAT_00aa1ebc[0xf] + 0x174) + 0x14c);
  if (iVar8 == -1) {
    DAT_00a9f708 = false;
  }
  else {
    iVar8 = DAT_00aa1ebc[2] + iVar8 * 0x24;
    if (iVar8 == 0) {
      DAT_00a9f708 = false;
    }
    else {
      DAT_00a9f708 = (*(byte *)(iVar8 + 0x18) & 8) == 0;
    }
  }
  FUN_00465c20();
  FUN_006b5b30();
  local_38c = (undefined4 *)FUN_00401080();
  local_4._0_1_ = 0x17;
  if (local_38c == (undefined4 *)0x0) {
    DAT_00a9aa3c = (int *)0x0;
  }
  else {
    DAT_00a9aa3c = (int *)FUN_0043f890();
  }
  local_4._0_1_ = 0x12;
  uVar1 = (undefined1)local_4;
  local_4._0_1_ = 0x12;
  DAT_00a9d244 = DAT_00a9aa3c;
  if (DAT_00a9aa3c == (int *)0x0) goto LAB_00463f01;
  FUN_00500100();
  FUN_00500130();
  FUN_004ffef0();
  strncpy((char *)(DAT_00a9aa3c + 0xf3),s_textures_txt_00a0dd5c,0x104);
  cVar2 = local_371[0];
  if ((local_371[0] == '\0') &&
     ((((iVar8 = *(int *)(*(int *)(DAT_00aa1ebc[0xf] + 0x1f8) + 0x14c), iVar8 == -1 ||
        (iVar8 = DAT_00aa1ebc[2] + iVar8 * 0x24, iVar8 == 0)) ||
       ((*(byte *)(iVar8 + 0x18) & 8) != 0)) && (iVar8 = FUN_00465fb0(), iVar8 == 0)))) {
    FUN_004fbd10();
    local_4._0_1_ = 0x18;
    FUN_004fc090();
    FUN_004fcc30();
    DVar9 = GetLastError();
    FUN_0064ee20(0,DVar9);
    FUN_004624d0();
    local_4._0_1_ = 0x12;
    thunk_FUN_004fd150();
    goto LAB_00463f0e;
  }
  local_38c = (undefined4 *)FUN_00401080();
  local_4._0_1_ = 0x19;
  if (local_38c == (undefined4 *)0x0) {
    DAT_00aa9584 = 0;
  }
  else {
    DAT_00aa9584 = FUN_0064eee0();
  }
  local_4._0_1_ = 0x12;
  if (DAT_00aa9584 == 0) {
    (*(code *)PTR_FUN_00a9a0a4)(0,u_Failed_to_create_log_manager_obj_00a0dd14,u_Error_00a0ddc8,0x10)
    ;
  }
  else {
    iVar8 = *(int *)(*(int *)(DAT_00aa1ebc[0xf] + 0x63c) + 0x14c);
    if (((iVar8 == -1) || (iVar8 = DAT_00aa1ebc[2] + iVar8 * 0x24, iVar8 == 0)) ||
       ((*(byte *)(iVar8 + 0x18) & 8) != 0)) {
      iVar8 = *(int *)(*(int *)(DAT_00aa1ebc[0xf] + 0x640) + 0x14c);
      if (((iVar8 == -1) || (iVar8 = DAT_00aa1ebc[2] + iVar8 * 0x24, iVar8 == 0)) ||
         ((*(byte *)(iVar8 + 0x18) & 8) != 0)) {
        uVar4 = 0;
      }
      else {
        uVar4 = 1;
      }
    }
    else {
      uVar4 = 2;
    }
    iVar8 = FUN_0064f470(s_RTS3banglog_txt_00a0dd04,uVar4,0,0,0x100000000);
    if (iVar8 < 0) {
      FUN_004fbd10();
      local_4._0_1_ = 0x1a;
      FUN_004fc090();
      FUN_004fcc30();
      DVar9 = GetLastError();
      FUN_0064ee20(0,DVar9);
      FUN_004624d0();
      local_4._0_1_ = 0x12;
      thunk_FUN_004fd150();
      goto LAB_00463f0e;
    }
    FUN_0064f2a0(s_default_00a09744,0,0,1,0,0);
    FUN_0064f2a0(s_ERROR_00a0dcfc,0,0,1,1,1);
    FUN_00465c20();
    local_38c = (undefined4 *)FUN_00401080();
    local_4._0_1_ = 0x1b;
    if (local_38c == (undefined4 *)0x0) {
      DAT_00aaa058 = 0;
    }
    else {
      DAT_00aaa058 = FUN_00670b30();
    }
    local_4._0_1_ = 0x12;
    uVar1 = (undefined1)local_4;
    if (((DAT_00aaa058 != 0) && (cVar3 = FUN_00670bb0(), uVar1 = (undefined1)local_4, cVar3 != '\0')
        ) && (cVar3 = FUN_00670d40(s_Last_fifteen_seconds_00a0dc84,1,15000,0),
             uVar1 = (undefined1)local_4, cVar3 != '\0')) {
      _control87(0x9001f,0xfffff);
      FUN_00668a40();
      FUN_004e9a50();
      FUN_00465c20();
      puVar7 = (undefined4 *)__p___argv();
      stat(*(undefined4 *)*puVar7);
      piVar10 = DAT_00a9aa3c;
      uVar4 = FUN_004fcc40();
      FUN_00659bb0(piVar10 + 0x134,0x104,&DAT_00a052bc,uVar4);
      cVar3 = FUN_004fda10(param_1,DAT_00a9bf6c);
      uVar1 = (undefined1)local_4;
      if (cVar3 != '\0') {
        FUN_006672e0();
        iVar8 = *(int *)(*(int *)(DAT_00aa1ebc[0xf] + 0x68c) + 0x14c);
        if (((iVar8 == -1) || (iVar8 = DAT_00aa1ebc[2] + iVar8 * 0x24, iVar8 == 0)) ||
           ((*(byte *)(iVar8 + 0x18) & 8) != 0)) {
          FUN_004fcc30();
          FUN_004659b0();
        }
        FUN_00465c20();
        cVar3 = (**(code **)(*DAT_00a9aa3c + 0x130))();
        uVar1 = (undefined1)local_4;
        if (((cVar3 != '\0') && (DAT_00a9d244[0x371] != 0)) &&
           (cVar3 = (**(code **)(*DAT_00a9d244 + 4))(), uVar1 = (undefined1)local_4, cVar3 != '\0'))
        {
          iVar8 = FUN_00465260(param_7,param_8,param_9);
          if (iVar8 < 0) {
            FUN_004624d0();
            local_4._0_1_ = 4;
            thunk_FUN_004fd150();
            local_4._0_1_ = 3;
            thunk_FUN_004fd150();
            local_4._0_1_ = 2;
            thunk_FUN_004fd150();
            local_4 = CONCAT31(local_4._1_3_,1);
            thunk_FUN_004fd150();
            local_4 = 0xffffffff;
            thunk_FUN_004fd150();
            ExceptionList = local_c;
            return 0;
          }
          FUN_00465c20();
          FUN_004657c0();
          if (iVar8 == 0) {
            FUN_004fbd10();
            local_4._0_1_ = 0x1c;
            FUN_00675240(&uStack_36c,auStack_34c);
            FUN_004fbd10();
            local_4._0_1_ = 0x1d;
            FUN_004fbd80();
            local_4._0_1_ = 0x1e;
            FUN_004fbd80();
            local_4._0_1_ = 0x1f;
            FUN_004fcf80();
            FUN_004fcf80();
            FUN_004fcf80();
            FUN_004fcc30();
            FUN_004623f0();
            FUN_004624d0();
            local_4._0_1_ = 0x1e;
            thunk_FUN_004fd150();
            local_4._0_1_ = 0x1d;
            thunk_FUN_004fd150();
            local_4._0_1_ = 0x1c;
            thunk_FUN_004fd150();
            local_4._0_1_ = 0x12;
            thunk_FUN_004fd150();
            local_4._0_1_ = 4;
            thunk_FUN_004fd150();
            local_4._0_1_ = 3;
            thunk_FUN_004fd150();
            local_4._0_1_ = 2;
            thunk_FUN_004fd150();
            local_4 = CONCAT31(local_4._1_3_,1);
            thunk_FUN_004fd150();
            local_4 = 0xffffffff;
            thunk_FUN_004fd150();
            ExceptionList = local_c;
            return 0;
          }
          FUN_004268f0(DAT_00aa3284,0);
          cVar3 = (**(code **)(*DAT_00a9d244 + 8))();
          uVar1 = (undefined1)local_4;
          if (cVar3 != '\0') {
            FUN_00465c20();
            auStack_34c[0] = FUN_00401080();
            local_4._0_1_ = 0x20;
            if (auStack_34c[0] == 0) {
              DAT_00aa3384 = (int *)0x0;
            }
            else {
              DAT_00aa3384 = (int *)FUN_00667550();
            }
            local_4 = CONCAT31(local_4._1_3_,0x12);
            DAT_00aa975c = DAT_00aa3384;
            if (cVar2 == '\0') {
              FUN_0063d5e0(0,0x79);
              FUN_0063d5e0(1,0x76);
              FUN_0063d5e0(2,0x77);
              FUN_0063d5e0(3,0x78);
              FUN_0063d5e0(4,0x7a);
              FUN_0063d5e0(9,0x7b);
              FUN_0063d5e0(8,0x75);
              FUN_0063d5e0(7,0x7c);
              FUN_0063d5e0(5,0x91);
              FUN_0063d5e0(6,0xa6);
              FUN_0063d5e0(10,0x83);
              FUN_0063d5e0(0xc,0x86);
              FUN_0063d5e0(0xd,0xa5);
              FUN_0063d5e0(0xf,0x94);
              FUN_0063d5e0(0x10,0x95);
              FUN_0063d5e0(0x11,0x90);
              FUN_0063d5e0(0x12,0x8e);
              FUN_0063d5e0(0x13,0x8f);
              FUN_0063d5e0(0x14,0x92);
              FUN_0063d5e0(0x15,0x93);
              FUN_0063d5e0(0x16,0x96);
              FUN_0063d5e0(0x17,0x98);
              FUN_0063d5e0(0x18,0x97);
              FUN_0063d5e0(0x19,0x9b);
              FUN_0063d5e0(0x1a,0xac);
              FUN_0063d5e0(0x1b,0xad);
              FUN_0063d5e0(0x1c,0xab);
              FUN_0063d5e0(0x1d,0xb4);
              FUN_0063d5e0(0x1e,0x408);
              FUN_0063d5e0(0x1f,0xb5);
              FUN_0063d5e0(0x20,0xb6);
              FUN_0063d5e0(0x21,0xbd);
              FUN_0063d5e0(0x22,0xbc);
              FUN_0063d5e0(0xe,0xbb);
              uVar4 = 0x40a;
            }
            else {
              FUN_0063d5e0(0,0xc0);
              FUN_0063d5e0(1,0xc2);
              FUN_0063d5e0(2,0xc4);
              FUN_0063d5e0(3,0xd5);
              FUN_0063d5e0(4,0xf9);
              FUN_0063d5e0(9,0xfa);
              FUN_0063d5e0(8,0xc1);
              FUN_0063d5e0(7,0xfb);
              FUN_0063d5e0(5,0xe6);
              FUN_0063d5e0(6,0xff);
              FUN_0063d5e0(10,0x83);
              FUN_0063d5e0(0xc,0xd7);
              FUN_0063d5e0(0xd,0xe8);
              FUN_0063d5e0(0xf,0xe7);
              FUN_0063d5e0(0x10,0xeb);
              FUN_0063d5e0(0x11,0xec);
              FUN_0063d5e0(0x12,0xc3);
              FUN_0063d5e0(0x13,0xf2);
              FUN_0063d5e0(0x14,200);
              FUN_0063d5e0(0x15,0xc5);
              FUN_0063d5e0(0x16,0xed);
              FUN_0063d5e0(0x17,0xf1);
              FUN_0063d5e0(0x18,0xee);
              FUN_0063d5e0(0x19,0xfc);
              FUN_0063d5e0(0x1a,0xda);
              FUN_0063d5e0(0x1b,0xe4);
              FUN_0063d5e0(0x1c,0xd9);
              FUN_0063d5e0(0x1d,0xe5);
              FUN_0063d5e0(0x1e,0x409);
              FUN_0063d5e0(0x1f,0xd6);
              FUN_0063d5e0(0x20,0xd8);
              FUN_0063d5e0(0x21,0xe9);
              FUN_0063d5e0(0x22,199);
              FUN_0063d5e0(0xe,0xf6);
              uVar4 = 0x40b;
            }
            FUN_0063d5e0(0x23,uVar4);
            (**(code **)(*DAT_00aa3384 + 4))();
            DVar9 = timeGetTime();
            FUN_0068f140(DVar9,s_D__rts3_amain_cpp_00a0da60,0x6bc);
            FUN_00465c20();
            FUN_004268f0(DAT_00aa3284,0);
            (**(code **)(*DAT_00a9d244 + 0x80))();
            FUN_004268f0(DAT_00aa3284,0);
            (**(code **)(*DAT_00a9d244 + 0x88))();
            FUN_004268f0(DAT_00aa3284,0);
            (**(code **)(*DAT_00a9d244 + 0x84))();
            if (DAT_00a9d244[0x51] != 0) {
              FUN_0058a810();
            }
            piVar10 = (int *)FUN_00505f40();
            if (piVar10 != (int *)0x0) {
              (**(code **)(*piVar10 + 0x2c))();
            }
            FUN_004268f0(DAT_00aa3284,0);
            FUN_00447090();
            iVar8 = *(int *)(*(int *)(DAT_00aa1ebc[0xf] + 0x1d4) + 0x14c);
            if (iVar8 == -1) {
              uStack_36c = uStack_36c & 0xffffff00;
            }
            else {
              iVar8 = DAT_00aa1ebc[2] + iVar8 * 0x24;
              if (iVar8 == 0) {
                uStack_36c = (uint)uStack_36c._1_3_ << 8;
              }
              else {
                uStack_36c = CONCAT31(uStack_36c._1_3_,(*(byte *)(iVar8 + 0x18) & 8) == 0);
              }
            }
            FUN_00678510();
            *(undefined1 *)(DAT_00aaa058 + 1) = 0;
            SetFocus(*(HWND *)(DAT_00aa3284 + 0xdc));
            DAT_00a9bf58 = 1;
            *(undefined1 *)(DAT_00a9d244 + 4) = 1;
            FUN_00465c20();
            if (DAT_00a9d244[0x50] == 0) {
              FUN_004fbd10();
              local_4._0_1_ = 0x21;
              FUN_004f38f0();
              FUN_00509b70(1,0);
              local_4 = CONCAT31(local_4._1_3_,0x12);
              FUN_004f31b0();
            }
            if ((param_3 != (char *)0x0) && (pcVar11 = strchr(param_3,0x22), pcVar11 != (char *)0x0)
               ) {
              pcVar12 = strchr(pcVar11 + 1,0x22);
              if (pcVar12 != (char *)0x0) {
                pcVar12 = pcVar12 + (-1 - (int)pcVar11);
                if (0xff < (int)pcVar12) {
                  pcVar12 = (char *)0x100;
                }
                strncpy(acStack_33c,pcVar11 + 1,(size_t)pcVar12);
                acStack_33c[(int)pcVar12] = '\0';
                strlwr(acStack_33c);
                pcVar11 = strstr(acStack_33c,&DAT_00a0d9f8);
                if (pcVar11 == (char *)0x0) {
                  pcVar11 = strstr(acStack_33c,(char *)&PTR_LAB_00a0d9f4);
                  if (pcVar11 == (char *)0x0) goto LAB_0046474e;
                  FUN_004fbd60();
                  local_4._0_1_ = 0x23;
                  (**(code **)(*DAT_00a9d244 + 0x30))(0,&local_38c,0,0,0,0xffffffff,0,0);
                }
                else {
                  FUN_004fbd60();
                  local_4._0_1_ = 0x22;
                  (**(code **)(*DAT_00a9d244 + 0x30))(1,&local_38c,0,0,0,0xffffffff,0,0);
                }
                local_4 = CONCAT31(local_4._1_3_,0x12);
                thunk_FUN_004fd150();
              }
            }
LAB_0046474e:
            iVar8 = *(int *)(*(int *)(DAT_00aa1ebc[0xf] + 0x188) + 0x14c);
            if (((iVar8 != -1) && (iVar8 = DAT_00aa1ebc[2] + iVar8 * 0x24, iVar8 != 0)) &&
               (((*(byte *)(iVar8 + 0x18) & 8) == 0 && (DAT_00a9bf4c != (HWND)0x0)))) {
              SetFocus(DAT_00a9bf4c);
            }
            FUN_004fbd10();
            local_4 = CONCAT31(local_4._1_3_,0x24);
            cVar2 = FUN_005958c0(s_dumpBtx_00a0d9ec,&iStack_364);
            if (cVar2 != '\0') {
              if (iStack_364 == 0) {
                puVar13 = &DAT_00a9d314;
              }
              else {
                puVar13 = *(undefined1 **)(iStack_364 + 8);
              }
              FUN_00659bb0(acStack_33c,0x104,s_textures__s_btx_00a0d9dc,puVar13);
              iVar8 = FUN_006b5120(acStack_33c,1,&iStack_360,local_371);
              if (local_371[0] == '\0') {
                iVar17 = 0;
                iVar14 = iVar8;
                if (0 < iStack_360) {
                  do {
                    if (iStack_364 == 0) {
                      puVar13 = &DAT_00a9d314;
                    }
                    else {
                      puVar13 = *(undefined1 **)(iStack_364 + 8);
                    }
                    FUN_00659bb0(acStack_33c,0x104,s_textures__s_miplevel_d_tga_00a0d99c,puVar13,
                                 iVar17);
                    FUN_006b4700(acStack_33c,iVar14);
                    iVar17 = iVar17 + 1;
                    iVar14 = iVar14 + 0x10;
                  } while (iVar17 < iStack_360);
                }
              }
              else {
                iVar17 = 0;
                iVar14 = iStack_360;
                do {
                  iVar16 = 0;
                  if (0 < iVar14) {
                    do {
                      if (iStack_364 == 0) {
                        puVar13 = &DAT_00a9d314;
                      }
                      else {
                        puVar13 = *(undefined1 **)(iStack_364 + 8);
                      }
                      FUN_00659bb0(acStack_33c,0x104,s_textures__s_face_d_miplevel_d_tg_00a0d9b8,
                                   puVar13,iVar17,iVar16);
                      FUN_006b4700(acStack_33c,(iVar17 * iStack_360 + iVar16) * 0x10 + iVar8);
                      iVar16 = iVar16 + 1;
                      iVar14 = iStack_360;
                    } while (iVar16 < iStack_360);
                  }
                  iVar17 = iVar17 + 1;
                } while (iVar17 < 6);
              }
              if (iVar8 != 0) {
                FUN_004ce1c6(iVar8,0x10,*(undefined4 *)(iVar8 + -4),thunk_FUN_006b2e00);
                FUN_004010a0();
              }
            }
            FUN_00465c20();
            iVar8 = 0;
            if (0 < (int)DAT_00aa1a3c) {
              do {
                iVar14 = *(int *)(DAT_00aa1a38 + iVar8 * 4);
                if (iVar14 != 0) {
                  FUN_004ce1c6(iVar14,0x3c,*(undefined4 *)(iVar14 + -4),FUN_0055db50);
                  FUN_004010a0();
                }
                iVar8 = iVar8 + 1;
              } while (iVar8 < (int)DAT_00aa1a3c);
            }
            iVar8 = DAT_00aa1a38;
            if (DAT_00aa1a40 < 0) {
              DAT_00aa1a40 = 1;
              iVar8 = FUN_00401080();
              if (iVar8 != 0) {
                uVar15 = (0 < (int)DAT_00aa1a3c) - 1 & DAT_00aa1a3c;
                if (DAT_00aa1a38 != 0) {
                  iVar14 = 0;
                  if (0 < (int)uVar15) {
                    do {
                      *(undefined4 *)(iVar8 + iVar14 * 4) =
                           *(undefined4 *)(DAT_00aa1a38 + iVar14 * 4);
                      iVar14 = iVar14 + 1;
                    } while (iVar14 < (int)uVar15);
                  }
                  FUN_004010a0();
                }
                goto LAB_00464991;
              }
            }
            else {
LAB_00464991:
              DAT_00aa1a38 = iVar8;
              DAT_00aa1a3c = 0;
            }
            iVar8 = DAT_00aa1a4c;
            if (DAT_00aa1a54 < 0) {
              DAT_00aa1a54 = 1;
              iVar8 = FUN_00401080();
              if (iVar8 != 0) {
                uVar15 = (0 < (int)DAT_00aa1a50) - 1 & DAT_00aa1a50;
                if (DAT_00aa1a4c != 0) {
                  iVar14 = 0;
                  if (0 < (int)uVar15) {
                    do {
                      *(undefined4 *)(iVar8 + iVar14 * 4) =
                           *(undefined4 *)(DAT_00aa1a4c + iVar14 * 4);
                      iVar14 = iVar14 + 1;
                    } while (iVar14 < (int)uVar15);
                  }
                  FUN_004010a0();
                }
                goto LAB_00464a0f;
              }
            }
            else {
LAB_00464a0f:
              DAT_00aa1a4c = iVar8;
              DAT_00aa1a50 = 0;
            }
            iVar8 = 0;
            if (0 < (int)DAT_00aa1a6c) {
              do {
                iVar14 = *(int *)(DAT_00aa1a68 + iVar8 * 4);
                if (iVar14 != 0) {
                  FUN_004ce1c6(iVar14,8,*(undefined4 *)(iVar14 + -4),&LAB_0055d800);
                  FUN_004010a0();
                }
                iVar8 = iVar8 + 1;
              } while (iVar8 < (int)DAT_00aa1a6c);
            }
            iVar8 = DAT_00aa1a68;
            if (DAT_00aa1a70 < 0) {
              DAT_00aa1a70 = 1;
              iVar8 = FUN_00401080();
              if (iVar8 != 0) {
                uVar15 = (0 < (int)DAT_00aa1a6c) - 1 & DAT_00aa1a6c;
                if (DAT_00aa1a68 != 0) {
                  iVar14 = 0;
                  if (0 < (int)uVar15) {
                    do {
                      *(undefined4 *)(iVar8 + iVar14 * 4) =
                           *(undefined4 *)(DAT_00aa1a68 + iVar14 * 4);
                      iVar14 = iVar14 + 1;
                    } while (iVar14 < (int)uVar15);
                  }
                  FUN_004010a0();
                }
                goto LAB_00464ac8;
              }
            }
            else {
LAB_00464ac8:
              DAT_00aa1a68 = iVar8;
              DAT_00aa1a6c = 0;
            }
            iVar8 = DAT_00aa1a7c;
            if (DAT_00aa1a84 < 0) {
              DAT_00aa1a84 = 1;
              iVar8 = FUN_00401080();
              if (iVar8 == 0) goto LAB_00464b50;
              uVar15 = (0 < (int)DAT_00aa1a80) - 1 & DAT_00aa1a80;
              if (DAT_00aa1a7c != 0) {
                iVar14 = 0;
                if (0 < (int)uVar15) {
                  do {
                    *(undefined4 *)(iVar8 + iVar14 * 4) = *(undefined4 *)(DAT_00aa1a7c + iVar14 * 4)
                    ;
                    iVar14 = iVar14 + 1;
                  } while (iVar14 < (int)uVar15);
                }
                FUN_004010a0();
              }
            }
            DAT_00aa1a7c = iVar8;
            DAT_00aa1a80 = 0;
LAB_00464b50:
            iVar8 = DAT_00aa9584;
            *(char **)(DAT_00aa9584 + 0x8c00) = s_D__rts3_amain_cpp_00a0da60;
            *(undefined4 *)(iVar8 + 0x8c04) = 0x7ed;
            *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
            DVar9 = timeGetTime();
            auStack_34c[0] = DVar9 - local_35c;
            auStack_34c[1] = 0;
            FUN_0064ef60(DAT_00aa9584,s_Game_startup_complete___0_2f_sec_00a0d978,
                         (double)((float)auStack_34c[0] * 0.001));
            iVar8 = DAT_00aa9584;
            *(char **)(DAT_00aa9584 + 0x8c00) = s_D__rts3_amain_cpp_00a0da60;
            *(undefined4 *)(iVar8 + 0x8c04) = 0x7ee;
            *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
            FUN_0064ef60(DAT_00aa9584,s__________________________________00a0d938);
            if (DAT_00aa9584 != 0) {
              FUN_0064f6c0();
            }
            FUN_006b0ea0();
            local_4._0_1_ = 0x12;
            FUN_004f31b0();
            local_4._0_1_ = 4;
            thunk_FUN_004fd150();
            local_4._0_1_ = 3;
            thunk_FUN_004fd150();
            local_4._0_1_ = 2;
            thunk_FUN_004fd150();
            local_4 = CONCAT31(local_4._1_3_,1);
            thunk_FUN_004fd150();
            local_4 = 0xffffffff;
            thunk_FUN_004fd150();
            ExceptionList = local_c;
            return 1;
          }
        }
      }
    }
LAB_00463f01:
    local_4._0_1_ = uVar1;
    FUN_004623f0();
  }
  FUN_004624d0();
LAB_00463f0e:
  local_4._0_1_ = 4;
  thunk_FUN_004fd150();
  local_4._0_1_ = 3;
  thunk_FUN_004fd150();
  local_4._0_1_ = 2;
  thunk_FUN_004fd150();
  local_4 = CONCAT31(local_4._1_3_,1);
  thunk_FUN_004fd150();
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  ExceptionList = local_c;
  return 0;
}



/* ============================================================
 * Function: FUN_00517ea0 @ 0x00517ea0 (size=1519)
 * Strings: *.bar | %s%s | %s%s%s | %s%s%s%s
 * ============================================================ */

/* WARNING: Type propagation algorithm not settling */

char FUN_00517ea0(undefined4 param_1,uint param_2,undefined2 *param_3)

{
  char *pcVar1;
  char cVar2;
  uint uVar3;
  int iVar4;
  wchar_t *pwVar5;
  undefined4 uVar6;
  undefined1 *puVar7;
  wchar_t *_FullPath;
  char *_Str2;
  int iVar8;
  uint *in_ECX;
  char *pcVar9;
  int *piVar10;
  undefined4 *puVar11;
  int iVar12;
  int iVar13;
  wchar_t *_Drive;
  wchar_t *_Filename;
  wchar_t wVar14;
  uint *puVar15;
  wchar_t *_Ext;
  wchar_t awStack_920 [4];
  int *piStack_918;
  wchar_t awStack_914 [256];
  char acStack_714 [256];
  undefined1 local_614 [518];
  undefined2 local_40e;
  wchar_t awStack_40c [256];
  wchar_t awStack_20c [256];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_009778c5;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004fcf20(param_1);
  *in_ECX = param_2;
  uVar3 = FUN_004fcaa0();
  if (uVar3 < 5) {
LAB_00517f13:
    *(undefined1 *)(in_ECX + 9) = 0;
  }
  else {
    iVar4 = FUN_004fcc30();
    iVar4 = wcscmp((wchar_t *)(iVar4 + -10 + uVar3 * 2),u___bar_00a1d398);
    if (iVar4 != 0) goto LAB_00517f13;
    *(undefined1 *)(in_ECX + 9) = 1;
  }
  wVar14 = L'*';
  pwVar5 = (wchar_t *)FUN_004fcc30();
  pwVar5 = wcschr(pwVar5,wVar14);
  if (pwVar5 == (wchar_t *)0x0) {
    wVar14 = L'?';
    pwVar5 = (wchar_t *)FUN_004fcc30();
    pwVar5 = wcschr(pwVar5,wVar14);
    if (pwVar5 != (wchar_t *)0x0) goto LAB_00517f48;
    *(undefined1 *)((int)in_ECX + 0x25) = 0;
  }
  else {
LAB_00517f48:
    *(undefined1 *)((int)in_ECX + 0x25) = 1;
  }
  puVar11 = (undefined4 *)0x0;
  if (((*(char *)((int)in_ECX + 0x25) != '\0') && (DAT_00a9f728 != 0)) &&
     (puVar11 = (undefined4 *)in_ECX[3], puVar11 == (undefined4 *)0x0)) {
    puVar11 = (undefined4 *)FUN_00401080(0x2830);
    if (puVar11 == (undefined4 *)0x0) {
      puVar11 = (undefined4 *)0x0;
    }
    else {
      puVar11[1] = 0;
      puVar11[2] = 0;
      puVar11[3] = 0;
      *(undefined1 *)(puVar11 + 4) = 0;
      *(undefined1 *)((int)puVar11 + 0x11) = 0;
      *puVar11 = &PTR_FUN_00997bd4;
      puVar11[6] = 0;
      puVar11[7] = 0;
      puVar11[8] = 0;
      *(undefined1 *)(puVar11 + 9) = 0;
      *(undefined1 *)((int)puVar11 + 0x25) = 0;
      puVar11[5] = &PTR_FUN_00999bf0;
      local_4 = 2;
      FUN_004ce2ba(puVar11 + 10,0x14,0x200,FUN_00573470,FUN_00735da0);
      puVar11[0xa0a] = 0x7fffffff;
      puVar11[0xa0b] = FUN_0059fbb0;
      uVar3 = 0x80000000;
      iVar4 = 0;
      do {
        if ((uVar3 & 0x200) != 0) break;
        iVar4 = iVar4 + 1;
        uVar3 = uVar3 >> 1;
        puVar11[0xa0a] = (uint)puVar11[0xa0a] >> 1;
      } while (iVar4 < 0x20);
    }
    local_4 = 0xffffffff;
    if (puVar11 == (undefined4 *)0x0) {
      ExceptionList = local_c;
      return '\0';
    }
    in_ECX[3] = (uint)puVar11;
  }
  uVar6 = FUN_004fcc30();
  cVar2 = FUN_00517580(uVar6);
  if (cVar2 == '\0') {
    uVar6 = FUN_004fcc30();
    uVar6 = FUN_004fcc30(uVar6);
    FUN_00659c10(local_614,0x104,u__s_s_00a0e2f4,uVar6);
    puVar15 = in_ECX + 10;
    local_40e = 0;
    puVar7 = local_614;
  }
  else {
    puVar15 = in_ECX + 10;
    puVar7 = (undefined1 *)FUN_004fcc30(puVar15);
  }
  uVar3 = (*(code *)PTR_FUN_00a99fbc)(puVar7,puVar15);
  in_ECX[2] = uVar3;
  if (uVar3 == 0xffffffff) {
    uVar3 = *in_ECX;
    in_ECX[2] = 0;
    if ((uVar3 & 4) != 0) {
      ExceptionList = local_c;
      return '\0';
    }
    cVar2 = (char)in_ECX[9];
joined_r0x00518453:
    if ((cVar2 == '\0') && ((uVar3 & 2) == 0)) {
      uVar6 = FUN_004fcc30(param_3);
      cVar2 = FUN_005179e0(uVar6,param_3);
      ExceptionList = local_c;
      return cVar2;
    }
    ExceptionList = local_c;
    return '\0';
  }
  if ((((*in_ECX & 1) != 0) && ((in_ECX[10] & 0x10) != 0)) ||
     ((puVar15 = in_ECX + 0x15, (short)in_ECX[0x15] == 0x2e ||
      (((*in_ECX & 2) != 0 && ((in_ECX[10] & 0x10) == 0)))))) {
    cVar2 = FUN_00517b10(param_3);
    if (cVar2 != '\0') {
      *(undefined1 *)(in_ECX + 1) = 1;
      ExceptionList = local_c;
      return cVar2;
    }
    if ((HANDLE)in_ECX[2] != (HANDLE)0x0) {
      FindClose((HANDLE)in_ECX[2]);
    }
    uVar3 = *in_ECX;
    in_ECX[2] = 0;
    if ((uVar3 & 4) != 0) {
      ExceptionList = local_c;
      return '\0';
    }
    cVar2 = (char)in_ECX[9];
    goto joined_r0x00518453;
  }
  FUN_004fcf40(puVar15);
  _Ext = awStack_40c;
  _Filename = awStack_20c;
  pwVar5 = awStack_914;
  _Drive = awStack_920;
  _FullPath = (wchar_t *)FUN_004fcc30();
  _wsplitpath(_FullPath,_Drive,pwVar5,_Filename,_Ext);
  uVar6 = FUN_004fcc30();
  cVar2 = FUN_00517580(uVar6);
  if (cVar2 == '\0') {
    uVar6 = FUN_004fcc30(awStack_920,awStack_914,puVar15);
    FUN_004fc010(param_3 + 6,u__s_s_s_s_00a1d384,uVar6);
    FUN_004fc010(param_3 + 8,u__s_s_s_00a1c25c,awStack_920,awStack_914,puVar15);
  }
  else {
    FUN_004fc010(param_3 + 6,u__s_s_s_00a1c25c,awStack_920,awStack_914);
    FUN_004fbf10(&DAT_00a9a164);
  }
  if ((in_ECX[10] & 0x10) == 0) {
    *param_3 = 1;
    uVar6 = FUN_004fcc30();
    FUN_00518490(param_3 + 10,uVar6);
  }
  else {
    *param_3 = 2;
    *(undefined4 *)(param_3 + 10) = 0;
    *(undefined4 *)(param_3 + 0xc) = 0;
  }
  if (((*(char *)((int)in_ECX + 0x25) == '\0') || (DAT_00a9f728 == 0)) ||
     (_Str2 = (char *)FUN_004fcc40(), _Str2 == (char *)0x0)) goto LAB_00518412;
  iVar4 = 0;
  if (*_Str2 != '\0') {
    pcVar9 = _Str2;
    do {
      if (0xff < iVar4) break;
      cVar2 = *pcVar9;
      if (('`' < cVar2) && (cVar2 < '{')) {
        cVar2 = cVar2 + -0x20;
      }
      pcVar9[(int)(acStack_714 + -(int)_Str2)] = cVar2;
      pcVar1 = pcVar9 + 1;
      iVar4 = iVar4 + 1;
      pcVar9 = pcVar9 + 1;
    } while (*pcVar1 != '\0');
  }
  uVar3 = (*(code *)puVar11[0xa0b])(acStack_714,iVar4,0);
  iVar4 = (uVar3 & puVar11[0xa0a]) * 5;
  iVar12 = 0;
  if (0 < (int)puVar11[iVar4 + 0xc]) {
    do {
      iVar8 = *(int *)(puVar11[1] + *(int *)(puVar11[iVar4 + 0xb] + iVar12 * 4) * 4);
      if (iVar8 == 0) {
        pcVar9 = &DAT_00a9d314;
      }
      else {
        pcVar9 = *(char **)(iVar8 + 8);
      }
      iVar8 = stricmp(pcVar9,_Str2);
      if (iVar8 == 0) goto LAB_00518412;
      iVar12 = iVar12 + 1;
    } while (iVar12 < (int)puVar11[iVar4 + 0xc]);
  }
  iVar12 = puVar11[2];
  if ((int)puVar11[3] < iVar12 + 1) {
    if ((int)puVar11[3] < 1) {
      puVar11[3] = 1;
    }
    iVar8 = puVar11[3];
    while (iVar8 < iVar12 + 1) {
      iVar8 = puVar11[3] * 2;
      puVar11[3] = iVar8;
    }
    iVar8 = puVar11[3];
    piStack_918 = (int *)FUN_00401080(iVar8 * 4 + 4);
    local_4 = 3;
    if (piStack_918 == (int *)0x0) {
      piVar10 = (int *)0x0;
    }
    else {
      piVar10 = piStack_918 + 1;
      *piStack_918 = iVar8;
      FUN_004ce2ba(piVar10,4,iVar8,FUN_004fbd10,FUN_004f31b0);
    }
    local_4 = 0xffffffff;
    if (piVar10 != (int *)0x0) {
      iVar8 = puVar11[2];
      if (iVar12 + 1 < iVar8) {
        iVar8 = iVar12 + 1;
      }
      if (puVar11[1] != 0) {
        iVar13 = 0;
        if (0 < iVar8) {
          do {
            FUN_0041ee80(iVar13 * 4 + puVar11[1]);
            iVar13 = iVar13 + 1;
          } while (iVar13 < iVar8);
        }
        if (puVar11[1] != 0) {
          FUN_00401cd0(3);
        }
      }
      puVar11[1] = piVar10;
      goto LAB_0051839f;
    }
  }
  else {
LAB_0051839f:
    puVar11[2] = iVar12 + 1;
  }
  FUN_004f38f0(_Str2);
  iVar13 = puVar11[7];
  iVar8 = iVar13 + 1;
  if (((iVar8 <= (int)puVar11[8]) || (*(char *)((int)puVar11 + 0x25) == '\0')) &&
     (cVar2 = FUN_004ccd90(iVar8,0), cVar2 != '\0')) {
    *(undefined4 *)(puVar11[6] + iVar13 * 4) = 1;
  }
  iVar13 = puVar11[iVar4 + 0xc];
  iVar8 = iVar13 + 1;
  if (((iVar8 <= (int)puVar11[iVar4 + 0xd]) ||
      (*(char *)((int)puVar11 + (iVar4 + 10) * 4 + 0x11) == '\0')) &&
     (cVar2 = FUN_004ccd90(iVar8,0), cVar2 != '\0')) {
    *(int *)(puVar11[iVar4 + 0xb] + iVar13 * 4) = iVar12;
  }
LAB_00518412:
  *(undefined1 *)(in_ECX + 1) = 1;
  ExceptionList = local_c;
  return '\x01';
}



/* ============================================================
 * Function: FUN_0051b240 @ 0x0051b240 (size=1224)
 * Strings: .bar | %s%s | 1.1.4
 * ============================================================ */

/* WARNING: Type propagation algorithm not settling */

undefined4 FUN_0051b240(undefined4 param_1,uint param_2,byte param_3,char param_4)

{
  bool bVar1;
  bool bVar2;
  bool bVar3;
  bool bVar4;
  undefined *puVar5;
  char cVar6;
  wchar_t *pwVar7;
  int iVar8;
  undefined4 uVar9;
  HANDLE pvVar10;
  BOOL BVar11;
  undefined1 *in_ECX;
  undefined4 uVar12;
  undefined4 *puVar13;
  wchar_t _Ch;
  int iStack_434;
  int iStack_430;
  int aiStack_42c [2];
  undefined1 auStack_424 [20];
  wchar_t local_410 [260];
  wchar_t local_208 [259];
  undefined2 local_2;
  
  _Ch = L'.';
  bVar4 = false;
  bVar2 = false;
  bVar1 = false;
  bVar3 = false;
  pwVar7 = (wchar_t *)FUN_004fcc30();
  pwVar7 = wcsrchr(pwVar7,_Ch);
  if ((pwVar7 != (wchar_t *)0x0) && (iVar8 = _wcsicmp(pwVar7,u__bar_00a1d3b4), iVar8 == 0)) {
    bVar3 = true;
  }
  *in_ECX = 1;
  uVar9 = FUN_004fcc30();
  cVar6 = FUN_00517580(uVar9);
  if (cVar6 == '\0') {
    if (param_4 == '\0') {
      uVar9 = FUN_004fcc30();
      uVar9 = FUN_004fcc30(uVar9);
    }
    else {
      uVar9 = FUN_004fcc30();
      uVar9 = FUN_004fcc30(uVar9);
    }
    FUN_00659c10(local_208,0x104,u__s_s_00a0e2f4,uVar9);
    pwVar7 = local_208;
    local_2 = 0;
  }
  else {
    bVar4 = true;
    pwVar7 = (wchar_t *)FUN_004fcc30();
  }
  wcscpy(local_410,pwVar7);
  uVar12 = 0x80000000;
  uVar9 = 3;
  in_ECX[5] = 1;
  if ((param_2 & 6) == 0) {
    if ((param_2 & 8) != 0) {
      uVar9 = 4;
      bVar1 = true;
      goto LAB_0051b39f;
    }
    if ((param_2 & 0x20) != 0) {
      uVar9 = 3;
      goto LAB_0051b39f;
    }
    if ((param_2 & 0x40) != 0) {
      uVar9 = 4;
      goto LAB_0051b39a;
    }
  }
  else {
    uVar9 = 2;
LAB_0051b39a:
    bVar2 = true;
LAB_0051b39f:
    uVar12 = 0xc0000000;
    in_ECX[5] = 0;
  }
  if ((param_2 & 0x100) != 0) {
    *(undefined4 *)(in_ECX + 0xc) = 1;
    in_ECX[6] = param_3;
    if (9 < param_3) {
      in_ECX[6] = 9;
    }
    if ((param_2 & 8) != 0) {
      *in_ECX = 0;
      return 0;
    }
    puVar13 = (undefined4 *)(in_ECX + 0x34);
    for (iVar8 = 0xe; iVar8 != 0; iVar8 = iVar8 + -1) {
      *puVar13 = 0;
      puVar13 = puVar13 + 1;
    }
    *(undefined1 **)(in_ECX + 0x54) = &LAB_005175c0;
    *(undefined1 **)(in_ECX + 0x58) = &LAB_005175e0;
  }
  puVar5 = PTR_FUN_00a99fa8;
  if (bVar1) {
    pvVar10 = (HANDLE)(*(code *)PTR_FUN_00a99fa8)(local_410,0x80000000,1,0,3,0x80,0);
    if (pvVar10 != (HANDLE)0xffffffff) {
      CloseHandle(pvVar10);
      goto LAB_0051b42c;
    }
LAB_0051b43d:
    if ((((DAT_00a9f709 == '\0') &&
         (BVar11 = InitializeSecurityDescriptor(auStack_424,1), BVar11 != 0)) &&
        (BVar11 = SetSecurityDescriptorDacl(auStack_424,1,(PACL)0x0,0), BVar11 != 0)) &&
       (pvVar10 = (HANDLE)(*(code *)puVar5)(local_410,0xc0000000,1,0,2,0x80,0),
       pvVar10 != (HANDLE)0xffffffff)) {
      CloseHandle(pvVar10);
      SetFileSecurityW(local_410,4,auStack_424);
    }
  }
  else {
LAB_0051b42c:
    if (bVar2) goto LAB_0051b43d;
  }
  if (((bVar3) || (DAT_00a9f708 == '\0')) || ((param_2 & 1) == 0)) {
    iVar8 = (*(code *)puVar5)(local_410,uVar12,1,0,uVar9,0x80,0);
    *(int *)(in_ECX + 0x24) = iVar8;
    if (iVar8 == -1) {
      if (bVar4) {
        *in_ECX = 0;
        return 0;
      }
      if ((((param_2 & 1) == 0) || (bVar3)) ||
         (cVar6 = FUN_00519d00(param_1,in_ECX,0), cVar6 == '\0')) {
        *in_ECX = 0;
        return 0;
      }
    }
  }
  else {
    cVar6 = FUN_00519d00(param_1,in_ECX,0);
    if (cVar6 == '\0') {
      iVar8 = (*(code *)puVar5)(local_410,uVar12,1,0,uVar9,0x80,0);
      *(int *)(in_ECX + 0x24) = iVar8;
      if (iVar8 == -1) {
        *in_ECX = 0;
        return 0;
      }
    }
  }
  if (*(int *)(in_ECX + 0x24) != -1) {
    if ((param_2 & 0x20) == 0) {
      if ((*(int *)(in_ECX + 0x24) == -1) || ((param_2 & 8) == 0)) goto LAB_0051b5b1;
      uVar9 = 2;
    }
    else {
      uVar9 = 0;
    }
    FUN_0051a7d0(0,uVar9);
  }
LAB_0051b5b1:
  if (*(int *)(in_ECX + 0xc) != 1) {
    return 1;
  }
  cVar6 = FUN_0051b760();
  if (cVar6 != '\0') {
    *(undefined4 *)(in_ECX + 0xc) = 0;
    iStack_434 = 0x7433336c;
    aiStack_42c[1] = 0;
    if ((param_2 & 1) == 0) {
      FUN_0051a6c0(&iStack_434,4);
      FUN_0051a6c0(aiStack_42c + 1,4);
      *(undefined4 *)(in_ECX + 0xc) = 1;
      puVar13 = (undefined4 *)(in_ECX + 0x34);
      for (iVar8 = 0xe; iVar8 != 0; iVar8 = iVar8 + -1) {
        *puVar13 = 0;
        puVar13 = puVar13 + 1;
      }
      *(undefined1 **)(in_ECX + 0x54) = &LAB_005175c0;
      *(undefined1 **)(in_ECX + 0x58) = &LAB_005175e0;
      iVar8 = FUN_0072fe10(in_ECX + 0x34,in_ECX[6],s_1_1_4_00a1d3ac,0x38);
    }
    else {
      iStack_430 = 0;
      cVar6 = FUN_0051a310(aiStack_42c,4,&iStack_430);
      if (cVar6 == '\0') {
        return 0;
      }
      if (iStack_430 != 4) {
        return 0;
      }
      if (iStack_434 != aiStack_42c[0]) {
        FUN_0051a7d0(0,0);
        return 1;
      }
      cVar6 = FUN_0051a310(in_ECX + 8,4,&iStack_430);
      if (cVar6 == '\0') {
        return 0;
      }
      if (iStack_430 != 4) {
        return 0;
      }
      *(undefined4 *)(in_ECX + 0xc) = 1;
      puVar13 = (undefined4 *)(in_ECX + 0x34);
      for (iVar8 = 0xe; iVar8 != 0; iVar8 = iVar8 + -1) {
        *puVar13 = 0;
        puVar13 = puVar13 + 1;
      }
      *(undefined1 **)(in_ECX + 0x54) = &LAB_005175c0;
      *(undefined1 **)(in_ECX + 0x58) = &LAB_005175e0;
      iVar8 = FUN_0072f9e0(in_ECX + 0x34,s_1_1_4_00a1d3ac,0x38);
    }
    if (iVar8 == 0) {
      return 1;
    }
  }
  FUN_0051b780();
  return 0;
}



/* ============================================================
 * Function: FUN_0055f480 @ 0x0055f480 (size=1326)
 * Strings: .XMB | %s%s | file:\\ | .XMR
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_0055f480(wchar_t *param_1,undefined4 param_2,char param_3)

{
  bool bVar1;
  char cVar2;
  undefined4 uVar3;
  HRESULT HVar4;
  int iVar5;
  undefined4 uVar6;
  HWND pHVar7;
  int in_ECX;
  byte bVar8;
  byte bVar9;
  int *unaff_EBP;
  int *unaff_EDI;
  int *piVar10;
  int *local_2c [2];
  undefined1 local_24 [8];
  ushort local_1c;
  byte local_1a;
  byte local_19;
  byte local_18;
  byte bStack_16;
  undefined1 local_14 [2];
  byte bStack_12;
  byte bStack_11;
  byte local_10;
  byte bStack_e;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097abe0;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  if (*(char *)(in_ECX + 0x18) != '\0') {
    ExceptionList = &local_c;
    FUN_0055f290();
  }
  FUN_0055f2b0();
  FUN_004fcf20(DAT_00a9e5a0 + 0x50b0);
  FUN_004fcfa0(param_1);
  iVar5 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x1c4) + 0x14c);
  bVar1 = false;
  if ((((iVar5 != -1) && (iVar5 = *(int *)(DAT_00aa1ebc + 8) + iVar5 * 0x24, iVar5 != 0)) &&
      ((*(byte *)(iVar5 + 0x18) & 8) == 0)) && (param_3 != '\0')) {
    FUN_004fbd40(param_1);
    local_4 = 0;
    cVar2 = FUN_00519570(local_24,0);
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
    if (cVar2 == '\0') {
      cVar2 = FUN_00560640(param_1,&local_1c);
      if (cVar2 != '\0') {
        wcsncpy((wchar_t *)&DAT_00aa1824,param_1,0x104);
        _DAT_00aa1a2a = 0;
        FUN_0067b820(&DAT_00aa1824);
        FUN_00659c10(&DAT_00aa161c,0x104,u__s_s_00a0e2f4,&DAT_00aa1824,u__XMB_00a1e800);
        uVar3 = FUN_0055ffb0(&DAT_00aa161c);
        ExceptionList = local_c;
        return uVar3;
      }
      FUN_004fbd10();
      local_4 = 1;
      FUN_004fbe10(param_1,0xffffffff,0);
      goto LAB_0055f992;
    }
    FUN_004fbd40(param_1);
    local_4 = 2;
    cVar2 = FUN_00519a30(local_24,local_14);
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
    if (cVar2 == '\0') {
      FUN_004fbd10();
      local_4 = 3;
      FUN_004fbe10(param_1,0xffffffff,0);
      goto LAB_0055f992;
    }
    cVar2 = FUN_00560640(param_1,&local_1c);
    if ((cVar2 != '\0') && ((ushort)_local_14 <= local_1c)) {
      if ((ushort)_local_14 == local_1c) {
        if ((local_1a < bStack_12) || ((bStack_12 == local_1a && (local_19 < bStack_11))))
        goto LAB_0055f77a;
        if (bStack_12 == local_1a) {
          if ((bStack_11 == local_19) && (local_18 < local_10)) goto LAB_0055f77a;
          if (bStack_12 == local_1a) {
            bVar9 = (byte)((uint)_local_10 >> 8);
            bVar8 = (byte)((uint)_local_18 >> 8);
            if (((bStack_11 == local_19) && (local_10 == local_18)) && (bVar8 < bVar9))
            goto LAB_0055f77a;
            if (((bStack_12 == local_1a) && (bStack_11 == local_19)) &&
               ((local_10 == local_18 && (bVar9 == bVar8)))) {
              if (bStack_16 < bStack_e) goto LAB_0055f77a;
            }
          }
        }
      }
      wcsncpy((wchar_t *)&DAT_00aa1824,param_1,0x104);
      _DAT_00aa1a2a = 0;
      FUN_0067b820(&DAT_00aa1824);
      FUN_00659c10(&DAT_00aa161c,0x104,u__s_s_00a0e2f4,&DAT_00aa1824,u__XMB_00a1e800);
      cVar2 = FUN_0055ffb0(&DAT_00aa161c);
      if (cVar2 != '\0') {
        ExceptionList = local_c;
        return 1;
      }
    }
LAB_0055f77a:
    bVar1 = true;
  }
  FUN_004fbd40(u_file____00a1e7f0);
  local_4 = 4;
  cVar2 = FUN_00517580(param_1);
  if (cVar2 == '\0') {
    FUN_004fcf80(DAT_00a9e5a0 + 0x50b0);
  }
  FUN_004fcfa0(param_1);
  *(undefined4 *)(in_ECX + 0xc) = param_2;
  local_2c[0] = (int *)0x0;
  HVar4 = CoCreateInstance((IID *)&DAT_00a1e7d0,(LPUNKNOWN)0x0,0x17,(IID *)&DAT_00a1e7e0,local_2c);
  if (HVar4 < 0) {
    FUN_004fbd10();
    local_4._0_1_ = 5;
    FUN_004fc090(0x4a4b);
    FUN_004fbd10();
    local_4._0_1_ = 6;
    FUN_004fc090(0x4a47);
    uVar3 = FUN_004fcc30();
    uVar6 = FUN_004fcc30(0x10);
    pHVar7 = GetActiveWindow();
    (*(code *)PTR_FUN_00a9a0a4)(pHVar7,uVar3,uVar6);
    FUN_004fbd10();
    local_4._0_1_ = 7;
    FUN_004fbe10(param_1,0xffffffff,0);
    FUN_006ee140(0xffffffff);
    local_4._0_1_ = 6;
    thunk_FUN_004fd150();
    local_4._0_1_ = 5;
    thunk_FUN_004fd150();
    local_4 = CONCAT31(local_4._1_3_,4);
    thunk_FUN_004fd150();
  }
  else {
    piVar10 = local_2c[0];
    iVar5 = (**(code **)(*local_2c[0] + 0x28))();
    if (iVar5 < 0) {
      (**(code **)(*unaff_EBP + 8))(unaff_EBP);
    }
    else {
      if (in_ECX == 0) {
        iVar5 = 0;
      }
      else {
        iVar5 = in_ECX + 4;
      }
      iVar5 = (**(code **)(*unaff_EBP + 0x38))(unaff_EBP,iVar5);
      if (iVar5 < 0) {
        (**(code **)(*unaff_EDI + 8))(unaff_EDI);
      }
      else {
        iVar5 = *unaff_EDI;
        uVar3 = FUN_004fcc30();
        iVar5 = (**(code **)(iVar5 + 0x50))(unaff_EDI,uVar3);
        if (-1 < iVar5) {
          if (bVar1) {
            wcsncpy((wchar_t *)&DAT_00aa1824,param_1,0x104);
            _DAT_00aa1a2a = 0;
            FUN_0067b820(&DAT_00aa1824);
            FUN_00659c10(&DAT_00aa161c,0x104,u__s_s_00a0e2f4,&DAT_00aa1824,u__XMR_00a1e7c0);
            FUN_0055fce0(&DAT_00aa161c);
          }
          (**(code **)(*piVar10 + 8))(piVar10);
          local_4 = 0xffffffff;
          thunk_FUN_004fd150();
          ExceptionList = local_c;
          return 1;
        }
        (**(code **)(*piVar10 + 8))(piVar10);
      }
    }
  }
LAB_0055f992:
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  ExceptionList = local_c;
  return 0;
}



/* ============================================================
 * Function: FUN_0055fce0 @ 0x0055fce0 (size=719)
 * Strings: .XMB | %s%s
 * ============================================================ */

uint FUN_0055fce0(wchar_t *param_1)

{
  int iVar1;
  uint uVar2;
  undefined4 uVar3;
  undefined3 uVar4;
  undefined3 extraout_var;
  undefined1 local_42c [6];
  char local_426;
  char local_425;
  undefined1 local_424 [4];
  undefined1 local_420 [4];
  undefined1 local_41c [520];
  wchar_t local_214 [259];
  undefined2 local_e;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097ac68;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004fbd40(param_1);
  local_4 = 0;
  iVar1 = FUN_00518f90(local_42c,2,6,0);
  local_4 = 0xffffffff;
  uVar2 = thunk_FUN_004fd150();
  if (iVar1 == 0) {
    uVar2 = uVar2 & 0xffffff00;
  }
  else {
    iVar1 = FUN_00678530(iVar1,1);
    if (iVar1 == 0) {
      uVar2 = 0;
    }
    else {
      local_425 = FUN_00560090(iVar1);
      FUN_006785f0();
      FUN_004010a0(iVar1);
      uVar3 = FUN_0051b780();
      uVar4 = (undefined3)((uint)uVar3 >> 8);
      if (local_425 != '\0') {
        FUN_004fbd40(param_1);
        local_4 = 1;
        local_426 = FUN_00519570(local_42c,0);
        local_4 = 0xffffffff;
        uVar3 = thunk_FUN_004fd150();
        uVar4 = (undefined3)((uint)uVar3 >> 8);
        if (local_426 != '\0') {
          wcsncpy(local_214,param_1,0x104);
          local_e = 0;
          FUN_0067b820(local_214);
          FUN_00659c10(local_41c,0x104,u__s_s_00a0e2f4,local_214,u__XMB_00a1e800);
          FUN_004fbd40(local_41c);
          local_4 = 2;
          local_426 = FUN_00519570(local_42c,0);
          local_4 = 0xffffffff;
          thunk_FUN_004fd150();
          if (local_426 != '\0') {
            FUN_004fbd40(local_41c);
            local_4 = 3;
            FUN_005196e0(local_42c,0x80,0);
            local_4 = 0xffffffff;
            thunk_FUN_004fd150();
            FUN_004fbd40(local_41c);
            local_4 = 4;
            FUN_00519960(local_42c,0);
            local_4 = 0xffffffff;
            thunk_FUN_004fd150();
          }
          FUN_004fbd40(local_41c);
          local_4 = 5;
          FUN_004fbd40(param_1);
          local_4._0_1_ = 6;
          local_425 = FUN_00519f40(local_42c,local_424,6);
          local_4 = CONCAT31(local_4._1_3_,5);
          thunk_FUN_004fd150();
          local_4 = 0xffffffff;
          thunk_FUN_004fd150();
          FUN_004fbd40(param_1);
          local_4 = 7;
          FUN_00519960(local_420,0);
          local_4 = 0xffffffff;
          thunk_FUN_004fd150();
          uVar4 = extraout_var;
        }
      }
      uVar2 = CONCAT31(uVar4,local_425);
    }
  }
  ExceptionList = local_c;
  return uVar2;
}



/* ============================================================
 * Function: FUN_00560640 @ 0x00560640 (size=302)
 * Strings: .XMB | %s%s
 * ============================================================ */

bool FUN_00560640(wchar_t *param_1,undefined4 param_2)

{
  char cVar1;
  bool bVar2;
  undefined1 local_424 [4];
  undefined1 local_420 [4];
  wchar_t local_41c [259];
  undefined2 local_216;
  undefined1 local_214 [520];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097acd6;
  local_c = ExceptionList;
  if (param_1 == (wchar_t *)0x0) {
    bVar2 = false;
  }
  else {
    ExceptionList = &local_c;
    wcsncpy(local_41c,param_1,0x104);
    local_216 = 0;
    FUN_0067b820(local_41c);
    FUN_00659c10(local_214,0x104,u__s_s_00a0e2f4,local_41c,u__XMB_00a1e800);
    FUN_004fbd40(local_214);
    local_4 = 0;
    cVar1 = FUN_00519570(local_420,0);
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
    if (cVar1 == '\0') {
      bVar2 = false;
    }
    else {
      FUN_004fbd40(local_214);
      local_4 = 1;
      cVar1 = FUN_00519a30(local_424,param_2);
      local_4 = 0xffffffff;
      thunk_FUN_004fd150();
      bVar2 = cVar1 != '\0';
    }
  }
  ExceptionList = local_c;
  return bVar2;
}



/* ============================================================
 * Function: FUN_006472f0 @ 0x006472f0 (size=1162)
 * Strings: %s%s.ddt
 * ============================================================ */

undefined4
FUN_006472f0(undefined4 *param_1,undefined4 *param_2,undefined4 *param_3,undefined4 *param_4)

{
  char cVar1;
  int iVar2;
  undefined4 uVar3;
  byte bVar4;
  undefined4 *in_ECX;
  int *piVar5;
  int iVar6;
  int local_150;
  undefined1 local_14c [4];
  undefined1 local_148 [4];
  undefined1 local_144 [4];
  undefined4 local_140;
  undefined4 local_13c;
  undefined4 local_138;
  undefined1 local_134;
  char cStack_133;
  char cStack_132;
  uint uStack_131;
  undefined1 uStack_12d;
  int local_12c;
  int local_128 [6];
  undefined1 local_110 [260];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00984b3c;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  *param_1 = 0;
  *param_2 = 0;
  *param_4 = 0;
  *param_3 = 0;
  if ((in_ECX[0x19] != 0) || (iVar2 = FUN_00627900(*in_ECX), iVar2 == 0)) {
LAB_0064765b:
    *param_1 = in_ECX[0x19];
    *param_2 = in_ECX[0x1a];
    *param_4 = in_ECX[0x1c];
    *param_3 = in_ECX[0x1b];
    iVar2 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x1c0) + 0x14c);
    if (((iVar2 != -1) && (iVar2 = *(int *)(DAT_00aa1ebc + 8) + iVar2 * 0x24, iVar2 != 0)) &&
       (((*(byte *)(iVar2 + 0x18) & 8) == 0 && (iVar2 = FUN_00627900(*in_ECX), iVar2 != 0)))) {
      FUN_004fbd60(&DAT_00a9a164);
      local_4 = 2;
      FUN_004fbd60(*(undefined4 *)(iVar2 + 0x9c));
      local_4._0_1_ = 3;
      FUN_006bcc10(2,&local_150,local_148);
      local_4 = CONCAT31(local_4._1_3_,2);
      thunk_FUN_004fd150();
      local_4 = 0xffffffff;
      thunk_FUN_004fd150();
    }
    ExceptionList = local_c;
    return 1;
  }
  iVar6 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x198) + 0x14c);
  local_150 = 0;
  if (((iVar6 != -1) &&
      ((iVar6 = *(int *)(DAT_00aa1ebc + 8) + iVar6 * 0x24, iVar6 != 0 &&
       ((*(byte *)(iVar6 + 0x18) & 8) == 0)))) ||
     ((iVar6 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x19c) + 0x14c), iVar6 != -1 &&
      ((iVar6 = *(int *)(DAT_00aa1ebc + 8) + iVar6 * 0x24, iVar6 != 0 &&
       ((*(byte *)(iVar6 + 0x18) & 8) == 0)))))) {
    local_150 = 1;
  }
  uVar3 = FUN_004fcc40(*(undefined4 *)(iVar2 + 0x9c));
  FUN_00659bb0(local_110,0x104,s__s_s_ddt_00a271c8,uVar3);
  FUN_004fbd60(local_110);
  local_4 = 0;
  cVar1 = FUN_00519570(local_14c,0);
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  if (cVar1 == '\0') {
    ExceptionList = local_c;
    return 0;
  }
  FUN_004fbd60(local_110);
  local_4 = 1;
  iVar2 = FUN_00518f90(local_144,1,6,0);
  local_4 = 0xffffffff;
  thunk_FUN_004fd150();
  if (iVar2 == 0) {
    ExceptionList = local_c;
    return 0;
  }
  local_138 = 0;
  local_140 = 0;
  local_134 = 0;
  cStack_133 = '\0';
  cStack_132 = '\0';
  local_13c = 0;
  uStack_131 = 0;
  uStack_12d = 0;
  piVar5 = local_128;
  for (iVar2 = 6; iVar2 != 0; iVar2 = iVar2 + -1) {
    *piVar5 = 0;
    piVar5 = piVar5 + 1;
  }
  local_12c = 0;
  cVar1 = FUN_0051a310(&local_138,0x10,local_14c);
  if (cVar1 == '\0') {
    FUN_0051b780();
    ExceptionList = local_c;
    return 0;
  }
  if ((cStack_132 == '\x03') && (cStack_133 == '\0')) {
    cVar1 = FUN_0051a310(local_128,0x18,local_14c);
    if (cVar1 == '\0') {
      FUN_0051b780();
      ExceptionList = local_c;
      return 0;
    }
    if ((int)(uStack_131 & 0xff) <= local_150) {
      local_150 = (uStack_131 & 0xff) - 1;
    }
    iVar2 = local_150;
    iVar6 = 0;
    if (-1 < local_150) {
      do {
        cVar1 = FUN_0051a310(&local_140,8,local_14c);
        if (cVar1 == '\0') goto LAB_006475f7;
        iVar6 = iVar6 + 1;
      } while (iVar6 <= iVar2);
    }
    uVar3 = FUN_00401080(local_13c);
    in_ECX[0x19] = uVar3;
    iVar6 = FUN_00401080(local_128[0] * 4);
    in_ECX[0x1a] = iVar6;
    if ((((in_ECX[0x19] != 0) && (iVar6 != 0)) && (local_128[0] != 0)) && (local_128[1] != 0)) {
      in_ECX[0x1d] = local_128[0];
      cVar1 = FUN_0051a7d0(local_128[1],0);
      if (cVar1 == '\0') {
        FUN_0051b780();
        ExceptionList = local_c;
        return 0;
      }
      cVar1 = FUN_0051a310(in_ECX[0x1a],in_ECX[0x1d] << 2,local_14c);
      if (cVar1 == '\0') {
        FUN_0051b780();
        ExceptionList = local_c;
        return 0;
      }
      cVar1 = FUN_0051a7d0(local_140,0);
      if (cVar1 != '\0') {
        cVar1 = FUN_0051a310(in_ECX[0x19],local_13c,local_14c);
        if (cVar1 == '\0') {
          FUN_0051b780();
          ExceptionList = local_c;
          return 0;
        }
        FUN_0051b780();
        bVar4 = (byte)iVar2;
        iVar2 = CONCAT13(uStack_12d,uStack_131._1_3_) >> (bVar4 & 0x1f);
        if (iVar2 < 1) {
          iVar2 = 1;
        }
        in_ECX[0x1b] = iVar2;
        iVar2 = local_12c >> (bVar4 & 0x1f);
        if (iVar2 < 1) {
          iVar2 = 1;
        }
        in_ECX[0x1c] = iVar2;
        goto LAB_0064765b;
      }
    }
  }
LAB_006475f7:
  FUN_0051b780();
  ExceptionList = local_c;
  return 0;
}



/* ============================================================
 * Function: FUN_00647a20 @ 0x00647a20 (size=697)
 * Strings: terrain\%%s%%0%dd | terrain\%%s%%d | %s%s.tga | %s%s.btx | %s%s.ddt
 * ============================================================ */

void FUN_00647a20(int param_1,int param_2,int param_3)

{
  char cVar1;
  int iVar2;
  int iVar3;
  undefined4 uVar4;
  int iVar5;
  int iVar6;
  uint uVar7;
  int iVar8;
  undefined1 *puVar9;
  undefined4 uVar10;
  int local_310;
  undefined1 local_308 [260];
  undefined1 local_204 [260];
  undefined1 local_100 [256];
  
  if (*(int *)(param_3 + 0xc) < 0) {
    *(undefined4 *)(param_3 + 0xc) = 1;
    iVar2 = *(int *)(param_3 + 0xc);
    while (iVar2 < 0) {
      iVar2 = *(int *)(param_3 + 0xc) << 1;
      *(int *)(param_3 + 0xc) = iVar2;
    }
    iVar2 = FUN_00401080(*(int *)(param_3 + 0xc) << 2);
    if (iVar2 == 0) goto LAB_00647aa1;
    uVar7 = (0 < (int)*(uint *)(param_3 + 8)) - 1 & *(uint *)(param_3 + 8);
    if (*(int *)(param_3 + 4) != 0) {
      iVar3 = 0;
      if (0 < (int)uVar7) {
        do {
          *(undefined4 *)(iVar2 + iVar3 * 4) = *(undefined4 *)(*(int *)(param_3 + 4) + iVar3 * 4);
          iVar3 = iVar3 + 1;
        } while (iVar3 < (int)uVar7);
      }
      FUN_004010a0(*(undefined4 *)(param_3 + 4));
    }
    *(int *)(param_3 + 4) = iVar2;
  }
  *(undefined4 *)(param_3 + 8) = 0;
LAB_00647aa1:
  if ((param_1 != 0) && (-1 < param_2)) {
    if (param_2 < 1) {
      FUN_00659bb0(local_100,0x100,s_terrain___s__d_00a271e0);
    }
    else {
      FUN_00659bb0(local_100,0x100,s_terrain___s__0_dd_00a271f0,param_2);
    }
    local_310 = 0;
    do {
      FUN_00659bb0(local_204,0x104,local_100,param_1,local_310);
      uVar4 = FUN_004fcc40(local_204);
      FUN_00659bb0(local_308,0x104,s__s_s_tga_00a271d4,uVar4);
      cVar1 = FUN_004ff200(local_308,0);
      if (cVar1 == '\0') {
        uVar4 = FUN_004fcc40(local_204);
        FUN_00659bb0(local_308,0x104,s__s_s_btx_00a271bc,uVar4);
        cVar1 = FUN_004ff200(local_308,0);
        if (cVar1 != '\0') goto LAB_00647bff;
        uVar4 = FUN_004fcc40(local_204);
        FUN_00659bb0(local_308,0x104,s__s_s_ddt_00a271c8,uVar4);
        cVar1 = FUN_004ff200(local_308,0);
        if (cVar1 != '\0') goto LAB_00647bff;
      }
      else {
LAB_00647bff:
        uVar10 = 0;
        puVar9 = local_204;
        uVar4 = FUN_004fcc40(puVar9,0);
        uVar4 = FUN_006ed7c0(uVar4,puVar9,uVar10);
        iVar3 = *(int *)(param_3 + 8);
        iVar5 = *(int *)(param_3 + 0xc);
        iVar2 = iVar3 + 1;
        if (iVar5 < iVar2) {
          if (*(char *)(param_3 + 0x11) != '\0') goto LAB_00647cba;
          if (iVar5 < iVar2) {
            if (iVar5 < 1) {
              *(undefined4 *)(param_3 + 0xc) = 1;
            }
            iVar5 = *(int *)(param_3 + 0xc);
            while (iVar5 < iVar2) {
              iVar5 = *(int *)(param_3 + 0xc) * 2;
              *(int *)(param_3 + 0xc) = iVar5;
            }
            iVar5 = FUN_00401080(*(int *)(param_3 + 0xc) << 2);
            if (iVar5 == 0) goto LAB_00647cba;
            iVar8 = *(int *)(param_3 + 8);
            if (iVar2 < *(int *)(param_3 + 8)) {
              iVar8 = iVar2;
            }
            if (*(int *)(param_3 + 4) != 0) {
              iVar6 = 0;
              if (0 < iVar8) {
                do {
                  *(undefined4 *)(iVar5 + iVar6 * 4) =
                       *(undefined4 *)(*(int *)(param_3 + 4) + iVar6 * 4);
                  iVar6 = iVar6 + 1;
                } while (iVar6 < iVar8);
              }
              FUN_004010a0(*(undefined4 *)(param_3 + 4));
            }
            *(int *)(param_3 + 4) = iVar5;
          }
        }
        *(int *)(param_3 + 8) = iVar2;
        *(undefined4 *)(*(int *)(param_3 + 4) + iVar3 * 4) = uVar4;
      }
LAB_00647cba:
      local_310 = local_310 + 1;
    } while (local_310 < 100);
  }
  return;
}



/* ============================================================
 * Function: FUN_00710a70 @ 0x00710a70 (size=735)
 * Strings: %slow\LP %s.grn | %s%s.grn
 * ============================================================ */

char * FUN_00710a70(int param_1)

{
  bool bVar1;
  char cVar2;
  undefined4 uVar3;
  char *pcVar4;
  int in_ECX;
  int iVar5;
  int local_11c;
  int local_118;
  int local_114;
  undefined1 local_110 [260];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0098bed9;
  local_c = ExceptionList;
  local_11c = -1;
  bVar1 = false;
  ExceptionList = &local_c;
  local_118 = in_ECX;
  if (param_1 == 0) {
LAB_00710aec:
    local_114 = FUN_00401080(0x5c);
    local_4 = 0;
    if (local_114 == 0) {
      pcVar4 = (char *)0x0;
    }
    else {
      pcVar4 = (char *)FUN_008c3690();
    }
    local_4 = 0xffffffff;
    if (pcVar4 != (char *)0x0) {
LAB_00710b29:
      iVar5 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x1a0) + 0x14c);
      if (((((iVar5 == -1) || (iVar5 = *(int *)(DAT_00aa1ebc + 8) + iVar5 * 0x24, iVar5 == 0)) ||
           ((*(byte *)(iVar5 + 0x18) & 8) != 0)) &&
          ((iVar5 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x194) + 0x14c), iVar5 != -1
           && (iVar5 = *(int *)(DAT_00aa1ebc + 8) + iVar5 * 0x24, iVar5 != 0)))) &&
         ((*(byte *)(iVar5 + 0x18) & 8) == 0)) {
        uVar3 = FUN_004fcc40(param_1);
        FUN_00659bb0(local_110,0x104,s__slow_LP__s_grn_00a58f60,uVar3);
        FUN_004fbd60(local_110);
        local_4 = 1;
        cVar2 = FUN_00519570(&local_114,0);
        local_4 = 0xffffffff;
        thunk_FUN_004fd150();
        if (cVar2 == '\0') goto LAB_00710c0e;
      }
      else {
LAB_00710c0e:
        uVar3 = FUN_004fcc40(param_1);
        FUN_00659bb0(local_110,0x104,s__s_s_grn_00a58f54,uVar3);
      }
      cVar2 = FUN_008c3740(local_110);
      if (cVar2 != '\0') {
        if (!bVar1) {
          iVar5 = *(int *)(local_118 + 0x1444);
          if ((*(int *)(local_118 + 0x1448) < iVar5 + 1) && (*(char *)(local_118 + 0x144d) != '\0'))
          {
            iVar5 = -1;
          }
          else {
            cVar2 = FUN_004ccd90(iVar5 + 1,0);
            if (cVar2 == '\0') {
              iVar5 = -1;
            }
            else {
              *(char **)(*(int *)(local_118 + 0x1440) + iVar5 * 4) = pcVar4;
            }
          }
          local_11c = iVar5;
          if (iVar5 == -1) goto LAB_00710cb0;
          if (param_1 != 0) {
            uVar3 = FUN_008776b0(param_1);
            cVar2 = FUN_0040e510(param_1,uVar3,0);
            if (cVar2 == '\0') {
              iVar5 = *(int *)(in_ECX + 0x14);
              FUN_0040e320(iVar5 + 1,0);
              FUN_004f38f0(param_1);
              FUN_006590f0(&local_11c);
              local_118 = iVar5;
              FUN_006590f0(&local_118);
            }
          }
        }
        goto LAB_00710d2f;
      }
      if (!bVar1) {
LAB_00710cb0:
        if (pcVar4 != (char *)0x0) {
          thunk_FUN_008c3de0();
          FUN_004010a0(pcVar4);
        }
      }
    }
    pcVar4 = (char *)0x0;
  }
  else {
    ExceptionList = &local_c;
    uVar3 = FUN_008776b0(param_1);
    cVar2 = FUN_0040e510(param_1,uVar3,&local_11c);
    if (cVar2 == '\0') goto LAB_00710aec;
    pcVar4 = *(char **)(*(int *)(in_ECX + 0x1440) + local_11c * 4);
    if (*pcVar4 == '\0') {
      bVar1 = true;
      if (pcVar4 == (char *)0x0) goto LAB_00710aec;
      goto LAB_00710b29;
    }
LAB_00710d2f:
    *(int *)(pcVar4 + 0x58) = *(int *)(pcVar4 + 0x58) + 1;
  }
  ExceptionList = local_c;
  return pcVar4;
}



/* ============================================================
 * Function: FUN_008789d0 @ 0x008789d0 (size=605)
 * Strings: %s%s.ddt
 * ============================================================ */

uint FUN_008789d0(undefined4 param_1)

{
  int iVar1;
  char cVar2;
  uint uVar3;
  undefined4 uVar4;
  int iVar5;
  int *in_ECX;
  undefined4 *puVar6;
  undefined4 local_120;
  int local_11c;
  undefined1 local_118 [4];
  undefined4 local_114;
  undefined2 local_110;
  char cStack_10e;
  uint uStack_10d;
  undefined1 uStack_109;
  int local_108;
  undefined1 local_104 [260];
  
  FUN_00878970();
  uVar3 = FUN_00879490(param_1);
  if ((char)uVar3 != '\0') {
    uVar4 = FUN_004fcc40(param_1);
    FUN_00659bb0(local_104,0x104,s__s_s_ddt_00a271c8,uVar4);
    uVar3 = FUN_004ff200(local_104,0);
    if ((char)uVar3 != '\0') {
      iVar5 = FUN_004dd090(local_104,1,6,0);
      uVar3 = 0;
      if (iVar5 != 0) {
        local_114 = 0;
        local_110 = 0;
        cStack_10e = '\0';
        uStack_10d = 0;
        uStack_109 = 0;
        local_108 = 0;
        local_120 = 0;
        local_11c = 0;
        cVar2 = FUN_0051a310(&local_114,0x10,local_118);
        if (cVar2 == '\0') {
          uVar3 = FUN_0051b780();
          return uVar3 & 0xffffff00;
        }
        if (cStack_10e != '\a') {
          uVar3 = FUN_0051b780();
          return uVar3 & 0xffffff00;
        }
        iVar5 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x198) + 0x14c);
        uVar3 = 0;
        if ((((iVar5 != -1) && (iVar5 = *(int *)(DAT_00aa1ebc + 8) + iVar5 * 0x24, iVar5 != 0)) &&
            ((*(byte *)(iVar5 + 0x18) & 8) == 0)) ||
           (((iVar5 = *(int *)(*(int *)(*(int *)(DAT_00aa1ebc + 0x3c) + 0x19c) + 0x14c), iVar5 != -1
             && (iVar5 = *(int *)(DAT_00aa1ebc + 8) + iVar5 * 0x24, iVar5 != 0)) &&
            ((*(byte *)(iVar5 + 0x18) & 8) == 0)))) {
          uVar3 = 1;
        }
        if ((uStack_10d & 0xff) <= uVar3) {
          uVar3 = (uStack_10d & 0xff) - 1;
        }
        iVar5 = 0;
        if (-1 < (int)uVar3) {
          do {
            cVar2 = FUN_0051a310(&local_120,8,local_118);
            if (cVar2 == '\0') goto LAB_00878b9e;
            iVar5 = iVar5 + 1;
          } while (iVar5 <= (int)uVar3);
        }
        cVar2 = FUN_00879430(CONCAT13(uStack_109,uStack_10d._1_3_) >> ((byte)uVar3 & 0x1f),
                             local_108 >> ((byte)uVar3 & 0x1f));
        if ((cVar2 != '\0') && (local_11c == *in_ECX * in_ECX[1])) {
          cVar2 = FUN_0051a7d0(local_120,0);
          if (cVar2 != '\0') {
            cVar2 = FUN_0051a310(in_ECX[2],local_11c,local_118);
            if (cVar2 == '\0') {
              uVar3 = FUN_0051b780();
              return uVar3 & 0xffffff00;
            }
            FUN_0051b780();
            iVar5 = *in_ECX;
            iVar1 = in_ECX[1];
            puVar6 = (undefined4 *)in_ECX[3];
            for (uVar3 = (uint)(iVar5 * iVar1) >> 2; uVar3 != 0; uVar3 = uVar3 - 1) {
              *puVar6 = 0;
              puVar6 = puVar6 + 1;
            }
            for (uVar3 = iVar5 * iVar1 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
              *(undefined1 *)puVar6 = 0;
              puVar6 = (undefined4 *)((int)puVar6 + 1);
            }
            return 1;
          }
LAB_00878b9e:
          uVar3 = FUN_0051b780();
          return uVar3 & 0xffffff00;
        }
        FUN_0051b780();
        uVar3 = FUN_00878970();
      }
    }
  }
  return uVar3 & 0xffffff00;
}



/* ============================================================
 * Function: FUN_008969b0 @ 0x008969b0 (size=808)
 * Strings: models\snow.prt
 * ============================================================ */

void FUN_008969b0(undefined4 param_1,int param_2)

{
  undefined4 *puVar1;
  int iVar2;
  float fVar3;
  char cVar4;
  int *piVar5;
  int iVar6;
  int in_ECX;
  int iVar7;
  float10 fVar8;
  float10 fVar9;
  undefined4 uVar10;
  undefined4 uVar11;
  
  FUN_00896ce0();
  fVar8 = (float10)FUN_00673ab0();
  *(float *)(in_ECX + 0xc) = (float)fVar8;
  *(int *)(in_ECX + 0x68) = param_2;
  *(int *)(in_ECX + 0x6c) = param_2;
  *(undefined4 *)(in_ECX + 0x70) = param_1;
  fVar9 = (float10)FUN_006739c0(*(undefined4 *)(param_2 + 0x78),*(undefined4 *)(param_2 + 0x7c));
  iVar2 = *(int *)(in_ECX + 0x68);
  *(float *)(in_ECX + 0x14) = (float)((float10)(float)fVar8 - fVar9);
  if (*(float *)(iVar2 + 0x68) <= 1e-06) {
    fVar3 = 0.0;
  }
  else {
    fVar3 = 1.0 / *(float *)(iVar2 + 0x68);
  }
  *(float *)(in_ECX + 0x24) = fVar3;
  iVar2 = *(int *)(iVar2 + 0x38);
  iVar6 = *(int *)(in_ECX + 0x84);
  while (iVar6 != 0) {
    iVar7 = *(int *)(iVar6 + 4);
    FUN_004010a0(*(undefined4 *)(iVar6 + 8));
    FUN_004010a0(iVar6);
    iVar6 = iVar7;
  }
  *(undefined4 *)(in_ECX + 0x84) = 0;
  *(undefined4 *)(in_ECX + 0x88) = 0;
  *(undefined4 *)(in_ECX + 0x8c) = 0;
  *(undefined4 *)(in_ECX + 0x90) = 0;
  *(undefined4 *)(in_ECX + 0x74) = 0;
  *(undefined4 *)(in_ECX + 0x78) = 0;
  *(undefined4 *)(in_ECX + 0x7c) = 0;
  *(undefined1 *)(in_ECX + 0x80) = 0;
  if ((iVar2 != 0) && (piVar5 = (int *)FUN_00401080(0xc), piVar5 != (int *)0x0)) {
    iVar7 = iVar2 * 0xc;
    iVar6 = FUN_00401080(iVar7);
    piVar5[2] = iVar6;
    piVar5[1] = *(int *)(in_ECX + 0x84);
    *(int **)(in_ECX + 0x84) = piVar5;
    *piVar5 = iVar2;
    for (iVar6 = iVar2; iVar6 != 0; iVar6 = iVar6 + -1) {
      puVar1 = (undefined4 *)(iVar7 + -0xc + piVar5[2]);
      puVar1[2] = 0;
      *puVar1 = 0;
      puVar1[1] = *(undefined4 *)(in_ECX + 0x88);
      if (*(undefined4 **)(in_ECX + 0x88) != (undefined4 *)0x0) {
        **(undefined4 **)(in_ECX + 0x88) = puVar1;
      }
      iVar7 = iVar7 + -0xc;
      *(undefined4 **)(in_ECX + 0x88) = puVar1;
    }
    *(int *)(in_ECX + 0x7c) = *(int *)(in_ECX + 0x7c) + iVar2;
  }
  if (*(float *)(param_2 + 0x70) <= 0.0) {
    *(undefined4 *)(in_ECX + 4) = 2;
    uVar11 = *(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x84);
    uVar10 = *(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x80);
  }
  else {
    *(undefined4 *)(in_ECX + 4) = 1;
    uVar11 = *(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x74);
    uVar10 = *(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x70);
  }
  fVar8 = (float10)FUN_006739c0(uVar10,uVar11);
  *(float *)(in_ECX + 0x1c) = (float)fVar8;
  cVar4 = FUN_00897d70();
  if (cVar4 != '\0') {
    fVar8 = (float10)FUN_006739c0(*(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x60),
                                  *(undefined4 *)(*(int *)(in_ECX + 0x68) + 100));
    *(float *)(in_ECX + 0x28) = (float)fVar8;
    *(float *)(in_ECX + 0x28) = (float)((float10)*(float *)(*(int *)(in_ECX + 0x70) + 0x18) * fVar8)
    ;
  }
  fVar8 = (float10)FUN_00899a90();
  *(float *)(in_ECX + 0x9c) = (float)fVar8;
  iVar2 = *(int *)(in_ECX + 0x68);
  *(bool *)(in_ECX + 0xb8) = 0 < *(int *)(iVar2 + 0x100);
  if ((*(int *)(iVar2 + 0xc) < 1) || (*(int *)(iVar2 + 0x10) < 1)) {
    *(undefined1 *)(in_ECX + 0xb8) = 0;
  }
  if ((*(int *)(iVar2 + 0x104) < 1) || (*(int *)(iVar2 + 0x108) < 1)) {
    *(undefined1 *)(in_ECX + 0xb8) = 0;
  }
  if ((*(int *)(iVar2 + 0xc) < *(int *)(iVar2 + 0x104)) ||
     (*(int *)(iVar2 + 0x10) < *(int *)(iVar2 + 0x108))) {
    *(undefined1 *)(in_ECX + 0xb8) = 0;
  }
  if (*(float *)(iVar2 + 0x11c) < 1e-06) {
    *(undefined1 *)(in_ECX + 0xb8) = 0;
  }
  if (*(char *)(in_ECX + 0xb8) != '\0') {
    *(undefined4 *)(in_ECX + 0xbc) = *(undefined4 *)(iVar2 + 0x100);
    *(int *)(in_ECX + 0xc0) = *(int *)(iVar2 + 0xc) / *(int *)(iVar2 + 0x104);
    *(float *)(in_ECX + 0xc4) = 1.0 / *(float *)(iVar2 + 0x11c);
    *(float *)(in_ECX + 200) = (float)*(int *)(iVar2 + 0x104) / (float)*(int *)(iVar2 + 0xc);
    *(float *)(in_ECX + 0xcc) = (float)*(int *)(iVar2 + 0x108) / (float)*(int *)(iVar2 + 0x10);
  }
  FUN_00897e90();
  FUN_00897f80();
  FUN_00898070();
  *(undefined4 *)(in_ECX + 0xf8) = DAT_00a7db7c;
  fVar8 = (float10)FUN_006739c0(*(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x50),
                                *(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x54));
  *(float *)(in_ECX + 0xfc) = (float)fVar8;
  fVar8 = (float10)FUN_006739c0(*(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x58),
                                *(undefined4 *)(*(int *)(in_ECX + 0x68) + 0x5c));
  *(float *)(in_ECX + 0x100) = (float)fVar8;
  *(undefined4 *)(in_ECX + 0x104) = 0x3f800000;
  FUN_008983a0();
  cVar4 = FUN_00897d70();
  if ((cVar4 == '\0') && (cVar4 = FUN_00897da0(), cVar4 == '\0')) {
    FUN_00896fd0();
  }
  cVar4 = FUN_004fd0c0(u_models_snow_prt_00a7db50);
  if (cVar4 != '\0') {
    *(undefined1 *)(in_ECX + 0x124) = 1;
  }
  return;
}



/* ============================================================
 * Function: FUN_008c2960 @ 0x008c2960 (size=194)
 * Strings: %s%s.ddt
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_008c2960(void)

{
  char cVar1;
  undefined1 uVar2;
  undefined4 uVar3;
  int in_ECX;
  char *pcVar4;
  undefined4 local_108;
  undefined1 local_104 [236];
  undefined1 *puStack_18;
  
  uVar3 = FUN_004fcc40(*(undefined4 *)(in_ECX + 0x20));
  FUN_00659bb0(local_104,0x104,s__s_s_ddt_00a271c8,uVar3);
  cVar1 = FUN_004ff200(local_104,0);
  if (cVar1 != '\0') {
    cVar1 = FUN_008c35d0(local_104,&local_108);
    if (cVar1 != '\0') {
      pcVar4 = *(char **)(in_ECX + 8);
      uVar2 = (**(code **)(**(int **)(in_ECX + 0x1c) + 0x14))
                        (local_108,pcVar4,in_ECX + 0x10,in_ECX + 0xc,in_ECX + 0xe,
                         *(undefined1 *)(in_ECX + 0x14),*(undefined1 *)(in_ECX + 0x18));
      *puStack_18 = uVar2;
      if ((pcVar4 != (char *)0x0) && (*pcVar4 != '\0')) {
        FUN_0051b780();
      }
      _DAT_00b00d24 = _DAT_00b00d24 + 1;
      return 1;
    }
  }
  return 0;
}



