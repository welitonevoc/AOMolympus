// Auto-decompiled by Ghidra 12.1.4 ARM64 | Program: granny.dll | Subsystem: granny_3d

/* ============================================================
 * Function: _GrannyOpenVersion@20 @ 0x10001300 (size=1397)
 * Strings: GrannyOpenVersion | granny_string | granny | win32 | 10-4-2000 | (C) Copyright 1999-2000 RAD Game Tools, Inc.  All Rights Reserved.
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyOpenVersion_20(char *param_1,char *param_2,char *param_3,char *param_4,uint *param_5)

{
  uint *puVar1;
  undefined1 uVar2;
  bool bVar3;
  char *pcVar4;
  char *pcVar5;
  int iVar6;
  undefined4 uVar7;
  int *piVar8;
  ushort extraout_CX;
  ushort extraout_CX_00;
  ushort extraout_CX_01;
  ushort extraout_CX_02;
  char *pcVar9;
  uint uVar10;
  char *pcVar11;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x1300  60  _GrannyOpenVersion@20 */
  puStack_c = &LAB_1005aabe;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_18 = &DAT_10072190;
  local_1c = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d078);
  pcVar5 = param_1;
  local_8._0_1_ = 1;
  pcVar4 = param_2;
  pcVar9 = param_4;
  pcVar11 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    if (param_1 == (char *)0x0) {
      pcVar4 = (char *)0x0;
    }
    else {
      pcVar4 = FUN_1001a510(param_1);
      pcVar4 = pcVar4 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar4,(uint)pcVar5,1);
    pcVar4 = param_2;
    if (param_2 == (char *)0x0) {
      pcVar5 = (char *)0x0;
    }
    else {
      pcVar5 = FUN_1001a510(param_2);
      pcVar5 = pcVar5 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar5,(uint)pcVar4,1);
    pcVar11 = param_3;
    if (param_3 == (char *)0x0) {
      pcVar5 = (char *)0x0;
    }
    else {
      pcVar5 = FUN_1001a510(param_3);
      pcVar5 = pcVar5 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar5,(uint)pcVar11,1);
    pcVar9 = param_4;
    if (param_4 == (char *)0x0) {
      pcVar5 = (char *)0x0;
    }
    else {
      pcVar5 = FUN_1001a510(param_4);
      pcVar5 = pcVar5 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar5,(uint)pcVar9,1);
    FUN_10019d10(local_e8,0x1006d060,4,(uint)param_5,0);
  }
  local_8._0_1_ = 2;
  bVar3 = FUN_100018d0((int)param_1);
  if (!bVar3) {
    iVar6 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar6;
  }
  bVar3 = FUN_100018d0((int)pcVar4);
  if (!bVar3) {
    iVar6 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar6;
  }
  bVar3 = FUN_100018d0((int)pcVar11);
  if (!bVar3) {
    iVar6 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar6;
  }
  bVar3 = FUN_100018d0((int)pcVar9);
  if (!bVar3) {
    iVar6 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar6;
  }
  uVar7 = FUN_1001a2f0(extraout_CX,param_1,0x1006d058,'\x01');
  if (((((char)uVar7 == '\0') ||
       (uVar7 = FUN_1001a2f0(extraout_CX_00,pcVar4,0x1006d050,'\x01'), (char)uVar7 == '\0')) ||
      (uVar7 = FUN_1001a2f0(extraout_CX_01,pcVar11,0x1006d044,'\x01'), (char)uVar7 == '\0')) ||
     (uVar7 = FUN_1001a2f0(extraout_CX_02,pcVar9,0x1006d000,'\x01'), puVar1 = param_5,
     (char)uVar7 == '\0')) {
    iVar6 = FUN_10019d60(local_e8,0xb);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar6;
  }
  bVar3 = FUN_100018d0((int)param_5);
  if (!bVar3) {
    iVar6 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar6;
  }
  param_1 = operator_new(0x270);
  local_8._0_1_ = 3;
  if (param_1 == (char *)0x0) {
    param_4 = (char *)0x0;
  }
  else {
    param_4 = (char *)FUN_100150a0((undefined4 *)param_1);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (param_4 != (char *)0x0) {
    bVar3 = false;
    uVar10 = 0;
    local_8._0_1_ = uVar2;
    while( true ) {
      pcVar5 = param_4;
      if (bVar3) {
        *puVar1 = DAT_1006e244;
        FUN_1000e550(&DAT_100721f8,(int *)&param_3,puVar1,(int *)&param_4);
        bVar3 = FUN_100155b0((int)param_4);
        pcVar5 = param_4;
        if (bVar3) {
          iVar6 = FUN_10019d60(local_e8,0);
          local_8 = (uint)local_8._1_3_ << 8;
          FUN_10038c00();
          LOCK();
          *local_18 = *local_18 + -1;
          UNLOCK();
          ExceptionList = local_10;
          return iVar6;
        }
        if (param_4 != (char *)0x0) {
          FUN_10015680((undefined4 *)param_4);
          FUN_1004fcf5(pcVar5);
        }
        param_1 = (char *)*puVar1;
        piVar8 = (int *)FUN_10018b40(&DAT_100721f8,&param_2,(uint *)&param_1);
        param_3 = (char *)*piVar8;
        if (param_3 != (char *)0x0) {
          param_4 = *(char **)(param_3 + 0x10);
          FUN_10018c40(&DAT_100721f8,(int *)&param_3);
        }
        iVar6 = FUN_10019d60(local_e8,3);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
        LOCK();
        *local_18 = *local_18 + -1;
        UNLOCK();
        ExceptionList = local_10;
        return iVar6;
      }
      if (0xfff < uVar10) break;
      DAT_1006e244 = DAT_1006e244 + *(int *)(&DAT_1006e248 + ((uint)param_4 >> 2 & 7) * 4);
      piVar8 = (int *)FUN_10018b40(&DAT_100721f8,&param_1,&DAT_1006e244);
      bVar3 = *piVar8 == 0;
      uVar10 = uVar10 + 1;
    }
    if (param_4 != (char *)0x0) {
      FUN_10015680((undefined4 *)param_4);
      FUN_1004fcf5(pcVar5);
    }
    iVar6 = FUN_10019d60(local_e8,2);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
    LOCK();
    *local_18 = *local_18 + -1;
    UNLOCK();
    ExceptionList = local_10;
    return iVar6;
  }
  iVar6 = FUN_10019d60(local_e8,3);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar6;
}



/* ============================================================
 * Function: _GrannyClose@4 @ 0x100018e0 (size=435)
 * Strings: GrannyClose | granny
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyClose_4(char *param_1)

{
  undefined4 *puVar1;
  int iVar2;
  int *piVar3;
  int local_f0 [51];
  undefined4 local_24;
  char *local_20;
  int local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x18e0  9  _GrannyClose@4 */
  puStack_c = &LAB_1005aae3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff04;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_f0,0x100721a0,0x1006d08c);
  local_8._0_1_ = 1;
  if (*(char *)(local_f0[0] + 0x18) != '\0') {
    FUN_10019d10(local_f0,0x1006d060,4,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      local_18 = param_1;
      piVar3 = (int *)FUN_10018b40(&DAT_100721f8,&local_24,(uint *)&local_18);
      local_1c = *piVar3;
      if (local_1c != 0) {
        puVar1 = *(undefined4 **)(local_1c + 0x10);
        FUN_10018c40(&DAT_100721f8,&local_1c);
        if (puVar1 != (undefined4 *)0x0) {
          FUN_10015680(puVar1);
          FUN_1004fcf5((undefined *)puVar1);
        }
        iVar2 = FUN_10019d60(local_f0,0);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_10019d60(local_f0,6);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  iVar2 = FUN_10019d60(local_f0,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyOpenModel@12 @ 0x10001ae0 (size=554)
 * Strings: GrannyOpenModel | granny | granny_string | granny_model
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyOpenModel_12(uint param_1,char *param_2,uint *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  char *pcVar3;
  int iVar4;
  void *this;
  uint *puVar5;
  char *pcVar6;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x1ae0  57  _GrannyOpenModel@12 */
  puStack_c = &LAB_1005ab03;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d0a8);
  local_8._0_1_ = 1;
  puVar5 = param_3;
  pcVar6 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    pcVar6 = param_2;
    if (param_2 == (char *)0x0) {
      pcVar3 = (char *)0x0;
    }
    else {
      pcVar3 = FUN_1001a510(param_2);
      pcVar3 = pcVar3 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar3,(uint)pcVar6,1);
    puVar5 = param_3;
    FUN_10019d10(local_e8,0x1006d098,8,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (uint *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar4 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar2 = FUN_100018d0((int)pcVar6);
  if (!bVar2) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar2 = FUN_100018d0((int)puVar5);
  if (bVar2) {
    *puVar5 = param_1;
    iVar4 = FUN_1000ec00(this,(int)puVar5,(uint)pcVar6,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyCloseModel@8 @ 0x10001d60 (size=311)
 * Strings: GrannyCloseModel | granny_model
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyCloseModel_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x1d60  11  _GrannyCloseModel@8 */
  puStack_c = &LAB_1005ab23;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d0b8);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d098,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_1000ef40(*(void **)(DAT_100721fc + 0x10),&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyOpenAnimation@12 @ 0x10001ee0 (size=554)
 * Strings: GrannyOpenAnimation | granny | granny_string | granny_animation
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyOpenAnimation_12(uint param_1,char *param_2,uint *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  char *pcVar3;
  int iVar4;
  void *this;
  uint *puVar5;
  char *pcVar6;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x1ee0  55  _GrannyOpenAnimation@12 */
  puStack_c = &LAB_1005ab43;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d0e0);
  local_8._0_1_ = 1;
  puVar5 = param_3;
  pcVar6 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    pcVar6 = param_2;
    if (param_2 == (char *)0x0) {
      pcVar3 = (char *)0x0;
    }
    else {
      pcVar3 = FUN_1001a510(param_2);
      pcVar3 = pcVar3 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar3,(uint)pcVar6,1);
    puVar5 = param_3;
    FUN_10019d10(local_e8,0x1006d0cc,8,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (uint *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar4 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar2 = FUN_100018d0((int)pcVar6);
  if (!bVar2) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar2 = FUN_100018d0((int)puVar5);
  if (bVar2) {
    *puVar5 = param_1;
    iVar4 = FUN_1000f040(this,(int)puVar5,pcVar6,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyCloseAnimation@8 @ 0x10002160 (size=311)
 * Strings: GrannyCloseAnimation | granny_animation
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyCloseAnimation_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x2160  10  _GrannyCloseAnimation@8 */
  puStack_c = &LAB_1005ab63;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d0f4);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d0cc,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_1000f280(*(void **)(DAT_100721fc + 0x10),&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyOpenSequence@12 @ 0x100022e0 (size=421)
 * Strings: GrannyOpenSequence | granny_model | granny_sequence
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyOpenSequence_12(uint param_1,undefined4 param_2,uint *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  uint *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x22e0  59  _GrannyOpenSequence@12 */
  puStack_c = &LAB_1005ab83;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d11c);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d098,8,(uint)&param_1,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (uint *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      *puVar4 = param_1;
      iVar3 = FUN_1000f380(this,(int)puVar4,&param_1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyOpenInvisibleSequence@8 @ 0x100024d0 (size=417)
 * Strings: GrannyOpenInvisibleSequence | granny | granny_sequence
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyOpenInvisibleSequence_8(uint param_1,uint *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  uint *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x24d0  56  _GrannyOpenInvisibleSequence@8 */
  puStack_c = &LAB_1005aba3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d130);
  local_8._0_1_ = 1;
  puVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    puVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (uint *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      *puVar4 = param_1;
      iVar3 = FUN_1000f550(this,(int)puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyCloseSequence@8 @ 0x100026c0 (size=311)
 * Strings: GrannyCloseSequence | granny_sequence
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyCloseSequence_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x26c0  13  _GrannyCloseSequence@8 */
  puStack_c = &LAB_1005abc3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d14c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_1000f700(*(void **)(DAT_100721fc + 0x10),&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannySetFilesytem@20 @ 0x10002840 (size=724)
 * Strings: GrannySetFilesytem | granny | granny_open_file_callback | granny_close_file_callback | granny_seek_file_callback | granny_read_file_callback
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetFilesytem_20(char *param_1,int param_2,int param_3,int param_4,int param_5)

{
  void *this;
  int iVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  undefined4 extraout_EDX;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x2840  74  _GrannySetFilesytem@20 */
  puStack_c = &LAB_1005abe3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d1d0);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d1b4,4,(uint)&param_2,1);
    FUN_10019d10(local_ec,0x1006d198,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d17c,4,(uint)&param_4,1);
    FUN_10019d10(local_ec,0x1006d160,4,(uint)&param_5,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      this = *(void **)(DAT_100721fc + 0x10);
      bVar3 = FUN_100018d0(param_2);
      iVar4 = param_3;
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      bVar3 = FUN_100018d0(param_3);
      iVar1 = param_4;
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      bVar3 = FUN_100018d0(param_4);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      bVar3 = FUN_100018d0(param_5);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_1000f7e0(this,param_2,iVar4,iVar1,extraout_EDX,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyResetFilesystem@4 @ 0x10002b60 (size=307)
 * Strings: GrannyResetFilesystem | granny
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyResetFilesystem_4(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x2b60  69  _GrannyResetFilesystem@4 */
  puStack_c = &LAB_1005ac03;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d1e4);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_1000f810(*(void **)(DAT_100721fc + 0x10),local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyAllowTextureFormat@8 @ 0x10002ce0 (size=400)
 * Strings: GrannyAllowTextureFormat | granny | granny_texture_format
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyAllowTextureFormat_8(char *param_1,uint param_2)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x2ce0  7  _GrannyAllowTextureFormat@8 */
  puStack_c = &LAB_1005ac23;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d214);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d1fc,4,(uint)&param_2,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (0xf < param_2) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_10012100(*(void **)(DAT_100721fc + 0x10),param_2,1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyDisallowTextureFormat@8 @ 0x10002ec0 (size=401)
 * Strings: GrannyDisallowTextureFormat | granny | granny_texture_format
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyDisallowTextureFormat_8(char *param_1,uint param_2)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x2ec0  17  _GrannyDisallowTextureFormat@8 */
  puStack_c = &LAB_1005ac43;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d230);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d1fc,4,(uint)&param_2,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (0xf < param_2) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_10012100(*(void **)(DAT_100721fc + 0x10),param_2,0,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetNewTexturesLeft@8 @ 0x100030a0 (size=412)
 * Strings: GrannyGetNewTexturesLeft | granny | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetNewTexturesLeft_8(uint param_1,undefined4 *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x30a0  34  _GrannyGetNewTexturesLeft@8 */
  puStack_c = &LAB_1005ac63;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d25c);
  local_8._0_1_ = 1;
  puVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    puVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (undefined4 *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10012120(this,puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyLockNextNewTexture@8 @ 0x10003290 (size=417)
 * Strings: GrannyLockNextNewTexture | granny | granny_new_texture
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyLockNextNewTexture_8(uint param_1,uint *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  uint *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x3290  50  _GrannyLockNextNewTexture@8 */
  puStack_c = &LAB_1005ac83;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d28c);
  local_8._0_1_ = 1;
  puVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    puVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d278,0x2c,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (uint *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      *puVar4 = param_1;
      iVar3 = FUN_10012140(this,puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyUnlockNewTexture@8 @ 0x10003480 (size=408)
 * Strings: GrannyUnlockNewTexture | granny_new_texture | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyUnlockNewTexture_8(uint *param_1,undefined4 param_2)

{
  uint *puVar1;
  bool bVar2;
  int iVar3;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x3480  97  _GrannyUnlockNewTexture@8 */
  puStack_c = &LAB_1005aca3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d2a8);
  puVar1 = param_1;
  local_8._0_1_ = 1;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d278,0x2c,(uint)param_1,0);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_2,1);
  }
  local_8._0_1_ = 2;
  bVar2 = FUN_100018d0((int)puVar1);
  if (!bVar2) {
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  param_1 = (uint *)*puVar1;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_1);
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      iVar3 = FUN_10012200(*(void **)(DAT_100721fc + 0x10),(undefined *)puVar1,param_2,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
  }
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyGetExpiredTexturesLeft@8 @ 0x10003660 (size=412)
 * Strings: GrannyGetExpiredTexturesLeft | granny | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetExpiredTexturesLeft_8(uint param_1,undefined4 *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x3660  28  _GrannyGetExpiredTexturesLeft@8 */
  puStack_c = &LAB_1005acc3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d2c0);
  local_8._0_1_ = 1;
  puVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    puVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (undefined4 *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10012230(this,puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyGetNextExpiredTextureCookie@8 @ 0x10003850 (size=412)
 * Strings: GrannyGetNextExpiredTextureCookie | granny | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetNextExpiredTextureCookie_8(uint param_1,undefined4 *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x3850  36  _GrannyGetNextExpiredTextureCookie@8 */
  puStack_c = &LAB_1005ace3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d2e0);
  local_8._0_1_ = 1;
  puVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    puVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (undefined4 *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10012250(this,puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyRenewAllTextures@4 @ 0x10003a40 (size=307)
 * Strings: GrannyRenewAllTextures | granny
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyRenewAllTextures_4(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x3a40  68  _GrannyRenewAllTextures@4 */
  puStack_c = &LAB_1005ad03;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d304);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_100122d0(*(void **)(DAT_100721fc + 0x10),local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyLockSequenceForRendering@16 @ 0x10003bc0 (size=531)
 * Strings: GrannyLockSequenceForRendering | granny_sequence | granny_rendering_state_present | granny_rendering_lock
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyLockSequenceForRendering_16
              (uint param_1,undefined4 param_2,uint param_3,undefined4 *param_4)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  undefined4 *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x3bc0  54  _GrannyLockSequenceForRendering@16 */
  puStack_c = &LAB_1005ad23;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d354);
  local_8._0_1_ = 1;
  puVar5 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d334,4,(uint)&param_3,1);
    puVar5 = param_4;
    FUN_10019d10(local_e8,0x1006d31c,8,(uint)param_4,0);
  }
  param_4 = (undefined4 *)param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = param_3,
      uVar2 = (undefined1)local_8, iVar4 != 0)) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if ((param_3 & 0xffffffc0) != 0) {
    iVar4 = FUN_10019d60(local_e8,8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    iVar4 = FUN_10012880(this,&param_1,uVar1,puVar5,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyGetRenderingStatesLeft@12 @ 0x10003e20 (size=416)
 * Strings: GrannyGetRenderingStatesLeft | granny_rendering_lock | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetRenderingStatesLeft_12(uint param_1,undefined4 param_2,undefined4 *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x3e20  41  _GrannyGetRenderingStatesLeft@12 */
  puStack_c = &LAB_1005ad43;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d374);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d31c,8,(uint)&param_1,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (undefined4 *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10012a70(this,puVar4,&param_1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyLockNextRenderingState@12 @ 0x10004010 (size=419)
 * Strings: GrannyLockNextRenderingState | granny_rendering_lock | granny_rendering_state
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyLockNextRenderingState_12(uint param_1,undefined4 param_2,undefined4 *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x4010  51  _GrannyLockNextRenderingState@12 */
  puStack_c = &LAB_1005ad63;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d3ac);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d31c,8,(uint)&param_1,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d394,0xcc,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (undefined4 *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10012b20(this,puVar4,&param_1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyLockRenderingStateTexture@8 @ 0x10004200 (size=509)
 * Strings: GrannyLockRenderingStateTexture | granny_rendering_state | granny_new_texture
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyLockRenderingStateTexture_8(uint param_1,uint *param_2)

{
  void *this;
  bool bVar1;
  int iVar2;
  uint *puVar3;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x4200  52  _GrannyLockRenderingStateTexture@8 */
  puStack_c = &LAB_1005ad83;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d3cc);
  local_8._0_1_ = 1;
  puVar3 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d394,0xcc,param_1,0);
    puVar3 = param_2;
    FUN_10019d10(local_e8,0x1006d278,0x2c,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  bVar1 = FUN_100018d0(param_1);
  if (!bVar1) {
    iVar2 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar2;
  }
  bVar1 = FUN_100018d0((int)puVar3);
  if (!bVar1) {
    iVar2 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar2;
  }
  param_2 = *(uint **)(param_1 + 8);
  if (((DAT_100721fc != 0) && (iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), iVar2 == 0)) &&
     (DAT_100721fc != 0)) {
    this = *(void **)(DAT_100721fc + 0x10);
    *puVar3 = *(uint *)(param_1 + 8);
    iVar2 = FUN_10013060(this,puVar3,param_1,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar2;
  }
  iVar2 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyUnlockRenderingStateTexture@12 @ 0x10004450 (size=531)
 * Strings: GrannyUnlockRenderingStateTexture | granny_rendering_state | granny_new_texture | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyUnlockRenderingStateTexture_12(void *param_1,undefined *param_2,undefined4 param_3)

{
  bool bVar1;
  int iVar2;
  undefined *puVar3;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x4450  100  _GrannyUnlockRenderingStateTexture@12 */
  puStack_c = &LAB_1005ada3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d3ec);
  local_8._0_1_ = 1;
  puVar3 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d394,0xcc,(uint)param_1,0);
    puVar3 = param_2;
    FUN_10019d10(local_e8,0x1006d278,0x2c,(uint)param_2,0);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_3,1);
  }
  local_8._0_1_ = 2;
  bVar1 = FUN_100018d0((int)param_1);
  if (!bVar1) {
    iVar2 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar2;
  }
  bVar1 = FUN_100018d0((int)puVar3);
  if (!bVar1) {
    iVar2 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar2;
  }
  param_2 = *(undefined **)((int)param_1 + 8);
  if (((DAT_100721fc != 0) && (iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), iVar2 == 0)) &&
     (DAT_100721fc != 0)) {
    iVar2 = FUN_10013100(*(void **)(DAT_100721fc + 0x10),puVar3,param_1,param_3,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar2;
  }
  iVar2 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyUnlockRenderingState@4 @ 0x100046b0 (size=385)
 * Strings: GrannyUnlockRenderingState | granny_rendering_state
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyUnlockRenderingState_4(uint *param_1)

{
  uint *puVar1;
  bool bVar2;
  int iVar3;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x46b0  99  _GrannyUnlockRenderingState@4 */
  puStack_c = &LAB_1005adc3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d410);
  puVar1 = param_1;
  local_8._0_1_ = 1;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d394,0xcc,(uint)param_1,0);
  }
  local_8._0_1_ = 2;
  bVar2 = FUN_100018d0((int)puVar1);
  if (!bVar2) {
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  param_1 = (uint *)puVar1[2];
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_1);
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      iVar3 = FUN_100131b0(*(void **)(DAT_100721fc + 0x10),puVar1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
  }
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyUnlockRendering@8 @ 0x10004880 (size=311)
 * Strings: GrannyUnlockRendering | granny_rendering_lock
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyUnlockRendering_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x4880  98  _GrannyUnlockRendering@8 */
  puStack_c = &LAB_1005ade3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d42c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d31c,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10012950(*(void **)(DAT_100721fc + 0x10),(uint *)&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetToolCoordinateSystemForModel@16 @ 0x10004a00 (size=537)
 * Strings: GrannyGetToolCoordinateSystemForModel | granny_model | granny_real32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetToolCoordinateSystemForModel_16
              (uint param_1,undefined4 param_2,undefined4 *param_3,undefined4 *param_4)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  undefined4 *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x4a00  46  _GrannyGetToolCoordinateSystemForModel@16 */
  puStack_c = &LAB_1005ae03;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d454);
  local_8._0_1_ = 1;
  puVar4 = param_4;
  puVar5 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d098,8,(uint)&param_1,1);
    puVar5 = param_3;
    FUN_10019d10(local_e8,0x1006d444,4,(uint)param_3,0);
    puVar4 = param_4;
    FUN_10019d10(local_e8,0x1006d444,4,(uint)param_4,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_4 = (undefined4 *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar3 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar3 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar5);
  if (!bVar2) {
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar4);
  if (bVar2) {
    iVar3 = FUN_10013300(this,(uint)&param_1,puVar5,puVar4,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  iVar3 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyGetToolCoordinateSystemForAnimation@16 @ 0x10004c70 (size=537)
 * Strings: GrannyGetToolCoordinateSystemForAnimation | granny_animation | granny_real32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetToolCoordinateSystemForAnimation_16
              (uint param_1,undefined4 param_2,undefined4 *param_3,undefined4 *param_4)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  undefined4 *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x4c70  45  _GrannyGetToolCoordinateSystemForAnimation@16 */
  puStack_c = &LAB_1005ae23;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d47c);
  local_8._0_1_ = 1;
  puVar4 = param_4;
  puVar5 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d0cc,8,(uint)&param_1,1);
    puVar5 = param_3;
    FUN_10019d10(local_e8,0x1006d444,4,(uint)param_3,0);
    puVar4 = param_4;
    FUN_10019d10(local_e8,0x1006d444,4,(uint)param_4,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_4 = (undefined4 *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar3 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar3 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar5);
  if (!bVar2) {
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar4);
  if (bVar2) {
    iVar3 = FUN_10013380(this,(uint)&param_1,puVar5,puVar4,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  iVar3 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyTransformModel@16 @ 0x10004ee0 (size=525)
 * Strings: GrannyTransformModel | granny_model | granny_real32_array
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyTransformModel_16(char *param_1,undefined4 param_2,float *param_3,int param_4)

{
  void *this;
  float *pfVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  float *extraout_EDX;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x4ee0  94  _GrannyTransformModel@16 */
  puStack_c = &LAB_1005ae43;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d4bc);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d098,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_4,1);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    pfVar1 = param_3;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      this = *(void **)(DAT_100721fc + 0x10);
      bVar3 = FUN_100018d0((int)param_3);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      bVar3 = FUN_100018d0(param_4);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10013460(this,(uint)&param_1,pfVar1,extraout_EDX,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyTransformAnimation@16 @ 0x10005140 (size=525)
 * Strings: GrannyTransformAnimation | granny_animation | granny_real32_array
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyTransformAnimation_16(char *param_1,undefined4 param_2,undefined4 *param_3,int param_4)

{
  void *this;
  undefined4 *puVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  float *extraout_EDX;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x5140  93  _GrannyTransformAnimation@16 */
  puStack_c = &LAB_1005ae63;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d4d4);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d0cc,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_4,1);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    puVar1 = param_3;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      this = *(void **)(DAT_100721fc + 0x10);
      bVar3 = FUN_100018d0((int)param_3);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      bVar3 = FUN_100018d0(param_4);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10013670(this,&param_1,puVar1,extraout_EDX,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyRecommendTransform@28 @ 0x100053a0 (size=963)
 * Strings: GrannyRecommendTransform | granny | granny_real32_array | granny_real32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyRecommendTransform_28
              (uint param_1,float *param_2,float *param_3,undefined4 *param_4,int param_5,
              undefined4 *param_6,undefined4 *param_7)

{
  undefined4 *puVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  float *extraout_EDX;
  undefined4 *puVar5;
  undefined4 *puVar6;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x53a0  61  _GrannyRecommendTransform@28 */
  puStack_c = &LAB_1005ae83;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d4f0);
  local_8._0_1_ = 1;
  puVar5 = param_7;
  puVar6 = param_6;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d4a8,0,(uint)&param_2,1);
    FUN_10019d10(local_e8,0x1006d4a8,0,(uint)&param_3,1);
    FUN_10019d10(local_e8,0x1006d4a8,0,(uint)&param_4,1);
    FUN_10019d10(local_e8,0x1006d4a8,0,(uint)&param_5,1);
    puVar6 = param_6;
    FUN_10019d10(local_e8,0x1006d444,4,(uint)param_6,0);
    puVar5 = param_7;
    FUN_10019d10(local_e8,0x1006d444,4,(uint)param_7,0);
  }
  param_7 = (undefined4 *)param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_7), uVar2 = (undefined1)local_8, iVar4 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  param_7 = *(undefined4 **)(DAT_100721fc + 0x10);
  bVar3 = FUN_100018d0((int)param_2);
  if (!bVar3) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)param_3);
  puVar1 = param_4;
  if (!bVar3) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)param_4);
  if (!bVar3) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0(param_5);
  if (!bVar3) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar6);
  if (!bVar3) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    iVar4 = FUN_100137f0(param_7,param_2,param_3,puVar1,extraout_EDX,puVar6,puVar5,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyGetNewMeshesLeft@8 @ 0x100057b0 (size=412)
 * Strings: GrannyGetNewMeshesLeft | granny | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetNewMeshesLeft_8(uint param_1,int *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  int *piVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x57b0  33  _GrannyGetNewMeshesLeft@8 */
  puStack_c = &LAB_1005aea3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d50c);
  local_8._0_1_ = 1;
  piVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    piVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (int *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)piVar4);
    if (bVar2) {
      iVar3 = FUN_100122f0(this,piVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyLockNextNewMesh@12 @ 0x100059a0 (size=527)
 * Strings: GrannyLockNextNewMesh | granny | granny_rendering_state_present | granny_rendering_state
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyLockNextNewMesh_12(uint param_1,uint param_2,uint *param_3)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  uint *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x59a0  49  _GrannyLockNextNewMesh@12 */
  puStack_c = &LAB_1005aec3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d524);
  local_8._0_1_ = 1;
  puVar5 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d334,4,(uint)&param_2,1);
    puVar5 = param_3;
    FUN_10019d10(local_e8,0x1006d394,0xcc,(uint)param_3,0);
  }
  param_3 = (uint *)param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = param_2,
      uVar2 = (undefined1)local_8, iVar4 != 0)) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if ((param_2 & 0xffffffc0) != 0) {
    iVar4 = FUN_10019d60(local_e8,8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    *puVar5 = param_1;
    iVar4 = FUN_10012390(this,uVar1,(int)puVar5,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyUnlockNewMesh@8 @ 0x10005c00 (size=411)
 * Strings: GrannyUnlockNewMesh | granny_rendering_state | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyUnlockNewMesh_8(uint *param_1,uint param_2)

{
  uint *puVar1;
  bool bVar2;
  int iVar3;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x5c00  96  _GrannyUnlockNewMesh@8 */
  puStack_c = &LAB_1005aee3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d53c);
  puVar1 = param_1;
  local_8._0_1_ = 1;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d394,0xcc,(uint)param_1,0);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_2,1);
  }
  local_8._0_1_ = 2;
  bVar2 = FUN_100018d0((int)puVar1);
  if (!bVar2) {
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  param_1 = (uint *)*puVar1;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_1);
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      iVar3 = FUN_10012540(*(void **)(DAT_100721fc + 0x10),puVar1,param_2,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
  }
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyGetExpiredMeshesLeft@8 @ 0x10005df0 (size=412)
 * Strings: GrannyGetExpiredMeshesLeft | granny | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetExpiredMeshesLeft_8(uint param_1,int *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  int *piVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x5df0  27  _GrannyGetExpiredMeshesLeft@8 */
  puStack_c = &LAB_1005af03;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d550);
  local_8._0_1_ = 1;
  piVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    piVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (int *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)piVar4);
    if (bVar2) {
      iVar3 = FUN_10012680(this,piVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyGetNextExpiredMeshCookie@8 @ 0x10005fe0 (size=412)
 * Strings: GrannyGetNextExpiredMeshCookie | granny | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetNextExpiredMeshCookie_8(uint param_1,undefined4 *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x5fe0  35  _GrannyGetNextExpiredMeshCookie@8 */
  puStack_c = &LAB_1005af23;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d56c);
  local_8._0_1_ = 1;
  puVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    puVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (undefined4 *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10012720(this,puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyRenewAllMeshes@4 @ 0x100061d0 (size=307)
 * Strings: GrannyRenewAllMeshes | granny
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyRenewAllMeshes_4(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x61d0  67  _GrannyRenewAllMeshes@4 */
  puStack_c = &LAB_1005af43;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d58c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_100127d0(*(void **)(DAT_100721fc + 0x10),local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyAddAnimation@16 @ 0x10006350 (size=407)
 * Strings: GrannyAddAnimation | granny_sequence | granny_animation
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyAddAnimation_16(char *param_1,undefined4 param_2,char *param_3)

{
  char *pcVar1;
  undefined1 uVar2;
  int iVar3;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x6350  1  _GrannyAddAnimation@16 */
  puStack_c = &LAB_1005af63;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d5a4);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d0cc,8,(uint)&param_3,1);
  }
  pcVar1 = param_1;
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar2 = (undefined1)local_8;
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      if (param_3 != pcVar1) {
        iVar3 = FUN_10019d60(local_ec,10);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar3;
      }
      iVar3 = FUN_10011150(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,(int)&param_3,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
  }
  local_8._0_1_ = uVar2;
  iVar3 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyAddControlledAnimation@20 @ 0x10006530 (size=515)
 * Strings: GrannyAddControlledAnimation | granny_sequence | granny_animation | granny_control
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyAddControlledAnimation_20
              (uint param_1,undefined4 param_2,uint param_3,undefined4 param_4,uint *param_5)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  uint *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x6530  2  _GrannyAddControlledAnimation@20 */
  puStack_c = &LAB_1005af83;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d5c8);
  local_8._0_1_ = 1;
  puVar5 = param_5;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d0cc,8,(uint)&param_3,1);
    puVar5 = param_5;
    FUN_10019d10(local_e8,0x1006d5b8,0xc,(uint)param_5,0);
  }
  uVar1 = param_1;
  param_5 = (uint *)param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_5), uVar2 = (undefined1)local_8, iVar4 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if (param_3 != uVar1) {
    iVar4 = FUN_10019d60(local_e8,10);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    *puVar5 = param_1;
    iVar4 = FUN_10011220(this,(int)puVar5,(int)&param_1,&param_3,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyAddControlledRebasedAnimation@36 @ 0x10006780 (size=727)
 * Strings: GrannyAddControlledRebasedAnimation | granny_sequence | granny_animation | granny_model | granny_control
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyAddControlledRebasedAnimation_36
              (uint param_1,undefined4 param_2,uint param_3,undefined4 param_4,uint param_5,
              undefined4 param_6,uint param_7,undefined4 param_8,uint *param_9)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  uint *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x6780  5  _GrannyAddControlledRebasedAnimation@36 */
  puStack_c = &LAB_1005afa3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d5e8);
  local_8._0_1_ = 1;
  puVar5 = param_9;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d0cc,8,(uint)&param_3,1);
    FUN_10019d10(local_e8,0x1006d098,8,(uint)&param_5,1);
    FUN_10019d10(local_e8,0x1006d098,8,(uint)&param_7,1);
    puVar5 = param_9;
    FUN_10019d10(local_e8,0x1006d5b8,0xc,(uint)param_9,0);
  }
  uVar1 = param_1;
  param_9 = (uint *)param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_9), uVar2 = (undefined1)local_8, iVar4 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if (param_3 != uVar1) {
    iVar4 = FUN_10019d60(local_e8,10);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if (param_5 == uVar1) {
    if (param_7 != uVar1) {
      iVar4 = FUN_10019d60(local_e8,10);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
    bVar3 = FUN_100018d0((int)puVar5);
    if (bVar3) {
      *puVar5 = param_1;
      iVar4 = FUN_100113f0(this,(int)puVar5,(int)&param_1,(int *)&param_3,(int *)&param_5,
                           (uint)&param_7,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,10);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyAddControlledIK@40 @ 0x10006aa0 (size=631)
 * Strings: GrannyAddControlledIK | granny_sequence | granny_uint32 | granny_real64 | granny_control
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyAddControlledIK_40
              (uint param_1,undefined4 param_2,uint param_3,uint *param_4,uint param_5,
              undefined4 param_6,uint param_7,undefined4 param_8,undefined4 param_9,uint *param_10)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  uint *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x6aa0  3  _GrannyAddControlledIK@40 */
  puStack_c = &LAB_1005afc3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d61c);
  local_8._0_1_ = 1;
  puVar5 = param_10;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_3,1);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_4,1);
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_5,1);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_7,1);
    FUN_10019d10(local_e8,0x1006d60c,8,(uint)&param_8,1);
    puVar5 = param_10;
    FUN_10019d10(local_e8,0x1006d5b8,0xc,(uint)param_10,0);
  }
  uVar1 = param_1;
  param_10 = (uint *)param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_10), uVar2 = (undefined1)local_8,
      iVar4 != 0)) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if (param_5 != uVar1) {
    iVar4 = FUN_10019d60(local_e8,10);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    *puVar5 = param_1;
    iVar4 = FUN_10011610(this,(int)puVar5,(int)&param_1,param_3,param_4,&param_5,param_7,param_8,
                         param_9,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyHasControlExpired@16 @ 0x10006d60 (size=416)
 * Strings: GrannyHasControlExpired | granny_control | granny_bool
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyHasControlExpired_16(uint param_1,undefined4 param_2,undefined4 param_3,uint *param_4)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  uint *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x6d60  48  _GrannyHasControlExpired@16 */
  puStack_c = &LAB_1005afe3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d640);
  local_8._0_1_ = 1;
  puVar4 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d5b8,0xc,(uint)&param_1,1);
    puVar4 = param_4;
    FUN_10019d10(local_e8,0x1006d634,4,(uint)param_4,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_4 = (uint *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_100118b0(this,puVar4,(uint)&param_1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyReleaseControlledAnimation@12 @ 0x10006f50 (size=311)
 * Strings: GrannyReleaseControlledAnimation | granny_control
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyReleaseControlledAnimation_12(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x6f50  64  _GrannyReleaseControlledAnimation@12 */
  puStack_c = &LAB_1005b003;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d658);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d5b8,0xc,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10011950(*(void **)(DAT_100721fc + 0x10),&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyRemoveControlledAnimation@12 @ 0x100070d0 (size=311)
 * Strings: GrannyRemoveControlledAnimation | granny_control
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyRemoveControlledAnimation_12(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x70d0  65  _GrannyRemoveControlledAnimation@12 */
  puStack_c = &LAB_1005b023;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d67c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d5b8,0xc,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10011a50(*(void **)(DAT_100721fc + 0x10),&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyRemoveUncontrolledAnimations@8 @ 0x10007250 (size=311)
 * Strings: GrannyRemoveUncontrolledAnimations | granny_sequence
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyRemoveUncontrolledAnimations_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x7250  66  _GrannyRemoveUncontrolledAnimations@8 */
  puStack_c = &LAB_1005b043;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d69c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10011b70(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetAnimationParameter@20 @ 0x100073d0 (size=443)
 * Strings: GrannyGetAnimationParameter | granny_control | granny_animation_parameter | granny_real64
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetAnimationParameter_20
              (uint param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4,double *param_5
              )

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  double *pdVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x73d0  19  _GrannyGetAnimationParameter@20 */
  puStack_c = &LAB_1005b063;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d6dc);
  local_8._0_1_ = 1;
  pdVar4 = param_5;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d5b8,0xc,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d6c0,4,(uint)&param_4,1);
    pdVar4 = param_5;
    FUN_10019d10(local_e8,0x1006d60c,8,(uint)param_5,0);
  }
  param_5 = (double *)param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_5), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)pdVar4);
    if (bVar2) {
      iVar3 = FUN_10011be0(this,pdVar4,param_4,&param_1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetAnimationParameter@24 @ 0x100075e0 (size=369)
 * Strings: GrannySetAnimationParameter | granny_control | granny_animation_parameter | granny_real64
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetAnimationParameter_24
              (char *param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4,
              undefined4 param_5,undefined4 param_6)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x75e0  70  _GrannySetAnimationParameter@24 */
  puStack_c = &LAB_1005b083;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d6f8);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d5b8,0xc,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d6c0,4,(uint)&param_4,1);
    FUN_10019d10(local_ec,0x1006d60c,8,(uint)&param_5,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10011d80(*(void **)(DAT_100721fc + 0x10),param_5,param_6,param_4,(int)&param_1,
                           local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannySetControlPriority@16 @ 0x100077a0 (size=338)
 * Strings: GrannySetControlPriority | granny_control | granny_real32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetControlPriority_16(char *param_1,undefined4 param_2,undefined4 param_3,float param_4)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x77a0  72  _GrannySetControlPriority@16 */
  puStack_c = &LAB_1005b0a3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d714);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d5b8,0xc,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d444,4,(uint)&param_4,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10012030(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,param_4,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannySetSequencePosition@12 @ 0x10007940 (size=413)
 * Strings: GrannySetSequencePosition | granny_sequence | granny_real32_array
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetSequencePosition_12(char *param_1,undefined4 param_2,undefined4 *param_3)

{
  undefined4 *puVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x7940  88  _GrannySetSequencePosition@12 */
  puStack_c = &LAB_1005b0c3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d730);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_3,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    puVar1 = param_3;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      bVar3 = FUN_100018d0((int)param_3);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10014af0(this,(uint)&param_1,puVar1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannySetSequenceOrientationQ@12 @ 0x10007b30 (size=413)
 * Strings: GrannySetSequenceOrientationQ | granny_sequence | granny_real32_array
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetSequenceOrientationQ_12(char *param_1,undefined4 param_2,float *param_3)

{
  float *pfVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x7b30  87  _GrannySetSequenceOrientationQ@12 */
  puStack_c = &LAB_1005b0e3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d74c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_3,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    pfVar1 = param_3;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      bVar3 = FUN_100018d0((int)param_3);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10014b80(this,(float)&param_1,pfVar1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannySetSequenceOrientationM@12 @ 0x10007d20 (size=413)
 * Strings: GrannySetSequenceOrientationM | granny_sequence | granny_real32_array
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetSequenceOrientationM_12(char *param_1,undefined4 param_2,float *param_3)

{
  float *pfVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x7d20  86  _GrannySetSequenceOrientationM@12 */
  puStack_c = &LAB_1005b103;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d76c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_3,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    pfVar1 = param_3;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      bVar3 = FUN_100018d0((int)param_3);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10014c80(this,(float)&param_1,pfVar1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyGetCurrentTime@8 @ 0x10007f10 (size=412)
 * Strings: GrannyGetCurrentTime | granny | granny_real64
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetCurrentTime_8(uint param_1,double *param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  double *pdVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x7f10  26  _GrannyGetCurrentTime@8 */
  puStack_c = &LAB_1005b123;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d78c);
  local_8._0_1_ = 1;
  pdVar4 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    pdVar4 = param_2;
    FUN_10019d10(local_e8,0x1006d60c,8,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_2 = (double *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_2), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)pdVar4);
    if (bVar2) {
      iVar3 = FUN_100120a0(this,pdVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyAdvanceTime@12 @ 0x10008100 (size=337)
 * Strings: GrannyAdvanceTime | granny | granny_real64
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyAdvanceTime_12(char *param_1,double param_2)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x8100  6  _GrannyAdvanceTime@12 */
  puStack_c = &LAB_1005b143;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d7a4);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d60c,8,(uint)&param_2,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_100120c0(*(void **)(DAT_100721fc + 0x10),(float)param_2,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyOpenPose@12 @ 0x100082a0 (size=445)
 * Strings: GrannyOpenPose | granny | granny_uint32 | granny_pose
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyOpenPose_12(uint param_1,undefined4 *param_2,uint *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  uint *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x82a0  58  _GrannyOpenPose@12 */
  puStack_c = &LAB_1005b163;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d7c4);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_2,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d7b8,8,(uint)param_3,0);
  }
  param_3 = (uint *)param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      *puVar4 = param_1;
      iVar3 = FUN_1000fc00(this,param_1,param_2,(int)puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyClosePose@8 @ 0x100084b0 (size=311)
 * Strings: GrannyClosePose | granny_pose
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyClosePose_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x84b0  12  _GrannyClosePose@8 */
  puStack_c = &LAB_1005b183;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d7d4);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_1000fd70(*(void **)(DAT_100721fc + 0x10),&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannySetPoseRelative@12 @ 0x10008630 (size=338)
 * Strings: GrannySetPoseRelative | granny_pose | granny_bool
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetPoseRelative_12(char *param_1,undefined4 param_2,int param_3)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x8630  81  _GrannySetPoseRelative@12 */
  puStack_c = &LAB_1005b1a3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d7e4);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d634,4,(uint)&param_3,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_1000fe70(*(void **)(DAT_100721fc + 0x10),&param_1,param_3,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannySetPoseBoneName@16 @ 0x100087d0 (size=459)
 * Strings: GrannySetPoseBoneName | granny_pose | granny_uint32 | granny_string
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetPoseBoneName_16(uint param_1,undefined4 param_2,uint param_3,char *param_4)

{
  undefined1 uVar1;
  bool bVar2;
  char *pcVar3;
  int iVar4;
  void *this;
  char *pcVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x87d0  76  _GrannySetPoseBoneName@16 */
  puStack_c = &LAB_1005b1c3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d7fc);
  local_8._0_1_ = 1;
  pcVar5 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_3,1);
    pcVar5 = param_4;
    if (param_4 == (char *)0x0) {
      pcVar3 = (char *)0x0;
    }
    else {
      pcVar3 = FUN_1001a510(param_4);
      pcVar3 = pcVar3 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar3,(uint)pcVar5,1);
  }
  param_4 = (char *)param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc != 0) &&
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar4 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)pcVar5);
    if (bVar2) {
      iVar4 = FUN_1000fef0(this,&param_1,param_3,pcVar5,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  local_8._0_1_ = uVar1;
  iVar4 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyGetPoseBoneIndexFromName@16 @ 0x100089f0 (size=553)
 * Strings: GrannyGetPoseBoneIndexFromName | granny_pose | granny_string | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetPoseBoneIndexFromName_16(uint param_1,undefined4 param_2,char *param_3,uint *param_4)

{
  undefined1 uVar1;
  bool bVar2;
  char *pcVar3;
  int iVar4;
  void *this;
  char *pcVar5;
  uint *puVar6;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x89f0  38  _GrannyGetPoseBoneIndexFromName@16 */
  puStack_c = &LAB_1005b1e3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d814);
  local_8._0_1_ = 1;
  pcVar5 = param_3;
  puVar6 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d7b8,8,(uint)&param_1,1);
    pcVar5 = param_3;
    if (param_3 == (char *)0x0) {
      pcVar3 = (char *)0x0;
    }
    else {
      pcVar3 = FUN_1001a510(param_3);
      pcVar3 = pcVar3 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar3,(uint)pcVar5,1);
    puVar6 = param_4;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_4,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_4 = (uint *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar4 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar2 = FUN_100018d0((int)pcVar5);
  if (!bVar2) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar2 = FUN_100018d0((int)puVar6);
  if (bVar2) {
    iVar4 = FUN_1000ffc0(this,&param_1,pcVar5,puVar6,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyCopyPoseBoneFromSequence@20 @ 0x10008c70 (size=434)
 * Strings: GrannyCopyPoseBoneFromSequence | granny_pose | granny_sequence | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyCopyPoseBoneFromSequence_20
              (char *param_1,undefined4 param_2,char *param_3,undefined4 param_4,int param_5)

{
  char *pcVar1;
  undefined1 uVar2;
  int iVar3;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x8c70  14  _GrannyCopyPoseBoneFromSequence@20 */
  puStack_c = &LAB_1005b203;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d834);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_5,1);
  }
  pcVar1 = param_1;
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar2 = (undefined1)local_8;
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      if (param_3 != pcVar1) {
        iVar3 = FUN_10019d60(local_ec,10);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar3;
      }
      iVar3 = FUN_10010090(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,(uint)&param_3,param_5,
                           local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
  }
  local_8._0_1_ = uVar2;
  iVar3 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyCopyPoseBonesFromSequence@16 @ 0x10008e70 (size=407)
 * Strings: GrannyCopyPoseBonesFromSequence | granny_pose | granny_sequence
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyCopyPoseBonesFromSequence_16(char *param_1,undefined4 param_2,char *param_3)

{
  char *pcVar1;
  undefined1 uVar2;
  int iVar3;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x8e70  15  _GrannyCopyPoseBonesFromSequence@16 */
  puStack_c = &LAB_1005b223;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d854);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_3,1);
  }
  pcVar1 = param_1;
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar2 = (undefined1)local_8;
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      if (param_3 != pcVar1) {
        iVar3 = FUN_10019d60(local_ec,10);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar3;
      }
      iVar3 = FUN_10010160(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,&param_3,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
  }
  local_8._0_1_ = uVar2;
  iVar3 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetPoseBonePosition@20 @ 0x10009050 (size=532)
 * Strings: GrannySetPoseBonePosition | granny_pose | granny_uint32 | granny_real32_array | granny_transform_operation
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetPoseBonePosition_20
              (char *param_1,undefined4 param_2,uint param_3,float *param_4,uint param_5)

{
  float *pfVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x9050  79  _GrannySetPoseBonePosition@20 */
  puStack_c = &LAB_1005b243;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d890);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_4,1);
    FUN_10019d10(local_ec,0x1006d874,4,(uint)&param_5,1);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    pfVar1 = param_4;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      bVar3 = FUN_100018d0((int)param_4);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      if (2 < param_5) {
        iVar4 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10010250(this,(uint)&param_1,param_3,pfVar1,param_5,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannySetPoseBoneOrientationQ@20 @ 0x100092b0 (size=536)
 * Strings: GrannySetPoseBoneOrientationQ | granny_pose | granny_uint32 | granny_real32_array | granny_transform_operation
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetPoseBoneOrientationQ_20
              (char *param_1,uint param_2,float param_3,float *param_4,uint param_5)

{
  float *pfVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x92b0  78  _GrannySetPoseBoneOrientationQ@20 */
  puStack_c = &LAB_1005b263;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d8ac);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_4,1);
    FUN_10019d10(local_ec,0x1006d874,4,(uint)&param_5,1);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    pfVar1 = param_4;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      bVar3 = FUN_100018d0((int)param_4);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      if (2 < param_5) {
        iVar4 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10010320(this,param_1,param_2,param_3,pfVar1,param_5,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannySetPoseBoneOrientationM@20 @ 0x10009510 (size=536)
 * Strings: GrannySetPoseBoneOrientationM | granny_pose | granny_uint32 | granny_real32_array | granny_transform_operation
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetPoseBoneOrientationM_20
              (char *param_1,uint param_2,uint param_3,float *param_4,uint param_5)

{
  float *pfVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x9510  77  _GrannySetPoseBoneOrientationM@20 */
  puStack_c = &LAB_1005b283;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d8cc);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_4,1);
    FUN_10019d10(local_ec,0x1006d874,4,(uint)&param_5,1);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    pfVar1 = param_4;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      bVar3 = FUN_100018d0((int)param_4);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      if (2 < param_5) {
        iVar4 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10010450(this,param_1,param_2,param_3,pfVar1,param_5,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannySetPoseBoneScaleShearM@20 @ 0x10009770 (size=536)
 * Strings: GrannySetPoseBoneScaleShearM | granny_pose | granny_uint32 | granny_real32_array | granny_transform_operation
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetPoseBoneScaleShearM_20
              (char *param_1,uint param_2,uint param_3,undefined4 *param_4,uint param_5)

{
  undefined4 *puVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x9770  80  _GrannySetPoseBoneScaleShearM@20 */
  puStack_c = &LAB_1005b2a3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d8ec);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d4a8,0,(uint)&param_4,1);
    FUN_10019d10(local_ec,0x1006d874,4,(uint)&param_5,1);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    puVar1 = param_4;
    uVar2 = (undefined1)local_8;
    if ((iVar4 == 0) && (DAT_100721fc != 0)) {
      bVar3 = FUN_100018d0((int)param_4);
      if (!bVar3) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      if (2 < param_5) {
        iVar4 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_100106c0(this,param_1,param_2,param_3,puVar1,param_5,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar2;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyAddControlledPose@28 @ 0x100099d0 (size=562)
 * Strings: GrannyAddControlledPose | granny_sequence | granny_pose | granny_real64 | granny_control
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyAddControlledPose_28
              (uint param_1,void *param_2,uint param_3,uint param_4,uint *param_5,undefined4 param_6
              ,uint *param_7)

{
  void *this;
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  uint extraout_EDX;
  uint *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x99d0  4  _GrannyAddControlledPose@28 */
  puStack_c = &LAB_1005b2c3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d90c);
  local_8._0_1_ = 1;
  puVar5 = param_7;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d7b8,8,(uint)&param_3,1);
    FUN_10019d10(local_e8,0x1006d60c,8,(uint)&param_5,1);
    puVar5 = param_7;
    FUN_10019d10(local_e8,0x1006d5b8,0xc,(uint)param_7,0);
  }
  uVar1 = param_1;
  param_7 = (uint *)param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_7), uVar2 = (undefined1)local_8, iVar4 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  this = *(void **)(DAT_100721fc + 0x10);
  if (param_3 != uVar1) {
    iVar4 = FUN_10019d60(local_e8,10);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    *puVar5 = param_1;
    iVar4 = FUN_100107f0(this,param_1,param_2,extraout_EDX,param_4,param_5,param_6,(int)puVar5,
                         local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyWearSequence@16 @ 0x10009c50 (size=407)
 * Strings: GrannyWearSequence | granny_sequence
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyWearSequence_16(char *param_1,undefined4 param_2,char *param_3)

{
  char *pcVar1;
  undefined1 uVar2;
  int iVar3;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x9c50  101  _GrannyWearSequence@16 */
  puStack_c = &LAB_1005b2e3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d924);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_3,1);
  }
  pcVar1 = param_1;
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar2 = (undefined1)local_8;
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      if (param_3 != pcVar1) {
        iVar3 = FUN_10019d60(local_ec,10);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar3;
      }
      iVar3 = FUN_10010ae0(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,(int)&param_3,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
  }
  local_8._0_1_ = uVar2;
  iVar3 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyStopWearingSequence@8 @ 0x10009e30 (size=311)
 * Strings: GrannyStopWearingSequence | granny_sequence
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyStopWearingSequence_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x9e30  92  _GrannyStopWearingSequence@8 */
  puStack_c = &LAB_1005b303;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d938);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10010bb0(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyAttachSequence@32 @ 0x10009fb0 (size=652)
 * Strings: GrannyAttachSequence | granny_sequence | granny_uint32 | granny_degrees_of_freedom
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyAttachSequence_32
              (char *param_1,undefined4 param_2,uint param_3,char *param_4,undefined4 param_5,
              uint param_6,uint param_7,uint param_8)

{
  char *pcVar1;
  undefined1 uVar2;
  int iVar3;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0x9fb0  8  _GrannyAttachSequence@32 */
  puStack_c = &LAB_1005b323;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d970);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_4,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_6,1);
    FUN_10019d10(local_ec,0x1006d954,4,(uint)&param_7,1);
    FUN_10019d10(local_ec,0x1006d954,4,(uint)&param_8,1);
  }
  pcVar1 = param_1;
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar2 = (undefined1)local_8;
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      if (param_4 != pcVar1) {
        iVar3 = FUN_10019d60(local_ec,10);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar3;
      }
      if ((param_7 & 0xfffffe00) != 0) {
        iVar3 = FUN_10019d60(local_ec,8);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar3;
      }
      if ((param_8 & 0xfffffe00) != 0) {
        iVar3 = FUN_10019d60(local_ec,8);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar3;
      }
      iVar3 = FUN_10010bd0(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,param_3,(int)&param_4,
                           param_6,param_7,param_8,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
  }
  local_8._0_1_ = uVar2;
  iVar3 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyDetachSequence@8 @ 0x1000a290 (size=311)
 * Strings: GrannyDetachSequence | granny_sequence
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyDetachSequence_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xa290  16  _GrannyDetachSequence@8 */
  puStack_c = &LAB_1005b343;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d988);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10010d00(*(void **)(DAT_100721fc + 0x10),(uint)&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetSequenceEnabled@12 @ 0x1000a410 (size=416)
 * Strings: GrannyGetSequenceEnabled | granny_sequence | granny_bool
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetSequenceEnabled_12(uint param_1,undefined4 param_2,uint *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  uint *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xa410  43  _GrannyGetSequenceEnabled@12 */
  puStack_c = &LAB_1005b363;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d9a0);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d634,4,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (uint *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10010da0(this,puVar4,(uint)&param_1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetSequenceEnabled@12 @ 0x1000a600 (size=349)
 * Strings: GrannySetSequenceEnabled | granny_sequence | granny_bool
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetSequenceEnabled_12(char *param_1,undefined4 param_2,int param_3)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xa600  85  _GrannySetSequenceEnabled@12 */
  puStack_c = &LAB_1005b383;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d9bc);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d634,4,(uint)&param_3,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10010e10(*(void **)(DAT_100721fc + 0x10),(uint)(param_3 != 0),(uint)&param_1,
                           local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetSequenceAccumulating@12 @ 0x1000a7b0 (size=416)
 * Strings: GrannyGetSequenceAccumulating | granny_sequence | granny_bool
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetSequenceAccumulating_12(uint param_1,undefined4 param_2,uint *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  uint *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xa7b0  42  _GrannyGetSequenceAccumulating@12 */
  puStack_c = &LAB_1005b3a3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006d9d8);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d634,4,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (uint *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10010e80(this,puVar4,(uint)&param_1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetSequenceAccumulating@12 @ 0x1000a9a0 (size=349)
 * Strings: GrannySetSequenceAccumulating | granny_sequence | granny_bool
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetSequenceAccumulating_12(char *param_1,undefined4 param_2,int param_3)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xa9a0  84  _GrannySetSequenceAccumulating@12 */
  puStack_c = &LAB_1005b3c3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006d9f8);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006d634,4,(uint)&param_3,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10010ef0(*(void **)(DAT_100721fc + 0x10),(uint)(param_3 != 0),(uint)&param_1,
                           local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannySplitSequence@16 @ 0x1000ab50 (size=449)
 * Strings: GrannySplitSequence | granny_sequence | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySplitSequence_16(void *param_1,uint param_2,uint *param_3,undefined4 *param_4)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xab50  91  _GrannySplitSequence@16 */
  puStack_c = &LAB_1005b3e3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006da18);
  local_8._0_1_ = 1;
  puVar4 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_3,1);
    puVar4 = param_4;
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)param_4,0);
  }
  param_4 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      *puVar4 = param_1;
      iVar3 = FUN_10010f60(this,param_1,param_2,param_3,(int)puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyGetBoneCount@12 @ 0x1000ad60 (size=416)
 * Strings: GrannyGetBoneCount | granny_sequence | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetBoneCount_12(uint param_1,undefined4 param_2,undefined4 *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xad60  21  _GrannyGetBoneCount@12 */
  puStack_c = &LAB_1005b403;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006da2c);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (undefined4 *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10013a20(this,puVar4,&param_1,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyGetBoneIndexFromName@16 @ 0x1000af50 (size=553)
 * Strings: GrannyGetBoneIndexFromName | granny_sequence | granny_string | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetBoneIndexFromName_16(uint param_1,undefined4 param_2,char *param_3,uint *param_4)

{
  undefined1 uVar1;
  bool bVar2;
  char *pcVar3;
  int iVar4;
  void *this;
  char *pcVar5;
  uint *puVar6;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xaf50  22  _GrannyGetBoneIndexFromName@16 */
  puStack_c = &LAB_1005b423;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006da40);
  local_8._0_1_ = 1;
  pcVar5 = param_3;
  puVar6 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    pcVar5 = param_3;
    if (param_3 == (char *)0x0) {
      pcVar3 = (char *)0x0;
    }
    else {
      pcVar3 = FUN_1001a510(param_3);
      pcVar3 = pcVar3 + 1;
    }
    FUN_10019d10(local_e8,0x1006d068,(uint)pcVar3,(uint)pcVar5,1);
    puVar6 = param_4;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_4,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_4 = (uint *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar4 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar2 = FUN_100018d0((int)pcVar5);
  if (!bVar2) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar2 = FUN_100018d0((int)puVar6);
  if (bVar2) {
    iVar4 = FUN_10013aa0(this,puVar6,(int)pcVar5,&param_1,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyGetBoneState@20 @ 0x1000b1d0 (size=553)
 * Strings: GrannyGetBoneState | granny_sequence | granny_uint32 | granny_transform_state_present | granny_transform_state
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetBoneState_20
              (uint param_1,undefined4 param_2,uint param_3,uint param_4,undefined4 *param_5)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  undefined4 *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xb1d0  23  _GrannyGetBoneState@20 */
  puStack_c = &LAB_1005b443;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006da94);
  local_8._0_1_ = 1;
  puVar5 = param_5;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_3,1);
    FUN_10019d10(local_e8,0x1006da74,4,(uint)&param_4,1);
    puVar5 = param_5;
    FUN_10019d10(local_e8,0x1006da5c,0xdc,(uint)param_5,0);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_5 = (undefined4 *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_5), uVar1 = param_4,
      uVar2 = (undefined1)local_8, iVar4 != 0)) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if ((param_4 & 0xfffffe00) != 0) {
    iVar4 = FUN_10019d60(local_e8,8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    iVar4 = FUN_10013b40(this,puVar5,&param_1,param_3,uVar1,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyGetBoneTreeState@20 @ 0x1000b450 (size=553)
 * Strings: GrannyGetBoneTreeState | granny_sequence | granny_uint32 | granny_transform_state_present | granny_transform_state
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetBoneTreeState_20
              (uint param_1,undefined4 param_2,uint param_3,uint param_4,undefined4 *param_5)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  undefined4 *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xb450  24  _GrannyGetBoneTreeState@20 */
  puStack_c = &LAB_1005b463;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006daa8);
  local_8._0_1_ = 1;
  puVar5 = param_5;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)&param_3,1);
    FUN_10019d10(local_e8,0x1006da74,4,(uint)&param_4,1);
    puVar5 = param_5;
    FUN_10019d10(local_e8,0x1006da5c,0xdc,(uint)param_5,0);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_5 = (undefined4 *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_5), uVar1 = param_4,
      uVar2 = (undefined1)local_8, iVar4 != 0)) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if ((param_4 & 0xfffffe00) != 0) {
    iVar4 = FUN_10019d60(local_e8,8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    iVar4 = FUN_10013da0(this,puVar5,&param_1,param_3,uVar1,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyLockSequenceForRayIntersection@20 @ 0x1000b6d0 (size=632)
 * Strings: GrannyLockSequenceForRayIntersection | granny_sequence | granny_real32_array | granny_intersection_lock
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyLockSequenceForRayIntersection_20
              (uint param_1,undefined4 param_2,float *param_3,int param_4,undefined4 *param_5)

{
  void *this;
  float *pfVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  float *extraout_EDX;
  undefined4 *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xb6d0  53  _GrannyLockSequenceForRayIntersection@20 */
  puStack_c = &LAB_1005b483;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006dadc);
  local_8._0_1_ = 1;
  puVar5 = param_5;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006d4a8,0,(uint)&param_3,1);
    FUN_10019d10(local_e8,0x1006d4a8,0,(uint)&param_4,1);
    puVar5 = param_5;
    FUN_10019d10(local_e8,0x1006dac0,8,(uint)param_5,0);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_5 = (undefined4 *)param_1;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_5), pfVar1 = param_3,
      uVar2 = (undefined1)local_8, iVar4 != 0)) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  this = *(void **)(DAT_100721fc + 0x10);
  bVar3 = FUN_100018d0((int)param_3);
  if (!bVar3) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0(param_4);
  if (bVar3) {
    bVar3 = FUN_100018d0((int)puVar5);
    if (bVar3) {
      iVar4 = FUN_100142d0(this,&param_1,pfVar1,extraout_EDX,puVar5,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyGetIntersectionsLeft@12 @ 0x1000b990 (size=416)
 * Strings: GrannyGetIntersectionsLeft | granny_intersection_lock | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetIntersectionsLeft_12(uint param_1,undefined4 param_2,undefined4 *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xb990  29  _GrannyGetIntersectionsLeft@12 */
  puStack_c = &LAB_1005b4a3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006db04);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006dac0,8,(uint)&param_1,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (undefined4 *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)puVar4);
    if (bVar2) {
      iVar3 = FUN_10014990(this,&param_1,puVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyGetNextIntersection@12 @ 0x1000bb80 (size=416)
 * Strings: GrannyGetNextIntersection | granny_intersection_lock | granny_intersection
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetNextIntersection_12(uint param_1,undefined4 param_2,int *param_3)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  void *this;
  int *piVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xbb80  37  _GrannyGetNextIntersection@12 */
  puStack_c = &LAB_1005b4c3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006db34);
  local_8._0_1_ = 1;
  piVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006dac0,8,(uint)&param_1,1);
    piVar4 = param_3;
    FUN_10019d10(local_e8,0x1006db20,0x28,(uint)param_3,0);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  param_3 = (int *)param_1;
  if (((DAT_100721fc != 0) &&
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 == 0
      )) && (DAT_100721fc != 0)) {
    bVar2 = FUN_100018d0((int)piVar4);
    if (bVar2) {
      iVar3 = FUN_100149d0(this,&param_1,piVar4,local_e8);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar3;
    }
    iVar3 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  local_8._0_1_ = uVar1;
  iVar3 = FUN_10019d60(local_e8,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannyUnlockIntersection@8 @ 0x1000bd70 (size=311)
 * Strings: GrannyUnlockIntersection | granny_intersection_lock
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyUnlockIntersection_8(char *param_1)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xbd70  95  _GrannyUnlockIntersection@8 */
  puStack_c = &LAB_1005b4e3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006db50);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006dac0,8,(uint)&param_1,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      iVar2 = FUN_10014a80(*(void **)(DAT_100721fc + 0x10),&param_1,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetPreference@12 @ 0x1000bef0 (size=524)
 * Strings: GrannyGetPreference | granny | granny_preference | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetPreference_12(uint param_1,uint param_2,undefined4 *param_3)

{
  void *this;
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  undefined4 extraout_EDX;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xbef0  40  _GrannyGetPreference@12 */
  puStack_c = &LAB_1005b503;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006db80);
  local_8._0_1_ = 1;
  puVar4 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006db6c,4,(uint)&param_2,1);
    puVar4 = param_3;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_3,0);
  }
  param_3 = (undefined4 *)param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = (undefined1)local_8, iVar3 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar3 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  this = *(void **)(DAT_100721fc + 0x10);
  if (3 < param_2) {
    iVar3 = FUN_10019d60(local_e8,7);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar4);
  if (bVar2) {
    iVar3 = FUN_10014eb0(this,puVar4,extraout_EDX,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  iVar3 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetPreference@12 @ 0x1000c150 (size=426)
 * Strings: GrannySetPreference | granny | granny_preference | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetPreference_12(char *param_1,uint param_2,int param_3)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xc150  83  _GrannySetPreference@12 */
  puStack_c = &LAB_1005b523;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006db94);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006db6c,4,(uint)&param_2,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_3,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (3 < param_2) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_10014f50(*(void **)(DAT_100721fc + 0x10),param_3,param_2,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetLastResult@0 @ 0x1000c350 (size=146)
 * Strings: GrannyGetLastResult
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

undefined4 _GrannyGetLastResult_0(void)

{
  undefined4 uVar1;
  undefined1 local_ec [204];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  uint local_8;
  
                    /* 0xc350  31  _GrannyGetLastResult@0 */
  puStack_c = &LAB_1005b543;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dba8);
  uVar1 = DAT_100721a8;
  local_8 = local_8 & 0xffffff00;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return uVar1;
}



/* ============================================================
 * Function: _GrannyGetLastError@0 @ 0x1000c430 (size=146)
 * Strings: GrannyGetLastError
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

undefined4 _GrannyGetLastError_0(void)

{
  undefined4 uVar1;
  undefined1 local_ec [204];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  uint local_8;
  
                    /* 0xc430  30  _GrannyGetLastError@0 */
  puStack_c = &LAB_1005b563;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dbbc);
  uVar1 = DAT_100721ac;
  local_8 = local_8 & 0xffffff00;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return uVar1;
}



/* ============================================================
 * Function: _GrannyExplainErrorCode@8 @ 0x1000c510 (size=434)
 * Strings: GrannyExplainErrorCode | granny_result | granny_string
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyExplainErrorCode_8(uint param_1,int *param_2)

{
  undefined *puVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  int extraout_EDX;
  int *piVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xc510  18  _GrannyExplainErrorCode@8 */
  puStack_c = &LAB_1005b583;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006dbe0);
  local_8._0_1_ = 1;
  piVar5 = param_2;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006dbd0,4,(uint)&param_1,1);
    piVar5 = param_2;
    FUN_10019d10(local_e8,0x1006d068,4,(uint)param_2,0);
  }
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (0x13 < param_1) {
    iVar4 = FUN_10019d60(local_e8,7);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  local_8._0_1_ = uVar2;
  bVar3 = FUN_100018d0((int)piVar5);
  if (!bVar3) {
    iVar4 = FUN_10019d60(local_e8,5);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  puVar1 = (&PTR_s_GrannyOK__No_errors_1005e158)[extraout_EDX];
  *piVar5 = (int)puVar1;
  if (puVar1 != (undefined *)0x0) {
    iVar4 = FUN_10019d60(local_e8,0);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,0x12);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyGetUserData@12 @ 0x1000c710 (size=524)
 * Strings: GrannyGetUserData | granny | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetUserData_12(uint param_1,uint param_2,undefined4 *param_3)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  undefined4 *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xc710  47  _GrannyGetUserData@12 */
  puStack_c = &LAB_1005b5a3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006dc10);
  local_8._0_1_ = 1;
  puVar5 = param_3;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006dbf8,4,(uint)&param_2,1);
    puVar5 = param_3;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_3,0);
  }
  param_3 = (undefined4 *)param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_3), uVar1 = param_2,
      uVar2 = (undefined1)local_8, iVar4 != 0)) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if (7 < param_2) {
    iVar4 = FUN_10019d60(local_e8,7);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    iVar4 = FUN_1000f840(this,puVar5,uVar1,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannySetUserData@12 @ 0x1000c970 (size=426)
 * Strings: GrannySetUserData | granny | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetUserData_12(char *param_1,uint param_2,undefined4 param_3)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xc970  90  _GrannySetUserData@12 */
  puStack_c = &LAB_1005b5c3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dc24);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006dbf8,4,(uint)&param_2,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_3,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (7 < param_2) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_1000f860(*(void **)(DAT_100721fc + 0x10),param_3,param_2,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetModelUserData@16 @ 0x1000cb70 (size=524)
 * Strings: GrannyGetModelUserData | granny_model | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetModelUserData_16(void *param_1,uint param_2,uint param_3,undefined4 *param_4)

{
  void *this;
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  int extraout_EDX;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xcb70  32  _GrannyGetModelUserData@16 */
  puStack_c = &LAB_1005b5e3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006dc38);
  local_8._0_1_ = 1;
  puVar4 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d098,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006dbf8,4,(uint)&param_3,1);
    puVar4 = param_4;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_4,0);
  }
  param_4 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar3 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar3 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  this = *(void **)(DAT_100721fc + 0x10);
  if (7 < param_3) {
    iVar3 = FUN_10019d60(local_e8,7);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar4);
  if (bVar2) {
    iVar3 = FUN_1000f880(this,puVar4,extraout_EDX,param_1,param_2,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  iVar3 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetModelUserData@16 @ 0x1000cdd0 (size=434)
 * Strings: GrannySetModelUserData | granny_model | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetModelUserData_16(char *param_1,uint param_2,uint param_3,undefined4 param_4)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xcdd0  75  _GrannySetModelUserData@16 */
  puStack_c = &LAB_1005b603;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dc50);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d098,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006dbf8,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_4,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (7 < param_3) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_1000f900(*(void **)(DAT_100721fc + 0x10),param_4,param_3,param_1,param_2,local_ec)
      ;
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetAnimationUserData@16 @ 0x1000cfd0 (size=524)
 * Strings: GrannyGetAnimationUserData | granny_animation | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetAnimationUserData_16(void *param_1,uint param_2,uint param_3,undefined4 *param_4)

{
  void *this;
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  int extraout_EDX;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xcfd0  20  _GrannyGetAnimationUserData@16 */
  puStack_c = &LAB_1005b623;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006dc68);
  local_8._0_1_ = 1;
  puVar4 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d0cc,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006dbf8,4,(uint)&param_3,1);
    puVar4 = param_4;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_4,0);
  }
  param_4 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar3 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar3 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  this = *(void **)(DAT_100721fc + 0x10);
  if (7 < param_3) {
    iVar3 = FUN_10019d60(local_e8,7);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar4);
  if (bVar2) {
    iVar3 = FUN_1000f980(this,puVar4,extraout_EDX,param_1,param_2,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  iVar3 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetAnimationUserData@16 @ 0x1000d230 (size=434)
 * Strings: GrannySetAnimationUserData | granny_animation | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetAnimationUserData_16(char *param_1,uint param_2,uint param_3,undefined4 param_4)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xd230  71  _GrannySetAnimationUserData@16 */
  puStack_c = &LAB_1005b643;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dc84);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d0cc,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006dbf8,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_4,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (7 < param_3) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_1000fa00(*(void **)(DAT_100721fc + 0x10),param_4,param_3,param_1,param_2,local_ec)
      ;
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetSequenceUserData@16 @ 0x1000d430 (size=524)
 * Strings: GrannyGetSequenceUserData | granny_sequence | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetSequenceUserData_16(void *param_1,uint param_2,uint param_3,undefined4 *param_4)

{
  void *this;
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  int extraout_EDX;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xd430  44  _GrannyGetSequenceUserData@16 */
  puStack_c = &LAB_1005b663;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006dca0);
  local_8._0_1_ = 1;
  puVar4 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006dbf8,4,(uint)&param_3,1);
    puVar4 = param_4;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_4,0);
  }
  param_4 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar3 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar3 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  this = *(void **)(DAT_100721fc + 0x10);
  if (7 < param_3) {
    iVar3 = FUN_10019d60(local_e8,7);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar4);
  if (bVar2) {
    iVar3 = FUN_1000fa80(this,puVar4,extraout_EDX,param_1,param_2,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  iVar3 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetSequenceUserData@16 @ 0x1000d690 (size=434)
 * Strings: GrannySetSequenceUserData | granny_sequence | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetSequenceUserData_16(char *param_1,uint param_2,uint param_3,undefined4 param_4)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xd690  89  _GrannySetSequenceUserData@16 */
  puStack_c = &LAB_1005b683;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dcbc);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d10c,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006dbf8,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&param_4,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (7 < param_3) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_1000fb00(*(void **)(DAT_100721fc + 0x10),param_4,param_3,param_1,param_2,local_ec)
      ;
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetControlUserData@20 @ 0x1000d890 (size=546)
 * Strings: GrannyGetControlUserData | granny_control | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetControlUserData_20
              (void *param_1,undefined4 param_2,uint param_3,uint param_4,undefined4 *param_5)

{
  uint uVar1;
  undefined1 uVar2;
  bool bVar3;
  int iVar4;
  void *this;
  undefined4 *puVar5;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xd890  25  _GrannyGetControlUserData@20 */
  puStack_c = &LAB_1005b6a3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006dcd8);
  local_8._0_1_ = 1;
  puVar5 = param_5;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d5b8,0xc,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006dbf8,4,(uint)&param_4,1);
    puVar5 = param_5;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_5,0);
  }
  param_5 = param_1;
  local_8._0_1_ = 2;
  uVar2 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar4 = FUN_1000e660(&DAT_100721f8,(uint *)&param_5), uVar1 = param_4,
      uVar2 = (undefined1)local_8, iVar4 != 0)) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar2;
    iVar4 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  if (7 < param_4) {
    iVar4 = FUN_10019d60(local_e8,7);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  bVar3 = FUN_100018d0((int)puVar5);
  if (bVar3) {
    iVar4 = FUN_1000fb80(this,puVar5,uVar1,param_1,param_2,param_3,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar4;
  }
  iVar4 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannySetControlUserData@20 @ 0x1000db00 (size=448)
 * Strings: GrannySetControlUserData | granny_control | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetControlUserData_20(char *param_1,undefined4 param_2,uint param_3,uint param_4)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xdb00  73  _GrannySetControlUserData@20 */
  puStack_c = &LAB_1005b6c3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dcf4);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d5b8,0xc,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006dbf8,4,(uint)&param_4,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&stack0x00000014,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (7 < param_4) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_1000fb80(*(void **)(DAT_100721fc + 0x10),(undefined4 *)&stack0x00000014,param_4,
                           param_1,param_2,param_3,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyGetPoseUserData@16 @ 0x1000dd10 (size=524)
 * Strings: GrannyGetPoseUserData | granny_pose | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyGetPoseUserData_16(void *param_1,uint param_2,uint param_3,undefined4 *param_4)

{
  void *this;
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  int extraout_EDX;
  undefined4 *puVar4;
  int local_e8 [51];
  char *local_1c;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xdd10  39  _GrannyGetPoseUserData@16 */
  puStack_c = &LAB_1005b6e3;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff0c;
  local_1c = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_e8,0x100721a0,0x1006dd10);
  local_8._0_1_ = 1;
  puVar4 = param_4;
  if (*(char *)(local_e8[0] + 0x18) != '\0') {
    FUN_10019d10(local_e8,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_e8,0x1006dbf8,4,(uint)&param_3,1);
    puVar4 = param_4;
    FUN_10019d10(local_e8,0x1006d24c,4,(uint)param_4,0);
  }
  param_4 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (((DAT_100721fc == 0) ||
      (iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&param_4), uVar1 = (undefined1)local_8, iVar3 != 0
      )) || (DAT_100721fc == 0)) {
    local_8._0_1_ = uVar1;
    iVar3 = FUN_10019d60(local_e8,6);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  this = *(void **)(DAT_100721fc + 0x10);
  if (7 < param_3) {
    iVar3 = FUN_10019d60(local_e8,7);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  bVar2 = FUN_100018d0((int)puVar4);
  if (bVar2) {
    iVar3 = FUN_10010a60(this,param_1,param_2,puVar4,extraout_EDX,local_e8);
    local_8 = (uint)local_8._1_3_ << 8;
    FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
    LOCK();
    DAT_10072190 = DAT_10072190 + -1;
    UNLOCK();
    ExceptionList = local_10;
    _DAT_10072190 = _DAT_10072190;
    return iVar3;
  }
  iVar3 = FUN_10019d60(local_e8,5);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar3;
}



/* ============================================================
 * Function: _GrannySetPoseUserData@16 @ 0x1000df70 (size=434)
 * Strings: GrannySetPoseUserData | granny_pose | granny_user_data_index | granny_uint32
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannySetPoseUserData_16(char *param_1,uint param_2,uint param_3)

{
  undefined1 uVar1;
  int iVar2;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xdf70  82  _GrannySetPoseUserData@16 */
  puStack_c = &LAB_1005b703;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dd28);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d7b8,8,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006dbf8,4,(uint)&param_3,1);
    FUN_10019d10(local_ec,0x1006d24c,4,(uint)&stack0x00000010,1);
  }
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  local_18 = param_1;
  if (DAT_100721fc != 0) {
    iVar2 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    uVar1 = (undefined1)local_8;
    if ((iVar2 == 0) && (DAT_100721fc != 0)) {
      if (7 < param_3) {
        iVar2 = FUN_10019d60(local_ec,7);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar2;
      }
      iVar2 = FUN_10010a60(*(void **)(DAT_100721fc + 0x10),param_1,param_2,
                           (undefined4 *)&stack0x00000010,param_3,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar2;
    }
  }
  local_8._0_1_ = uVar1;
  iVar2 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar2;
}



/* ============================================================
 * Function: _GrannyRegisterTextureHandler@8 @ 0x1000e170 (size=409)
 * Strings: GrannyRegisterTextureHandler | granny | granny_extension_pointer
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyRegisterTextureHandler_8(char *param_1,int param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xe170  63  _GrannyRegisterTextureHandler@8 */
  puStack_c = &LAB_1005b723;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dd5c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006dd40,0,(uint)&param_2,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    iVar4 = param_2;
    uVar1 = (undefined1)local_8;
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      bVar2 = FUN_100018d0(param_2);
      if (!bVar2) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10015060(this,iVar4,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar1;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: _GrannyRegisterTextureConverter@8 @ 0x1000e360 (size=409)
 * Strings: GrannyRegisterTextureConverter | granny | granny_extension_pointer
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */
/* WARNING: Restarted to delay deadcode elimination for space: ram */

int _GrannyRegisterTextureConverter_8(char *param_1,int param_2)

{
  undefined1 uVar1;
  bool bVar2;
  int iVar3;
  int iVar4;
  void *this;
  int local_ec [51];
  char *local_20;
  char *local_18;
  undefined1 *local_14;
  void *local_10;
  undefined1 *puStack_c;
  int local_8;
  
                    /* 0xe360  62  _GrannyRegisterTextureConverter@8 */
  puStack_c = &LAB_1005b743;
  local_10 = ExceptionList;
  local_14 = &stack0xffffff08;
  local_20 = &DAT_10072190;
  local_18 = &DAT_10072190;
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + '\x01';
  UNLOCK();
  do {
  } while (_DAT_10072190 != 1);
  local_8 = 0;
  ExceptionList = &local_10;
  FUN_10019e80(local_ec,0x100721a0,0x1006dd7c);
  local_8._0_1_ = 1;
  if (*(char *)(local_ec[0] + 0x18) != '\0') {
    FUN_10019d10(local_ec,0x1006d060,4,(uint)&param_1,1);
    FUN_10019d10(local_ec,0x1006dd40,0,(uint)&param_2,1);
  }
  local_18 = param_1;
  local_8._0_1_ = 2;
  uVar1 = (undefined1)local_8;
  local_8._0_1_ = 2;
  if (DAT_100721fc != 0) {
    iVar3 = FUN_1000e660(&DAT_100721f8,(uint *)&local_18);
    iVar4 = param_2;
    uVar1 = (undefined1)local_8;
    if ((iVar3 == 0) && (DAT_100721fc != 0)) {
      bVar2 = FUN_100018d0(param_2);
      if (!bVar2) {
        iVar4 = FUN_10019d60(local_ec,5);
        local_8 = (uint)local_8._1_3_ << 8;
        FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
        LOCK();
        DAT_10072190 = DAT_10072190 + -1;
        UNLOCK();
        ExceptionList = local_10;
        _DAT_10072190 = _DAT_10072190;
        return iVar4;
      }
      iVar4 = FUN_10015080(this,iVar4,local_ec);
      local_8 = (uint)local_8._1_3_ << 8;
      FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
      LOCK();
      DAT_10072190 = DAT_10072190 + -1;
      UNLOCK();
      ExceptionList = local_10;
      _DAT_10072190 = _DAT_10072190;
      return iVar4;
    }
  }
  local_8._0_1_ = uVar1;
  iVar4 = FUN_10019d60(local_ec,6);
  local_8 = (uint)local_8._1_3_ << 8;
  FUN_10038c00();
                    /* WARNING: Ignoring partial resolution of indirect */
  LOCK();
  DAT_10072190 = DAT_10072190 + -1;
  UNLOCK();
  ExceptionList = local_10;
  _DAT_10072190 = _DAT_10072190;
  return iVar4;
}



/* ============================================================
 * Function: FUN_100177e0 @ 0x100177e0 (size=488)
 * Strings: Granny Installation Alert
 * ============================================================ */

undefined4 FUN_100177e0(void)

{
  char *pcVar1;
  undefined4 uVar2;
  ushort extraout_CX;
  undefined4 extraout_ECX;
  undefined4 uVar3;
  void *in_stack_0000160c;
  HMODULE in_stack_0000161c;
  int in_stack_00001620;
  undefined1 *puVar4;
  char cVar5;
  void *local_c;
  undefined1 *local_8;
  byte local_4 [4];
  
  local_4[0] = 0xff;
  local_4[1] = 0xff;
  local_4[2] = 0xff;
  local_4[3] = 0xff;
  local_8 = &LAB_1005be36;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_10050380();
  uVar3 = 0;
  if (in_stack_00001620 != 1) {
    ExceptionList = in_stack_0000160c;
    return 1;
  }
  GetModuleFileNameA(in_stack_0000161c,&stack0x00000204,0x104);
  FUN_1005022b(&stack0x00000204,local_4,&stack0x0000050c,&stack0x00000104,&stack0x00000308);
  FUN_1001aad0(&local_c,(char *)local_4);
  FUN_1001ab80(&local_c,&stack0x0000050c);
  FUN_1001aad0(&local_8,&stack0x00000104);
  FUN_1001ab80(&local_8,&stack0x00000308);
  GetWindowsDirectoryA(&stack0x00000000,0x104);
  pcVar1 = FUN_1001a510(&stack0x00000000);
  pcVar1[(int)&stack0x00000000] = '\\';
  pcVar1 = FUN_1001a510(&stack0x00000000);
  pcVar1[(int)&stack0x00000000] = '\0';
  GetSystemDirectoryA(&stack0x00000408,0x104);
  cVar5 = '\0';
  puVar4 = (undefined1 *)register0x00000010;
  pcVar1 = (char *)FUN_1001aaa0((int *)&local_c);
  uVar2 = FUN_1001a2f0(extraout_CX,pcVar1,(int)puVar4,cVar5);
  if ((char)uVar2 == '\0') {
    cVar5 = '\0';
    puVar4 = &stack0x00000408;
    pcVar1 = (char *)FUN_1001aaa0((int *)&local_c);
    uVar2 = FUN_1001a340((uint3)extraout_ECX,pcVar1,(int)puVar4,cVar5);
    if ((char)uVar2 == '\0') {
      uVar3 = 1;
      goto LAB_10017989;
    }
  }
  FUN_1001aaa0((int *)&local_8);
  FUN_1001aaa0((int *)&local_c);
  FUN_1001aaa0((int *)&local_8);
  FUN_1002cb10(0x1000,(int)&stack0x0000060c,(byte *)s__s_has_been_incorrectly_installe_1006e198);
  MessageBoxA((HWND)0x0,&stack0x0000060c,s_Granny_Installation_Alert_1006e17c,0x10);
LAB_10017989:
  FUN_1001ac00(&local_8);
  FUN_1001ac00(&local_c);
  ExceptionList = in_stack_0000160c;
  return uVar3;
}



/* ============================================================
 * Function: FUN_10019920 @ 0x10019920 (size=240)
 * Strings: int unsigned const NumberOfCalls = %u; | int unsigned const NumberOfErrors = %u; | return(0); | Memory | granny_uint8 *%s = new granny_uint8[%d]; | /* ======================================================================== | Granny Error Log stopped at | ======================================================================== */
 * ============================================================ */

void __fastcall FUN_10019920(void *param_1)

{
  if (*(int **)((int)param_1 + 0x20) != (int *)0x0) {
    FUN_100503af(*(int **)((int)param_1 + 0x20),&DAT_1006e318);
    FUN_100503af(*(int **)((int)param_1 + 0x20),(byte *)s_int_unsigned_const_NumberOfCalls_1006e3ac)
    ;
    FUN_100503af(*(int **)((int)param_1 + 0x20),(byte *)s_int_unsigned_const_NumberOfError_1006e37c)
    ;
    FUN_100503af(*(int **)((int)param_1 + 0x20),&DAT_1006e318);
    FUN_100503af(*(int **)((int)param_1 + 0x20),(byte *)s_return_0___1006e36c);
    FUN_100503af(*(int **)((int)param_1 + 0x20),&DAT_1006e368);
    FUN_100503af(*(int **)((int)param_1 + 0x20),&DAT_1006e318);
    FUN_100503af(*(int **)((int)param_1 + 0x20),(byte *)s_granny_uint8___s___new_granny_ui_1006e33c)
    ;
    FUN_100503af(*(int **)((int)param_1 + 0x20),&DAT_1006e318);
    FUN_100503af(*(int **)((int)param_1 + 0x20),(byte *)s__________________________________1006e2c8)
    ;
    FUN_100503af(*(int **)((int)param_1 + 0x20),(byte *)s_Granny_Error_Log_stopped_at_1006e31c);
    FUN_10019c00(param_1,'\x01');
    FUN_100503af(*(int **)((int)param_1 + 0x20),(byte *)s__________________________________1006e270)
    ;
    FUN_100503af(*(int **)((int)param_1 + 0x20),&DAT_1006e318);
    FUN_100503e1(*(FILE **)((int)param_1 + 0x20));
  }
  return;
}



