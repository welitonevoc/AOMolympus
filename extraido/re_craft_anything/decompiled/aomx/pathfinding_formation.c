// Auto-decompiled by Ghidra 12.1.4 ARM64 | Program: aomxnocd.exe | Subsystem: pathfinding_formation

/* ============================================================
 * Function: FUN_00414370 @ 0x00414370 (size=864)
 * Strings: AttackRoute %d is invalid. | Name: %s | PlayerID: %d | Type: AreaGen - %d | Type: PathGen - %d | Type: AutoGen - %d | ID: %d | Start Area ID: %d | Goal Area ID: %d | Paths: | Path - %s | Waypoint(%.2f, %.2f, %.2f)
 * ============================================================ */

undefined4 FUN_00414370(int *param_1)

{
  char cVar1;
  int iVar2;
  int iVar3;
  float *pfVar4;
  undefined1 local_2c [8];
  int local_24;
  int local_20;
  int local_1c;
  int local_18;
  void *local_14;
  undefined1 *puStack_10;
  uint local_c;
  
  local_c = 0xffffffff;
  puStack_10 = &LAB_00968fe0;
  local_14 = ExceptionList;
  if (*param_1 == 3) {
    iVar2 = *(int *)(DAT_00a9d244 + 0x144);
    ExceptionList = &local_14;
    local_1c = FUN_004e9a30();
    if (((local_1c != 0) && (*(int *)(local_1c + 0x44) != 0)) && (iVar2 != 0)) {
      FUN_0040e6f0();
      iVar2 = FUN_005b4df0();
      FUN_004fbd10();
      local_c = 0;
      if (iVar2 == 0) {
        FUN_004f3a10();
      }
      else {
        FUN_004fbd10();
        local_c = CONCAT31(local_c._1_3_,1);
        FUN_004f3a10();
        FUN_004f32e0();
        FUN_004f3a10();
        FUN_004f32e0();
        cVar1 = *(char *)(iVar2 + 0x40);
        local_20 = CONCAT31(local_20._1_3_,cVar1);
        if (((cVar1 == '\0') || (cVar1 == '\x01')) || (cVar1 == '\x02')) {
          local_20 = CONCAT31(local_20._1_3_,cVar1);
          FUN_004f3a10();
        }
        FUN_004f32e0();
        FUN_004f3a10();
        FUN_004f32e0();
        FUN_004f3a10();
        FUN_004f32e0();
        FUN_004f3a10();
        FUN_004f32e0();
        local_20 = *(int *)(iVar2 + 0x34);
        FUN_004f3a10(local_2c,s_Paths__00a00cdc);
        FUN_004f32e0();
        local_24 = 0;
        if (0 < local_20) {
          do {
            iVar2 = local_24;
            FUN_005e5240();
            iVar3 = FUN_005b4290();
            if (iVar3 != 0) {
              FUN_004f3a10();
              FUN_004f32e0();
              local_18 = *(int *)(iVar3 + 0x10);
              iVar2 = 0;
              if (0 < local_18) {
                do {
                  pfVar4 = (float *)FUN_005e42f0();
                  FUN_004f3a10(local_2c,s_Waypoint___2f____2f____2f__00a00cb0,(double)*pfVar4,
                               (double)pfVar4[1],(double)pfVar4[2]);
                  FUN_004f32e0();
                  iVar2 = iVar2 + 1;
                } while (iVar2 < local_18);
              }
              FUN_004f3a10(local_2c,&DAT_00a0025c);
              FUN_004f32e0();
              iVar2 = local_24;
            }
            local_24 = iVar2 + 1;
          } while (local_24 < local_20);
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
 * Function: FUN_00464fc0 @ 0x00464fc0 (size=590)
 * Strings: Software\Microsoft\Microsoft Games\Age of Mythology Expansion Pack\1.0 | AppPath | shfolder.dll | Error | Error - Unable to find library (shfolder.dll) | SHGetFolderPathW | Error - Library (shfolder.dll) does not contain SHGetFolderPath entry point. | My Games\Age of Mythology\
 * ============================================================ */

void FUN_00464fc0(undefined4 param_1,undefined4 param_2,short *param_3)

{
  short sVar1;
  undefined *puVar2;
  char cVar3;
  int iVar4;
  HMODULE hLibModule;
  code *pcVar5;
  int iVar6;
  undefined4 *puVar7;
  HMODULE pHStack_434;
  short *psStack_430;
  wchar_t *pwStack_42c;
  int *piStack_428;
  int local_414;
  short local_410;
  undefined4 local_40e [128];
  short sStack_20c;
  undefined4 auStack_20a [126];
  undefined4 uStack_10;
  
  puVar2 = PTR_FUN_00a99fd4;
  local_410 = 0;
  puVar7 = local_40e;
  for (iVar6 = 0x81; iVar6 != 0; iVar6 = iVar6 + -1) {
    *puVar7 = 0;
    puVar7 = puVar7 + 1;
  }
  *(undefined2 *)puVar7 = 0;
  if (param_3 == (short *)0x0) {
    piStack_428 = (int *)0x0;
    pwStack_42c = (wchar_t *)0x1;
    psStack_430 = (short *)PTR_u_Software_Microsoft_Microsoft_Gam_00a0d7c4;
    pHStack_434 = (HMODULE)0x465007;
    iVar6 = FUN_005ebf20();
    if (iVar6 < 0) {
      piStack_428 = (int *)&local_410;
      pwStack_42c = (wchar_t *)0x104;
      psStack_430 = (short *)0x465019;
      (*(code *)puVar2)();
    }
    else {
      piStack_428 = &local_414;
      pwStack_42c = (wchar_t *)0x104;
      psStack_430 = &local_410;
      pHStack_434 = (HMODULE)u_AppPath_00a0e1e4;
      local_414 = 0;
      cVar3 = FUN_005ec1b0(iVar6);
      if (((cVar3 == '\0') || (local_414 == 0)) || (local_410 == 0)) {
        piStack_428 = (int *)&local_410;
        pwStack_42c = (wchar_t *)0x104;
        local_410 = 0;
        psStack_430 = (short *)0x465060;
        (*(code *)puVar2)();
      }
      pwStack_42c = L"咍ᐤ譒⒴Ь";
      piStack_428 = (int *)iVar6;
      FUN_005ec090();
    }
    piStack_428 = (int *)&local_410;
  }
  else {
    piStack_428 = (int *)param_3;
  }
  pwStack_42c = 
  L"캋ᯨॺ謀诎\xe8f8箢\t警硄曾尽琀昒㨽琀栌鼰\xa0캋ᗨॿ謀\xe8ce签\tｐ␕ꦠ謀⒄д"
  ;
  FUN_004fcf40();
  piStack_428 = (int *)0x465085;
  iVar6 = FUN_004fcaa0();
  piStack_428 = (int *)0x46508e;
  iVar4 = FUN_004fcc30();
  sVar1 = *(short *)(iVar4 + -2 + iVar6 * 2);
  if ((sVar1 != 0x5c) && (sVar1 != 0x3a)) {
    piStack_428 = (int *)&DAT_00a09f30;
    pwStack_42c = L"캋绨ॻ倀ᗿꀤ©蒋㐤\x04㬀瓅倃㇫쀳襦⒬Ȝ";
    FUN_004fcfc0();
  }
  piStack_428 = (int *)0x4650b2;
  piStack_428 = (int *)FUN_004fcc30();
  pwStack_42c = L"蒋㐤\x04㬀瓅倃㇫쀳襦⒬Ȝ";
  (*(code *)PTR_FUN_00a9a024)();
  if (param_3 == (short *)0x0) {
    sStack_20c = 0;
    puVar7 = auStack_20a;
    for (iVar6 = 0x81; iVar6 != 0; iVar6 = iVar6 + -1) {
      *puVar7 = 0;
      puVar7 = puVar7 + 1;
    }
    *(undefined2 *)puVar7 = 0;
    pwStack_42c = &sStack_20c;
    psStack_430 = (short *)0x104;
    pHStack_434 = (HMODULE)0x4650f0;
    (*(code *)puVar2)();
    pwStack_42c = &sStack_20c;
  }
  else {
    pwStack_42c = param_3;
  }
  psStack_430 = (short *)0x465106;
  FUN_004fcf40();
  pwStack_42c = (wchar_t *)0x46510d;
  iVar6 = FUN_004fcaa0();
  pwStack_42c = 
  L"警硄曾尽琀昒㨽琀栌鼰\xa0캋跨ॾ栀\xe1c8\xa0ᗿꀐ©\xf08b\xf53bṵၪ졨ꃝ栀\xe16c\xa0ｕꐕꦠ开嵞腛ᓄ\x04쌀塨ꃡ嘀ᗿ鿰©씻╵ၪ졨ꃝ栀\xe0bc\xa0ｕꐕꦠ嘀ᗿ熀\x99幟孝쒁Д"
  ;
  iVar4 = FUN_004fcc30();
  sVar1 = *(short *)(iVar4 + -2 + iVar6 * 2);
  if ((sVar1 != 0x5c) && (sVar1 != 0x3a)) {
    pwStack_42c = (wchar_t *)&DAT_00a09f30;
    psStack_430 = (short *)0x465133;
    FUN_004fcfc0();
  }
  pwStack_42c = u_shfolder_dll_00a0e1c8;
  psStack_430 = (short *)0x46513e;
  hLibModule = (HMODULE)(*(code *)PTR_FUN_00a9a010)();
  if (hLibModule == (HMODULE)0x0) {
    psStack_430 = (short *)0x10;
    pHStack_434 = (HMODULE)u_Error_00a0ddc8;
    (*(code *)PTR_FUN_00a9a0a4)(0,u_Error___Unable_to_find_library___00a0e16c);
    return;
  }
  psStack_430 = (short *)s_SHGetFolderPathW_00a0e158;
  pHStack_434 = hLibModule;
  pcVar5 = (code *)(*(code *)PTR_FUN_00a99ff0)();
  if (pcVar5 == (code *)0x0) {
    (*(code *)PTR_FUN_00a9a0a4)(0,u_Error___Library__shfolder_dll__d_00a0e0bc,u_Error_00a0ddc8,0x10)
    ;
    FreeLibrary(hLibModule);
    return;
  }
  (*pcVar5)(0,5,0,0,&stack0xfffffbe0);
  FreeLibrary(hLibModule);
  FUN_004fcf40(&pHStack_434);
  iVar6 = FUN_004fcaa0();
  iVar4 = FUN_004fcc30();
  sVar1 = *(short *)(iVar4 + -2 + iVar6 * 2);
  if ((sVar1 != 0x5c) && (sVar1 != 0x3a)) {
    FUN_004fcfc0(&DAT_00a09f30);
  }
  FUN_004fcf20(uStack_10);
  FUN_004fcfa0(u_My_Games_Age_of_Mythology__00a0e084);
  return;
}



/* ============================================================
 * Function: FUN_004e4d40 @ 0x004e4d40 (size=1223)
 * Strings: renderUnitGroups | renderObstructionManager | renderPathingQuad | showPaths
 * ============================================================ */

void FUN_004e4d40(void)

{
  undefined4 *in_ECX;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  puStack_8 = &LAB_009747e6;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  in_ECX[1] = 0;
  in_ECX[2] = 0;
  in_ECX[3] = 0;
  *(undefined1 *)(in_ECX + 4) = 0;
  *(undefined1 *)(in_ECX + 0x4f) = 0;
  in_ECX[0x50] = 0;
  in_ECX[0x51] = 0;
  in_ECX[0x52] = 0;
  in_ECX[0x53] = 0;
  in_ECX[0x54] = 0;
  in_ECX[0x55] = 0;
  in_ECX[0x56] = 0;
  in_ECX[0x57] = 0;
  in_ECX[0x58] = 0;
  in_ECX[0x59] = 0;
  in_ECX[0x5a] = 0;
  in_ECX[0x5b] = 0;
  *(undefined1 *)(in_ECX + 0x5c) = 1;
  in_ECX[0x5d] = 0;
  in_ECX[0x5e] = 0;
  in_ECX[0x5f] = 0;
  in_ECX[0x60] = 0;
  in_ECX[0x61] = 0;
  in_ECX[0x62] = 0;
  in_ECX[99] = 0;
  in_ECX[0xdc] = 0;
  in_ECX[0xdd] = 0;
  in_ECX[0xde] = 0;
  in_ECX[0xdf] = 0;
  in_ECX[0xe0] = 0;
  in_ECX[0xe1] = 0;
  in_ECX[0xe2] = 0;
  in_ECX[0xe3] = 0;
  in_ECX[0xe4] = 0;
  in_ECX[0xe5] = 0;
  *(undefined1 *)(in_ECX + 0xe6) = 0;
  *(undefined1 *)((int)in_ECX + 0x399) = 0;
  in_ECX[0xe7] = 1;
  *(undefined1 *)(in_ECX + 0xe8) = 0;
  *(undefined1 *)((int)in_ECX + 0x3a1) = 1;
  in_ECX[0xe9] = 0;
  in_ECX[0xea] = 0;
  *(undefined1 *)(in_ECX + 0xeb) = 1;
  *(undefined1 *)((int)in_ECX + 0x3ad) = 0;
  in_ECX[0xec] = 0xffffffff;
  in_ECX[0xee] = 0;
  in_ECX[0xef] = 0;
  in_ECX[0xf0] = 0;
  *(undefined1 *)(in_ECX + 0xf1) = 0;
  *(undefined1 *)((int)in_ECX + 0x3c5) = 0;
  in_ECX[0xed] = &PTR_LAB_00997b78;
  local_4 = 0;
  FUN_004fbd10();
  in_ECX[0x33b] = 0;
  *(undefined1 *)(in_ECX + 0x33c) = 0;
  in_ECX[0x33d] = 0;
  in_ECX[0x33e] = 0;
  *(undefined1 *)(in_ECX + 0x33f) = 0;
  in_ECX[0x340] = 0;
  *(undefined1 *)(in_ECX + 0x341) = 0;
  in_ECX[0x342] = 0;
  in_ECX[0x343] = 0xffffffff;
  *(undefined1 *)(in_ECX + 0x344) = 0;
  in_ECX[0x345] = 0;
  in_ECX[0x346] = 0;
  in_ECX[0x347] = 0;
  in_ECX[0x348] = 0;
  in_ECX[0x349] = 0;
  *(undefined1 *)(in_ECX + 0x34a) = 1;
  in_ECX[0x34b] = 0;
  *(undefined1 *)(in_ECX + 0x34c) = 0;
  *(undefined1 *)((int)in_ECX + 0xd31) = 0;
  in_ECX[0x34e] = 0;
  in_ECX[0x34f] = 0;
  in_ECX[0x350] = 0;
  *(undefined1 *)(in_ECX + 0x351) = 0;
  *(undefined1 *)((int)in_ECX + 0xd45) = 0;
  in_ECX[0x34d] = &PTR_FUN_00997774;
  local_4._0_1_ = 2;
  *(undefined1 *)(in_ECX + 0x352) = 0;
  in_ECX[0x353] = 0;
  in_ECX[0x354] = 0;
  in_ECX[0x355] = 0;
  in_ECX[0x356] = 0;
  FUN_004fbd10();
  *(undefined1 *)(in_ECX + 0x358) = 0;
  in_ECX[0x359] = 0x3f000000;
  in_ECX[0x35a] = 0x3f000000;
  in_ECX[0x35b] = 0x3f000000;
  in_ECX[0x35c] = 0;
  *(undefined1 *)(in_ECX + 0x35d) = 1;
  in_ECX[0x35e] = 0;
  in_ECX[0x360] = 0;
  in_ECX[0x361] = 0;
  in_ECX[0x362] = 0;
  *(undefined1 *)(in_ECX + 0x363) = 0;
  *(undefined1 *)((int)in_ECX + 0xd8d) = 0;
  in_ECX[0x35f] = &PTR_FUN_00998768;
  in_ECX[0x365] = 0;
  in_ECX[0x366] = 0;
  in_ECX[0x367] = 0;
  *(undefined1 *)(in_ECX + 0x368) = 0;
  *(undefined1 *)((int)in_ECX + 0xda1) = 0;
  in_ECX[0x364] = &PTR_FUN_00998768;
  in_ECX[0x36a] = 0;
  in_ECX[0x36b] = 0;
  in_ECX[0x36c] = 0;
  *(undefined1 *)(in_ECX + 0x36d) = 0;
  *(undefined1 *)((int)in_ECX + 0xdb5) = 0;
  in_ECX[0x369] = &PTR_FUN_00998768;
  *(undefined1 *)(in_ECX + 0x36e) = 0;
  in_ECX[0x36f] = 0;
  in_ECX[0x370] = 0;
  in_ECX[0x371] = 0;
  *(undefined1 *)(in_ECX + 0x372) = 1;
  *(undefined1 *)((int)in_ECX + 0xdc9) = 0;
  in_ECX[0x373] = DAT_00a9d228;
  in_ECX[0x374] = DAT_00a9d22c;
  in_ECX[0x375] = DAT_00a9d230;
  in_ECX[0x376] = 0;
  in_ECX[0x377] = 0;
  in_ECX[0x379] = 0;
  in_ECX[0x37a] = 0;
  in_ECX[0x37b] = 0;
  *(undefined1 *)(in_ECX + 0x37c) = 0;
  *(undefined1 *)((int)in_ECX + 0xdf1) = 0;
  in_ECX[0x378] = &PTR_FUN_0099cc78;
  in_ECX[0x37e] = 0;
  in_ECX[0x37f] = 0;
  in_ECX[0x380] = 0;
  *(undefined1 *)(in_ECX + 0x381) = 0;
  *(undefined1 *)((int)in_ECX + 0xe05) = 0;
  in_ECX[0x37d] = &PTR_FUN_0099cc74;
  local_4._0_1_ = 8;
  FUN_0050c7e0();
  in_ECX[0x387] = 0;
  in_ECX[0x388] = 0;
  in_ECX[0x389] = 0;
  *(undefined1 *)(in_ECX + 0x38a) = 0;
  *(undefined1 *)((int)in_ECX + 0xe29) = 0;
  in_ECX[0x386] = &PTR_FUN_0099cc70;
  in_ECX[0x38f] = 0;
  in_ECX[0x390] = 0;
  in_ECX[0x391] = 0;
  in_ECX[0x392] = 0;
  in_ECX[0x38b] = 0;
  in_ECX[0x38d] = 0;
  *(undefined1 *)(in_ECX + 0x38e) = 1;
  in_ECX[0x38c] = 1;
  local_4._0_1_ = 0xc;
  in_ECX[0x393] = 0;
  FUN_004fbd10();
  local_4 = CONCAT31(local_4._1_3_,0xd);
  in_ECX[0x395] = 0xffffffff;
  *(undefined1 *)(in_ECX + 0x396) = 0;
  *(undefined1 *)((int)in_ECX + 0xe59) = 0;
  *(undefined1 *)((int)in_ECX + 0xe5a) = 0;
  *(undefined1 *)((int)in_ECX + 0xe5b) = 0;
  *in_ECX = &PTR_FUN_0099cae8;
  *(undefined1 *)(in_ECX + 0xf3) = 0;
  *(undefined1 *)(in_ECX + 0x134) = 0;
  *(undefined1 *)(in_ECX + 0x175) = 0;
  *(undefined1 *)(in_ECX + 0x2fb) = 0;
  in_ECX[5] = 0;
  in_ECX[6] = 0;
  in_ECX[7] = 0;
  in_ECX[8] = 0;
  FUN_006f37f0();
  FUN_006f3840();
  FUN_005956e0(s_renderUnitGroups_00a1bfc0,in_ECX + 0x340);
  FUN_005956e0(s_renderObstructionManager_00a1bfa4,in_ECX + 0x33d);
  FUN_005956e0(s_renderPathingQuad_00a1bf90,in_ECX + 0x33e);
  FUN_005956e0(s_showPaths_00a1bf84,in_ECX + 0xe9);
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_004f0060 @ 0x004f0060 (size=952)
 * Strings: %s%s.xml | %s%s | mapinfo | details | detailsText | imagepath | displayNameID | displayName | cannotReplace
 * ============================================================ */

void FUN_004f0060(undefined4 param_1,undefined **param_2,int param_3,int param_4,undefined4 param_5,
                 undefined1 param_6,undefined4 param_7,int param_8,undefined4 param_9,
                 undefined4 param_10,int param_11)

{
  int iVar1;
  bool bVar2;
  char cVar3;
  undefined4 uVar4;
  int iVar5;
  int extraout_ECX;
  undefined4 unaff_retaddr;
  undefined1 uStack00000019;
  void *in_stack_000028a8;
  undefined4 uVar6;
  undefined4 uVar7;
  wchar_t *pwVar8;
  void *local_c;
  undefined1 *local_8;
  int local_4;
  
  local_4 = 0xffffffff;
  local_8 = &LAB_00974eb1;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004ce350();
  FUN_0055ef80();
  param_3 = 0;
  param_5 = 0;
  param_6 = 0;
  uStack00000019 = 0;
  param_2 = &PTR_FUN_00997774;
  param_4 = 0;
  FUN_004efe40(&param_2,0);
  FUN_004efe40(&param_2,1);
  FUN_004ccd90(0,0);
  FUN_004fbd10();
  local_4 = 0;
  if (0 < param_4) {
    do {
      iVar1 = local_4;
      FUN_004fc010(&stack0x00000000,u__s_s_xml_00a1c550,*(undefined4 *)(DAT_00a9e5a0 + 0x5094),
                   *(undefined4 *)(param_3 + local_4 * 4));
      FUN_004fbd10();
      FUN_004fc010(&local_8,u__s_s_00a0e2f4,*(undefined4 *)(DAT_00a9e5a0 + 0x50b4),unaff_retaddr);
      uVar7 = 0;
      uVar6 = 0;
      uVar4 = FUN_004fcc30(0,0);
      cVar3 = FUN_0055f480(uVar4,uVar6,uVar7);
      if (cVar3 == '\0') {
        uVar7 = 0;
        uVar6 = 0;
        uVar4 = FUN_004fcc30(0,0);
        cVar3 = FUN_0055f480(uVar4,uVar6,uVar7);
        if (cVar3 != '\0') goto LAB_004f01a0;
LAB_004f0207:
        thunk_FUN_004fd150();
        local_4 = iVar1;
      }
      else {
LAB_004f01a0:
        local_c = (void *)0x0;
        iVar5 = FUN_00401080(0x14);
        param_8 = iVar5;
        if (iVar5 == 0) {
          iVar5 = 0;
        }
        else {
          FUN_004fbd10();
          FUN_004fbd10();
          FUN_004fbd10();
          FUN_004fbd10();
        }
        if (iVar5 == 0) goto LAB_004f0207;
        FUN_004ccd90(*(int *)(extraout_ECX + 0xde8) + 1,0);
        *(int *)(*(int *)(extraout_ECX + 0xde4) + -4 + *(int *)(extraout_ECX + 0xde8) * 4) = iVar5;
        FUN_004fbdf0(param_3 + iVar1 * 4);
        if (param_11 != 0) {
          pwVar8 = u_mapinfo_00a1c540;
          FUN_0055e1b0(u_mapinfo_00a1c540);
          cVar3 = FUN_004fd0c0(pwVar8);
          if (cVar3 != '\0') {
            cVar3 = FUN_0055df70(s_details_00a1c538,&local_c);
            if (cVar3 == '\0') {
              cVar3 = FUN_0055df70(s_detailsText_00a1c52c,&local_c);
              if (cVar3 != '\0') {
                FUN_004fbdf0(local_c);
              }
            }
            else {
              uVar4 = FUN_004fcd20();
              FUN_004fc090(uVar4);
            }
            cVar3 = FUN_0055df70(s_imagepath_00a1c520,&local_c);
            if (cVar3 != '\0') {
              uVar4 = FUN_004fcc40();
              FUN_004f38f0(uVar4);
            }
            bVar2 = false;
            cVar3 = FUN_0055dfe0(s_displayNameID_00a1c510,&param_7);
            if (cVar3 == '\0') {
              cVar3 = FUN_0055df70(s_displayName_00a1c504,&local_c);
              if (cVar3 != '\0') {
                FUN_004fcf20(local_c);
                goto LAB_004f032b;
              }
            }
            else {
              FUN_004fc090(param_7);
LAB_004f032b:
              bVar2 = true;
            }
            cVar3 = FUN_0055df00(s_cannotReplace_00a1c4f4,0);
            if (cVar3 == '\0') {
              *(undefined1 *)(iVar5 + 0x10) = 1;
            }
            else {
              *(undefined1 *)(iVar5 + 0x10) = 0;
            }
            if (!bVar2) {
              FUN_004fbdf0(param_3 + local_4 * 4);
            }
          }
        }
        thunk_FUN_004fd150();
      }
      local_4 = local_4 + 1;
    } while (local_4 < param_4);
  }
  qsort(*(void **)(extraout_ECX + 0xde4),*(size_t *)(extraout_ECX + 0xde8),4,
        (_PtFuncCompare *)&LAB_004efe20);
  thunk_FUN_004fd150();
  param_2 = &PTR_FUN_00997774;
  if (param_3 != 0) {
    iVar1 = param_3 + -4;
    FUN_004ce1c6(param_3,4,*(undefined4 *)(param_3 + -4),thunk_FUN_004fd150);
    FUN_004010a0(iVar1);
  }
  FUN_0055f140();
  ExceptionList = in_stack_000028a8;
  return;
}



/* ============================================================
 * Function: FUN_004f07f0 @ 0x004f07f0 (size=1329)
 * Strings: %s%s.set | randomMaps | displayNameID | displayName | Unknown | helpTextID | helpText | imagepath | cannotReplace
 * ============================================================ */

void FUN_004f07f0(undefined4 param_1,int param_2,int param_3,undefined4 param_4,int param_5,
                 int param_6,undefined4 param_7,int *param_8,undefined4 param_9,undefined4 param_10,
                 int param_11)

{
  char cVar1;
  undefined4 uVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  int iVar6;
  int iVar7;
  int extraout_ECX;
  int iVar8;
  int *piVar9;
  int iVar10;
  void *in_stack_000028a8;
  undefined4 *in_stack_000028b8;
  undefined4 uVar11;
  wchar_t *pwVar12;
  undefined *puVar13;
  undefined4 uVar14;
  void *local_c;
  undefined1 *local_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  local_8 = &LAB_00974fd8;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004ce350();
  param_5 = extraout_ECX;
  FUN_0055ef80();
  FUN_004fbd10();
  FUN_004fc010(&local_8,u__s_s_set_00a1c5bc,*(undefined4 *)(DAT_00a9e5a0 + 0x5094),
               *in_stack_000028b8);
  uVar14 = 0;
  uVar11 = 0;
  uVar2 = FUN_004fcc30(0,0);
  cVar1 = FUN_0055f480(uVar2,uVar11,uVar14);
  iVar6 = param_11;
  if (cVar1 == '\0') goto LAB_004f0ce1;
  uVar2 = 0;
  pwVar12 = u_randomMaps_00a1c5a4;
  param_2 = param_11;
  FUN_0055e1b0(u_randomMaps_00a1c5a4,0);
  iVar3 = FUN_004fcab0(pwVar12,uVar2);
  if (iVar3 != 0) goto LAB_004f0ce1;
  iVar3 = FUN_00401080(0x28);
  if (iVar3 == 0) {
    iVar3 = 0;
  }
  else {
    FUN_004fbd10();
    *(undefined4 *)(iVar3 + 8) = 0;
    *(undefined4 *)(iVar3 + 0xc) = 0;
    *(undefined4 *)(iVar3 + 0x10) = 0;
    *(undefined1 *)(iVar3 + 0x14) = 0;
    *(undefined1 *)(iVar3 + 0x15) = 0;
    *(undefined ***)(iVar3 + 4) = &PTR_FUN_00997774;
    FUN_004fbd10();
    FUN_004fbd10();
    FUN_004fbd10();
  }
  if (iVar3 == 0) goto LAB_004f0ce1;
  FUN_004fbdf0(in_stack_000028b8);
  FUN_004fbd10();
  cVar1 = FUN_0055df70(s_displayNameID_00a1c510,&local_c);
  if (cVar1 == '\0') {
    cVar1 = FUN_0055df70(s_displayName_00a1c504,&local_c);
    if (cVar1 == '\0') {
      FUN_004fbe10(u_Unknown_00a08ad0,0xffffffff,0);
    }
    else {
      FUN_004fbdf0(local_c);
    }
  }
  else {
    uVar2 = FUN_004fcd20();
    FUN_004fc090(uVar2);
  }
  FUN_004fbd10();
  FUN_004fbd10();
  FUN_004fc090(0x49c1);
  uVar2 = FUN_004fcc30();
  FUN_004fc010(&param_1,uVar2,local_4);
  FUN_004fbdf0(&param_1);
  cVar1 = FUN_0055dfe0(s_helpTextID_00a0bef0,&param_7);
  if (cVar1 == '\0') {
    cVar1 = FUN_0055df70(s_helpText_00a0bee4,&local_c);
    if (cVar1 != '\0') {
      FUN_004fbdf0(local_c);
    }
  }
  else {
    FUN_004fc090(param_7);
  }
  cVar1 = FUN_0055df70(s_imagepath_00a1c520,&local_c);
  if (cVar1 != '\0') {
    FUN_004fbdf0(local_c);
  }
  cVar1 = FUN_0055df00(s_cannotReplace_00a1c4f4,0);
  if (cVar1 == '\0') {
    *(undefined1 *)(iVar3 + 0x24) = 1;
  }
  else {
    *(undefined1 *)(iVar3 + 0x24) = 0;
  }
  param_3 = 0;
  iVar10 = extraout_ECX;
  if (0 < *(int *)(iVar6 + 0x10)) {
    do {
      iVar4 = FUN_0055e060(param_3);
      if (iVar4 != 0) {
        uVar2 = 0;
        puVar13 = &DAT_00a1c59c;
        FUN_0055e1b0(&DAT_00a1c59c,0);
        iVar5 = FUN_004fcab0(puVar13,uVar2);
        if (iVar5 == 0) {
          iVar8 = *(int *)(iVar3 + 0xc);
          iVar7 = *(int *)(iVar3 + 0x10);
          iVar5 = iVar8 + 1;
          param_6 = iVar8;
          if (iVar7 < iVar5) {
            iVar6 = param_2;
            if (*(char *)(iVar3 + 0x15) != '\0') goto LAB_004f0bd3;
            if (iVar7 < iVar5) {
              if (iVar7 < 1) {
                *(undefined4 *)(iVar3 + 0x10) = 1;
              }
              iVar6 = *(int *)(iVar3 + 0x10);
              while (iVar6 < iVar5) {
                iVar6 = *(int *)(iVar3 + 0x10) * 2;
                *(int *)(iVar3 + 0x10) = iVar6;
              }
              iVar6 = *(int *)(iVar3 + 0x10);
              param_8 = (int *)FUN_00401080(iVar6 * 4 + 4);
              if (param_8 == (int *)0x0) {
                piVar9 = (int *)0x0;
              }
              else {
                piVar9 = param_8 + 1;
                *param_8 = iVar6;
                FUN_004ce2ba(piVar9,4,iVar6,FUN_004fbd10,thunk_FUN_004fd150);
                iVar8 = param_6;
              }
              iVar10 = param_5;
              iVar6 = param_2;
              if (piVar9 == (int *)0x0) goto LAB_004f0bd3;
              iVar6 = iVar8 + 1;
              if (*(int *)(iVar3 + 0xc) <= iVar8 + 1) {
                iVar6 = *(int *)(iVar3 + 0xc);
              }
              if (*(int *)(iVar3 + 8) != 0) {
                iVar10 = 0;
                if (0 < iVar6) {
                  do {
                    FUN_004fcf20(iVar10 * 4 + *(int *)(iVar3 + 8));
                    iVar10 = iVar10 + 1;
                  } while (iVar10 < iVar6);
                }
                if (*(int *)(iVar3 + 8) != 0) {
                  FUN_00401d80(3);
                }
              }
              *(int **)(iVar3 + 8) = piVar9;
              iVar10 = param_5;
            }
          }
          *(int *)(iVar3 + 0xc) = param_6 + 1;
          FUN_004fcf20(iVar4 + 0x1c);
          iVar6 = param_2;
        }
      }
LAB_004f0bd3:
      param_3 = param_3 + 1;
    } while (param_3 < *(int *)(iVar6 + 0x10));
  }
  iVar4 = *(int *)(iVar10 + 0xdfc);
  iVar5 = *(int *)(iVar10 + 0xe00);
  iVar6 = iVar4 + 1;
  if (iVar5 < iVar6) {
    if (*(char *)(iVar10 + 0xe05) == '\0') {
      if (iVar5 < iVar6) {
        if (iVar5 < 1) {
          *(undefined4 *)(iVar10 + 0xe00) = 1;
        }
        iVar5 = *(int *)(iVar10 + 0xe00);
        while (iVar5 < iVar6) {
          iVar5 = *(int *)(iVar10 + 0xe00) * 2;
          *(int *)(iVar10 + 0xe00) = iVar5;
        }
        iVar5 = FUN_00401080(*(int *)(iVar10 + 0xe00) << 2);
        if (iVar5 == 0) goto LAB_004f0cae;
        iVar8 = *(int *)(iVar10 + 0xdfc);
        if (iVar6 < *(int *)(iVar10 + 0xdfc)) {
          iVar8 = iVar6;
        }
        if (*(int *)(iVar10 + 0xdf8) != 0) {
          iVar7 = 0;
          if (0 < iVar8) {
            do {
              *(undefined4 *)(iVar5 + iVar7 * 4) =
                   *(undefined4 *)(*(int *)(iVar10 + 0xdf8) + iVar7 * 4);
              iVar7 = iVar7 + 1;
            } while (iVar7 < iVar8);
          }
          FUN_004010a0(*(undefined4 *)(iVar10 + 0xdf8));
        }
        *(int *)(iVar10 + 0xdf8) = iVar5;
      }
      goto LAB_004f0c9f;
    }
  }
  else {
LAB_004f0c9f:
    *(int *)(iVar10 + 0xdfc) = iVar6;
    *(int *)(*(int *)(iVar10 + 0xdf8) + iVar4 * 4) = iVar3;
  }
LAB_004f0cae:
  thunk_FUN_004fd150();
  thunk_FUN_004fd150();
  thunk_FUN_004fd150();
LAB_004f0ce1:
  thunk_FUN_004fd150();
  FUN_0055f140();
  ExceptionList = in_stack_000028a8;
  return;
}



/* ============================================================
 * Function: FUN_005b4730 @ 0x005b4730 (size=934)
 * Strings: tempKBPath
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4
FUN_005b4730(undefined4 param_1,undefined4 param_2,uint param_3,float *param_4,int param_5,
            int param_6,uint *param_7,undefined4 *param_8,undefined1 param_9,undefined4 param_10,
            undefined4 param_11)

{
  float *pfVar1;
  char cVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  int *piVar6;
  undefined4 uVar7;
  undefined4 in_ECX;
  uint uVar8;
  int *piVar9;
  int iVar10;
  float local_30 [2];
  float local_28;
  int local_24;
  undefined *local_20;
  uint local_1c;
  undefined1 local_18;
  undefined4 local_14;
  undefined4 local_10;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0097f368;
  local_c = ExceptionList;
  iVar10 = 0;
  ExceptionList = &local_c;
  if (param_8 != (undefined4 *)0x0) {
    ExceptionList = &local_c;
    *param_8 = 0xffffffff;
  }
  iVar3 = FUN_00550620(param_3);
  if (iVar3 == 0) {
    ExceptionList = local_c;
    return 0;
  }
  cVar2 = FUN_005a8890();
  pfVar1 = param_4;
  if ((cVar2 == '\0') && ((char)param_10 == '\0')) {
    ExceptionList = local_c;
    return 1;
  }
  if ((param_4 != (float *)0x0) &&
     (FUN_0063de40(local_30,param_1),
     SQRT(local_30[0] * local_30[0] + local_28 * local_28) < *pfVar1)) {
    ExceptionList = local_c;
    return 1;
  }
  if ((4 < *(uint *)(iVar3 + 0x68)) &&
     (param_3 = **(byte **)(iVar3 + 100) & 0x10, (**(byte **)(iVar3 + 100) & 0x10) != 0)) {
    ExceptionList = local_c;
    return 0;
  }
  if (*(float *)(iVar3 + 0xa8) < 1e-06) {
    ExceptionList = local_c;
    return 0;
  }
  iVar4 = FUN_005de290(param_1);
  iVar5 = FUN_005de290(param_2);
  if (iVar4 == 0) {
    ExceptionList = local_c;
    return 0;
  }
  if (iVar5 == 0) {
    ExceptionList = local_c;
    return 0;
  }
  if (((*(short *)(iVar4 + 0x30) == *(short *)(iVar5 + 0x30)) && ((char)param_10 == '\0')) &&
     (param_5 == 0)) {
    ExceptionList = local_c;
    return 1;
  }
  if ((DAT_00aa229c & 1) == 0) {
    DAT_00aa229c = DAT_00aa229c | 1;
    DAT_00aa2194 = (int *)0x0;
    DAT_00aa2198 = 0;
    DAT_00aa219c = 0;
    DAT_00aa21a0 = 0;
    DAT_00aa21a1 = 0;
    _DAT_00aa2190 = &PTR_LAB_00997b78;
    FUN_004ce1a7(&LAB_005b4ae0);
  }
  piVar6 = DAT_00aa2194;
  if (DAT_00aa219c < 0) {
    DAT_00aa219c = 1;
    piVar6 = (int *)FUN_00401080(4);
    if (piVar6 == (int *)0x0) goto LAB_005b491c;
    uVar8 = (0 < (int)DAT_00aa2198) - 1 & DAT_00aa2198;
    if (DAT_00aa2194 != (int *)0x0) {
      iVar4 = 0;
      if (0 < (int)uVar8) {
        do {
          piVar6[iVar4] = DAT_00aa2194[iVar4];
          iVar4 = iVar4 + 1;
        } while (iVar4 < (int)uVar8);
      }
      FUN_004010a0(DAT_00aa2194);
    }
  }
  DAT_00aa2194 = piVar6;
  DAT_00aa2198 = 0;
LAB_005b491c:
  param_10 = 3;
  iVar4 = FUN_004faa40(&param_10);
  if (iVar4 == -1) {
    FUN_006590f0(&param_10);
  }
  param_3 = 1;
  iVar4 = FUN_004faa40(&param_3);
  if (iVar4 == -1) {
    FUN_006590f0(&param_3);
  }
  iVar4 = param_6;
  if ((param_6 != 0) && (uVar8 = DAT_00aa2198, 0 < *(int *)(param_6 + 8))) {
    do {
      if (*(int *)(iVar4 + 0xc) + -1 < iVar10) {
        piVar6 = *(int **)(iVar4 + 4);
      }
      else {
        piVar6 = (int *)(*(int *)(iVar4 + 4) + iVar10 * 4);
      }
      if ((DAT_00aa2194 != (int *)0x0) && (iVar5 = 0, 0 < (int)uVar8)) {
        piVar9 = DAT_00aa2194;
        do {
          if (*piVar9 == *piVar6) {
            if (iVar5 != -1) goto LAB_005b49ce;
            break;
          }
          iVar5 = iVar5 + 1;
          piVar9 = piVar9 + 1;
        } while (iVar5 < (int)uVar8);
      }
      FUN_006590f0(piVar6);
      uVar8 = DAT_00aa2198;
LAB_005b49ce:
      iVar10 = iVar10 + 1;
    } while (iVar10 < *(int *)(iVar4 + 8));
  }
  local_24 = 0;
  local_20 = (undefined *)0x0;
  local_1c = 0;
  local_18 = 0;
  local_14 = 0xffffffff;
  local_10 = 0xffffffff;
  local_4 = 0;
  uVar7 = FUN_005b3fb0(s_tempKBPath_00a23588);
  iVar10 = FUN_005b4290(uVar7);
  if (iVar10 != 0) {
    local_24 = param_5;
    local_20 = &DAT_00aa2190;
    if (param_7 == (uint *)0x0) {
      local_1c = (uint)*(byte *)(iVar3 + 0xbc);
    }
    else {
      local_1c = (uint)*(byte *)(iVar3 + 0xbc) | *param_7;
    }
    local_18 = param_9;
    local_14 = FUN_005de2c0(param_1);
    local_10 = FUN_005de2c0(param_2);
    cVar2 = FUN_005ddd70(in_ECX,param_1,param_2,iVar10,param_11,&local_24,0xffffffff,0,1);
    if (cVar2 != '\0') {
      if (param_8 != (undefined4 *)0x0) {
        *param_8 = uVar7;
      }
      ExceptionList = local_c;
      return 1;
    }
    FUN_005b4180(uVar7);
  }
  ExceptionList = local_c;
  return 0;
}



/* ============================================================
 * Function: FUN_0060c750 @ 0x0060c750 (size=1564)
 * Strings: animdlg-statustext | animdlg-animlist | animdlg-versionlist | animdlg-progressslider | animdlg-dummyselect | animdlg-pathselect | animdlg-pathtext | animdlg-taglist | animdlg-beginbutton | animdlg-stepbackbutton | animdlg-playbutton | animdlg-stepforwardbutton
 * ============================================================ */

uint FUN_0060c750(void)

{
  uint uVar1;
  undefined4 *puVar2;
  uint *puVar3;
  uint3 uVar4;
  int in_ECX;
  undefined1 local_4 [4];
  
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_statustext_00a24b18);
  *(undefined4 *)(in_ECX + 0x14c) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_animlist_00a24b04);
  *(undefined4 *)(in_ECX + 0x150) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_versionlist_00a24af0);
  *(undefined4 *)(in_ECX + 0x154) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_progressslider_00a24ad8);
  *(undefined4 *)(in_ECX + 0x15c) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_dummyselect_00a24ac4);
  *(undefined4 *)(in_ECX + 400) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_pathselect_00a24ab0);
  *(undefined4 *)(in_ECX + 0x194) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_pathtext_00a24a9c);
  *(undefined4 *)(in_ECX + 0x198) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_taglist_00a24a8c);
  *(undefined4 *)(in_ECX + 0x19c) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_beginbutton_00a24a78);
  *(undefined4 *)(in_ECX + 0x160) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_stepbackbutton_00a24a60);
  *(undefined4 *)(in_ECX + 0x168) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_playbutton_00a24a4c);
  *(undefined4 *)(in_ECX + 0x170) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_stepforwardbutton_00a24a30);
  *(undefined4 *)(in_ECX + 0x16c) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_endbutton_00a24a1c);
  *(undefined4 *)(in_ECX + 0x164) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_reloadbutton_00a24a04);
  *(undefined4 *)(in_ECX + 0x174) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_attacktagdlg_00a051d0);
  *(undefined4 *)(in_ECX + 0x1a0) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_soundsettagdlg_00a051e8);
  *(undefined4 *)(in_ECX + 0x1a4) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_soundtagdlg_00a05200);
  *(undefined4 *)(in_ECX + 0x1a8) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_soundsettagdlg_soundsets_00a249dc);
  *(undefined4 *)(in_ECX + 0x1ac) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_zoombutton_00a249c8);
  *(undefined4 *)(in_ECX + 0x178) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_releasebutton_00a249b0);
  *(undefined4 *)(in_ECX + 0x158) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_savebutton_00a05240);
  *(undefined4 *)(in_ECX + 0x17c) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_tagbutton_00a0527c);
  *(undefined4 *)(in_ECX + 0x180) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_removebutton_00a05290);
  *(undefined4 *)(in_ECX + 0x184) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_addbutton_00a052a8);
  *(undefined4 *)(in_ECX + 0x188) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_propagatebutton_00a05228);
  *(undefined4 *)(in_ECX + 0x18c) = *puVar2;
  *(uint *)(in_ECX + 0x1b0) = DAT_00a9d068;
  *(uint *)(in_ECX + 0x1b4) = DAT_00a9d068;
  *(uint *)(in_ECX + 0x1b8) = DAT_00a9d068;
  *(uint *)(in_ECX + 0x1bc) = DAT_00a9d068;
  *(uint *)(in_ECX + 0x1c4) = DAT_00a9d068;
  *(uint *)(in_ECX + 0x1c0) = DAT_00a9d068;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_tagtypedlg_00a05214);
  *(undefined4 *)(in_ECX + 0x1c8) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_tagtypedlg_typeradios_00a24990);
  *(undefined4 *)(in_ECX + 0x1d4) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_tagtypedlg_okbutton_00a24974);
  *(undefined4 *)(in_ECX + 0x1cc) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_tagtypedlg_cancelbutton_00a24954);
  *(undefined4 *)(in_ECX + 0x1d0) = *puVar2;
  puVar2 = (undefined4 *)FUN_004d9ec0(local_4,s_animdlg_plusbutton_00a05254);
  *(undefined4 *)(in_ECX + 0x1d8) = *puVar2;
  puVar3 = (uint *)FUN_004d9ec0(local_4,s_animdlg_minusbutton_00a05268);
  uVar1 = *puVar3;
  *(uint *)(in_ECX + 0x1dc) = uVar1;
  if (*(uint *)(in_ECX + 0x14c) == DAT_00a9d068) {
    return uVar1 & 0xffffff00;
  }
  uVar4 = (uint3)(uVar1 >> 8);
  if (*(uint *)(in_ECX + 0x150) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x154) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x158) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x15c) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x160) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x168) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x170) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x16c) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x164) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x174) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x178) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 400) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x194) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x198) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x19c) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1a0) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1a4) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1a8) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1ac) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x17c) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x180) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x184) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x188) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1c8) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1d4) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1d8) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (uVar1 == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1cc) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  if (*(uint *)(in_ECX + 0x1d0) == DAT_00a9d068) {
    return (uint)uVar4 << 8;
  }
  return CONCAT31(uVar4,*(uint *)(in_ECX + 0x18c) != DAT_00a9d068);
}



/* ============================================================
 * Function: FUN_0060e6a0 @ 0x0060e6a0 (size=177)
 * Strings: Animation Path
 * ============================================================ */

void FUN_0060e6a0(void)

{
  char cVar1;
  int *piVar2;
  undefined4 uVar3;
  int in_ECX;
  uint uVar4;
  uint uVar5;
  char *pcVar6;
  char *pcVar7;
  char local_10c [256];
  void *local_c;
  undefined *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &DAT_009815cb;
  local_c = ExceptionList;
  uVar4 = 0xffffffff;
  pcVar6 = s_Animation_Path_00a24cf4;
  do {
    pcVar7 = pcVar6;
    if (uVar4 == 0) break;
    uVar4 = uVar4 - 1;
    pcVar7 = pcVar6 + 1;
    cVar1 = *pcVar6;
    pcVar6 = pcVar7;
  } while (cVar1 != '\0');
  uVar4 = ~uVar4;
  pcVar6 = pcVar7 + -uVar4;
  pcVar7 = local_10c;
  for (uVar5 = uVar4 >> 2; uVar5 != 0; uVar5 = uVar5 - 1) {
    *(undefined4 *)pcVar7 = *(undefined4 *)pcVar6;
    pcVar6 = pcVar6 + 4;
    pcVar7 = pcVar7 + 4;
  }
  for (uVar4 = uVar4 & 3; uVar4 != 0; uVar4 = uVar4 - 1) {
    *pcVar7 = *pcVar6;
    pcVar6 = pcVar6 + 1;
    pcVar7 = pcVar7 + 1;
  }
  uVar3 = *(undefined4 *)(in_ECX + 0x198);
  ExceptionList = &local_c;
  piVar2 = (int *)FUN_00634850(uVar3);
  if (piVar2 != (int *)0x0) {
    FUN_004d58b0(uVar3);
    uVar3 = FUN_004fbd60(local_10c);
    local_4 = 0;
    (**(code **)(*piVar2 + 0x68))(uVar3);
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
  }
  ExceptionList = local_c;
  return;
}



/* ============================================================
 * Function: FUN_0065e5f0 @ 0x0065e5f0 (size=1178)
 * Strings: No terrain created.  RM script needs to call rmTerrainInitialize. | Built pathing quads in %d ms. | Computed terrain normals in %d ms. | useWaves | Beautified water in %d ms. | postLoadFixup in %d ms. | generateTriggers in %d ms. | RM Timings %s: | area %s: placed=%d, ptime=%u, failed=%d, ftime=%u | area totals: placed=%d, ptime=%u, failed=%d, ftime=%u | object %s: placed=%d, ptime=%u, failed=%d, ftime=%u | object totals: placed=%d, ptime=%u, failed=%d, ftime=%u
 * ============================================================ */

undefined4 FUN_0065e5f0(void)

{
  char cVar1;
  int *piVar2;
  DWORD DVar3;
  DWORD DVar4;
  int iVar5;
  int iVar6;
  char *pcVar7;
  char *pcVar8;
  int iVar9;
  undefined4 uVar10;
  undefined4 *in_ECX;
  uint uVar11;
  uint uVar12;
  int iVar13;
  bool bVar14;
  size_t sVar15;
  size_t sVar16;
  int iStack_120;
  int iStack_11c;
  int iStack_118;
  int iStack_114;
  int iStack_110;
  int iStack_108;
  undefined4 uStack_104;
  char acStack_100 [255];
  undefined1 uStack_1;
  
  iVar5 = *(int *)(DAT_00a9d244 + 0x140);
  if (iVar5 != 0) {
    if ((*(int *)(iVar5 + 0x338) != 0) && (*(int *)(iVar5 + 0x334) != 0)) {
      if (*(int *)(iVar5 + 0xf8) == 0) {
        FUN_0065cc10(s_No_terrain_created__RM_script_ne_00a29398);
      }
      else {
        FUN_00669ca0();
      }
      DVar3 = timeGetTime();
      *(undefined1 *)(*(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0x338) + 0xa0) = 1;
      FUN_0073cf10(*(undefined4 *)(*(int *)(DAT_00a9d244 + 0x140) + 0x334));
      DVar4 = timeGetTime();
      FUN_0065cbb0(s_Built_pathing_quads_in__d_ms__00a29378,DVar4 - DVar3);
    }
    piVar2 = *(int **)(*(int *)(DAT_00a9d244 + 0x140) + 0xf8);
    if (piVar2 != (int *)0x0) {
      DVar3 = timeGetTime();
      (**(code **)(*piVar2 + 0x174))(0,0,piVar2[2],piVar2[3]);
      DVar4 = timeGetTime();
      FUN_0065cbb0(s_Computed_terrain_normals_in__d_m_00a29354,DVar4 - DVar3);
      DVar3 = timeGetTime();
      iVar5 = FUN_00595940(s_useWaves_00a29348,0);
      if (iVar5 == 0) {
        bVar14 = false;
      }
      else {
        bVar14 = (*(byte *)(iVar5 + 0x18) & 8) == 0;
      }
      (**(code **)(*piVar2 + 0x1f8))(!bVar14);
      DVar4 = timeGetTime();
      FUN_0065cbb0(s_Beautified_water_in__d_ms__00a2932c,DVar4 - DVar3);
    }
    DVar3 = timeGetTime();
    FUN_005312a0(0);
    DVar4 = timeGetTime();
    FUN_0065cbb0(s_postLoadFixup_in__d_ms__00a29314,DVar4 - DVar3);
    DVar3 = timeGetTime();
    pcVar7 = (char *)(in_ECX + 0x542);
    if (*pcVar7 != '\0') {
      FUN_00531680(pcVar7);
      *pcVar7 = '\0';
    }
    FUN_00536840();
    DVar4 = timeGetTime();
    FUN_0065cbb0(s_generateTriggers_in__d_ms__00a292f8,DVar4 - DVar3);
    FUN_0065cbb0(s_RM_Timings__s__00a292e8,in_ECX + 0xa95);
    iVar13 = 0;
    iVar5 = 0;
    iStack_118 = 0;
    iStack_114 = 0;
    iStack_110 = 0;
    iStack_108 = 0;
    uStack_104 = 0;
    iStack_11c = 0;
    iStack_120 = 0;
    acStack_100[0] = '\0';
    if ((in_ECX[0x14] != 0) && (0 < *(int *)(in_ECX[0x14] + 8))) {
      do {
        iVar6 = FUN_007f55b0(iVar13);
        pcVar7 = (char *)FUN_0087e1f0();
        uVar11 = 0xffffffff;
        do {
          if (uVar11 == 0) break;
          uVar11 = uVar11 - 1;
          cVar1 = *pcVar7;
          pcVar7 = pcVar7 + 1;
        } while (cVar1 != '\0');
        uVar12 = 0xffffffff;
        pcVar7 = acStack_100;
        do {
          if (uVar12 == 0) break;
          uVar12 = uVar12 - 1;
          cVar1 = *pcVar7;
          pcVar7 = pcVar7 + 1;
        } while (cVar1 != '\0');
        sVar16 = ~uVar11 - 1;
        if ((int)(~uVar12 - 1) <= (int)(~uVar11 - 1)) {
          sVar16 = ~uVar12 - 1;
        }
        if ((int)sVar16 < 1) {
LAB_0065e8be:
          if (0 < iVar13) {
            FUN_0065cbb0(s_area__s__placed__d__ptime__u__fa_00a292b0,acStack_100,iVar5,iStack_118,
                         iStack_114,iStack_110);
            iVar5 = 0;
            iStack_118 = 0;
            iStack_114 = 0;
            iStack_110 = 0;
          }
          sVar16 = 0xff;
          pcVar7 = (char *)FUN_0087e1f0();
          strncpy(acStack_100,pcVar7,sVar16);
          uStack_1 = 0;
        }
        else {
          pcVar7 = acStack_100;
          sVar15 = sVar16;
          pcVar8 = (char *)FUN_0087e1f0();
          iVar9 = strncmp(pcVar8,pcVar7,sVar15);
          if (iVar9 != 0) {
            if (1 < (int)sVar16) {
              sVar15 = sVar16 - 1;
              pcVar7 = acStack_100;
              pcVar8 = (char *)FUN_0087e1f0();
              iVar9 = strncmp(pcVar8,pcVar7,sVar15);
              if (iVar9 == 0) {
                acStack_100[sVar16 - 1] = '\0';
                goto LAB_0065e915;
              }
              if (2 < (int)sVar16) {
                sVar15 = sVar16 - 2;
                pcVar7 = acStack_100;
                pcVar8 = (char *)FUN_0087e1f0();
                iVar9 = strncmp(pcVar8,pcVar7,sVar15);
                if (iVar9 == 0) {
                  acStack_100[sVar16 - 2] = '\0';
                  goto LAB_0065e915;
                }
                if (3 < (int)sVar16) {
                  sVar15 = sVar16 - 3;
                  pcVar7 = acStack_100;
                  pcVar8 = (char *)FUN_0087e1f0();
                  iVar9 = strncmp(pcVar8,pcVar7,sVar15);
                  if (iVar9 == 0) {
                    acStack_100[sVar16 - 3] = '\0';
                    goto LAB_0065e915;
                  }
                }
              }
            }
            goto LAB_0065e8be;
          }
        }
LAB_0065e915:
        iStack_118 = iStack_118 + *(int *)(iVar6 + 0x198);
        iStack_114 = iStack_114 + *(int *)(iVar6 + 0x19c);
        iStack_110 = iStack_110 + *(int *)(iVar6 + 0x1a0);
        iStack_108 = iStack_108 + *(int *)(iVar6 + 0x194);
        iStack_11c = iStack_11c + *(int *)(iVar6 + 0x19c);
        iVar5 = iVar5 + *(int *)(iVar6 + 0x194);
        iStack_120 = iStack_120 + *(int *)(iVar6 + 0x1a0);
        uStack_104 = uStack_104 + *(int *)(iVar6 + 0x198);
        iVar13 = iVar13 + 1;
      } while (iVar13 < *(int *)(in_ECX[0x14] + 8));
    }
    iVar13 = 0;
    FUN_0065cbb0(s_area__s__placed__d__ptime__u__fa_00a292b0,acStack_100,iVar5,iStack_118,iStack_114
                 ,iStack_110);
    FUN_0065cbb0(s_area_totals__placed__d__ptime__u_00a29274,iStack_108,uStack_104,iStack_11c,
                 iStack_120);
    iVar5 = 0;
    iStack_11c = 0;
    iStack_120 = 0;
    if ((in_ECX[0x15] != 0) && (iVar6 = 0, 0 < *(int *)(in_ECX[0x15] + 8))) {
      do {
        iVar9 = FUN_007f55b0(iVar6);
        uVar10 = FUN_0087be00(*(undefined4 *)(iVar9 + 0x48),*(undefined4 *)(iVar9 + 0x4c),
                              *(undefined4 *)(iVar9 + 0x50),*(undefined4 *)(iVar9 + 0x54));
        FUN_0065cbb0(s_object__s__placed__d__ptime__u__f_00a2923c,uVar10);
        iVar5 = iVar5 + *(int *)(iVar9 + 0x48);
        iStack_11c = iStack_11c + *(int *)(iVar9 + 0x50);
        iVar13 = iVar13 + *(int *)(iVar9 + 0x4c);
        iStack_120 = iStack_120 + *(int *)(iVar9 + 0x54);
        iVar6 = iVar6 + 1;
      } while (iVar6 < *(int *)(in_ECX[0x15] + 8));
    }
    FUN_0065cbb0(s_object_totals__placed__d__ptime__00a291fc,iVar5,iVar13,iStack_11c,iStack_120);
  }
  FUN_0065cbb0(s_Generated___s__map___d_players__r_00a291cc,in_ECX + 0xa95,in_ECX[0x19] + -1,*in_ECX
              );
  FUN_0065dab0();
  return 1;
}



/* ============================================================
 * Function: FUN_006658f0 @ 0x006658f0 (size=46)
 * Strings: Cannot set area path, random map initialization failed!
 * ============================================================ */

void FUN_006658f0(undefined4 param_1,undefined4 param_2,undefined4 param_3)

{
  int in_ECX;
  
  if (*(int *)(in_ECX + 0x50) == 0) {
    FUN_0065cc10(s_Cannot_set_area_path__random_map_00a2ac80);
    return;
  }
  FUN_0087b620(param_1,param_2,param_3);
  return;
}



/* ============================================================
 * Function: FUN_00665920 @ 0x00665920 (size=61)
 * Strings: Cannot set area path, random map initialization failed!
 * ============================================================ */

void FUN_00665920(undefined4 param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4,
                 undefined4 param_5,undefined4 param_6)

{
  int in_ECX;
  
  if (*(int *)(in_ECX + 0x50) == 0) {
    FUN_0065cc10(s_Cannot_set_area_path__random_map_00a2ac80);
    return;
  }
  FUN_0087b660(param_1,param_2,param_3,param_4,param_5,param_6);
  return;
}



/* ============================================================
 * Function: FUN_00674930 @ 0x00674930 (size=2143)
 * Strings: No DirectX error reported | No error | Error - Core initialization failed | Error - Can't create Direct3D Object | Error - No adapter information list found | Error - Can't match fullscreen mode | Error - No adapter device info found | Error - Reference rasterizer adapter info is bad | Error - No device mode info found | Error - No device caps returned from object | Error - Create Direct3D device failed | Error - Get device caps from device failed
 * ============================================================ */

void FUN_00674930(int param_1,int param_2)

{
  char cVar1;
  char *pcVar2;
  uint uVar3;
  uint uVar4;
  int iVar5;
  char *pcVar6;
  char *pcVar7;
  char local_500 [1024];
  char local_100 [256];
  
  if ((param_1 != DAT_00aaa08c) && ((param_1 == 0 || (DAT_00aaa08c == 0)))) {
    if (param_2 < 0) {
      pcVar2 = (char *)FUN_00673d90(param_2);
    }
    else {
      pcVar2 = s_No_DirectX_error_reported_00a2bdbc;
    }
    uVar3 = 0xffffffff;
    do {
      pcVar7 = pcVar2;
      if (uVar3 == 0) break;
      uVar3 = uVar3 - 1;
      pcVar7 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar7;
    } while (cVar1 != '\0');
    uVar3 = ~uVar3;
    pcVar2 = pcVar7 + -uVar3;
    pcVar7 = local_100;
    for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
      *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
      pcVar2 = pcVar2 + 4;
      pcVar7 = pcVar7 + 4;
    }
    for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
      *pcVar7 = *pcVar2;
      pcVar2 = pcVar2 + 1;
      pcVar7 = pcVar7 + 1;
    }
    DAT_00aaa090 = param_2;
    DAT_00aaa08c = param_1;
    switch(param_1) {
    case 0:
      uVar3 = 0xffffffff;
      pcVar2 = s_No_error_00a2bdb0;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x28:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocate_temp_process_ve_00a2b670;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x27:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Creating_vertex_buffer_f_00a2b6ac;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x26:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocating_transformed_v_00a2b6d4;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x25:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocating_pixelxform_in_00a2b708;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x24:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocating_transformed_l_00a2b74c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x23:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocating_indexed_optim_00a2b788;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x22:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocating_indexed_color_00a2b7c4;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x21:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocating_indexed_verte_00a2b7fc;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x20:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Creating_software_vertex_00a2b82c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x1f:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Creating_default_vertex_s_00a2b85c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x1e:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Parsing_graphics_texture_00a2b88c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x1d:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Parsing_graphics_feature_00a2b8c4;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x1c:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Parsing_graphics_renders_00a2b8f0;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x1b:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___No_renderstate_settings_f_00a2b920;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x1a:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Opening_graphics_config_f_00a2b950;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x19:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Initializing_graphics_co_00a2b97c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x18:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocate_texture_state_s_00a2b9b0;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x17:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocate_texture_state_s_00a2b9ec;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x16:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___No_texture_stage_states_r_00a2ba20;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x15:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocate_alpha_pool_fail_00a2ba4c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x14:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocate_static_buffer_p_00a2ba70;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x13:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocate_static_index_po_00a2ba9c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x12:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Create_indexed_buffer_fa_00a2bac8;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x11:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Allocate_temp_process_ve_00a2baf0;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0x10:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Create_Indexed_Vertex_Bu_00a2bb28;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0xf:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Vertex_shader_creation_f_00a2bb54;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0xe:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Loading_graphics_card_se_00a2bb7c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0xd:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Set_viewport_failed_00a2bbac;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0xc:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Get_back_buffer_descript_00a2bbc8;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -0xb:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Get_back_buffer_failed_00a2bbf4;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -10:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Get_device_caps_from_dev_00a2bc14;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -9:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Create_Direct3D_device_f_00a2bc40;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -8:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___No_device_caps_returned_f_00a2bc68;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -7:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___No_device_mode_info_foun_00a2bc94;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -6:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Reference_rasterizer_ada_00a2bcb8;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -5:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___No_adapter_device_info_f_00a2bcec;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -4:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Can_t_match_fullscreen_m_00a2bd14;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -3:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___No_adapter_information_l_00a2bd38;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -2:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Can_t_create_Direct3D_Ob_00a2bd64;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    case -1:
      uVar3 = 0xffffffff;
      pcVar2 = s_Error___Core_initialization_fail_00a2bd8c;
      do {
        pcVar7 = pcVar2;
        if (uVar3 == 0) break;
        uVar3 = uVar3 - 1;
        pcVar7 = pcVar2 + 1;
        cVar1 = *pcVar2;
        pcVar2 = pcVar7;
      } while (cVar1 != '\0');
      uVar3 = ~uVar3;
      pcVar2 = pcVar7 + -uVar3;
      pcVar7 = local_500;
      for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
        *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
        pcVar2 = pcVar2 + 4;
        pcVar7 = pcVar7 + 4;
      }
      for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
        *pcVar7 = *pcVar2;
        pcVar2 = pcVar2 + 1;
        pcVar7 = pcVar7 + 1;
      }
      break;
    default:
      FUN_00659bb0(local_500,0x400,s_Error___error_code__ld_unknown_00a2b650,param_1);
    }
    uVar3 = 0xffffffff;
    pcVar2 = &DAT_00a1c708;
    do {
      pcVar7 = pcVar2;
      if (uVar3 == 0) break;
      uVar3 = uVar3 - 1;
      pcVar7 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar7;
    } while (cVar1 != '\0');
    uVar3 = ~uVar3;
    iVar5 = -1;
    pcVar2 = local_500;
    do {
      pcVar6 = pcVar2;
      if (iVar5 == 0) break;
      iVar5 = iVar5 + -1;
      pcVar6 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar6;
    } while (cVar1 != '\0');
    pcVar2 = pcVar7 + -uVar3;
    pcVar7 = pcVar6 + -1;
    for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
      *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
      pcVar2 = pcVar2 + 4;
      pcVar7 = pcVar7 + 4;
    }
    for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
      *pcVar7 = *pcVar2;
      pcVar2 = pcVar2 + 1;
      pcVar7 = pcVar7 + 1;
    }
    uVar3 = 0xffffffff;
    pcVar2 = local_100;
    do {
      pcVar7 = pcVar2;
      if (uVar3 == 0) break;
      uVar3 = uVar3 - 1;
      pcVar7 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar7;
    } while (cVar1 != '\0');
    uVar3 = ~uVar3;
    iVar5 = -1;
    pcVar2 = local_500;
    do {
      pcVar6 = pcVar2;
      if (iVar5 == 0) break;
      iVar5 = iVar5 + -1;
      pcVar6 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar6;
    } while (cVar1 != '\0');
    pcVar2 = pcVar7 + -uVar3;
    pcVar7 = pcVar6 + -1;
    for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
      *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
      pcVar2 = pcVar2 + 4;
      pcVar7 = pcVar7 + 4;
    }
    for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
      *pcVar7 = *pcVar2;
      pcVar2 = pcVar2 + 1;
      pcVar7 = pcVar7 + 1;
    }
    uVar3 = 0xffffffff;
    pcVar2 = &DAT_00a2b64c;
    do {
      pcVar7 = pcVar2;
      if (uVar3 == 0) break;
      uVar3 = uVar3 - 1;
      pcVar7 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar7;
    } while (cVar1 != '\0');
    uVar3 = ~uVar3;
    iVar5 = -1;
    pcVar2 = local_500;
    do {
      pcVar6 = pcVar2;
      if (iVar5 == 0) break;
      iVar5 = iVar5 + -1;
      pcVar6 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar6;
    } while (cVar1 != '\0');
    pcVar2 = pcVar7 + -uVar3;
    pcVar7 = pcVar6 + -1;
    for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
      *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
      pcVar2 = pcVar2 + 4;
      pcVar7 = pcVar7 + 4;
    }
    for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
      *pcVar7 = *pcVar2;
      pcVar2 = pcVar2 + 1;
      pcVar7 = pcVar7 + 1;
    }
    pcVar2 = &DAT_00a9d314;
    if (DAT_00aaa07c != 0) {
      pcVar2 = *(char **)(DAT_00aaa07c + 8);
    }
    uVar3 = 0xffffffff;
    do {
      pcVar7 = pcVar2;
      if (uVar3 == 0) break;
      uVar3 = uVar3 - 1;
      pcVar7 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar7;
    } while (cVar1 != '\0');
    uVar3 = ~uVar3;
    iVar5 = -1;
    pcVar2 = local_500;
    do {
      pcVar6 = pcVar2;
      if (iVar5 == 0) break;
      iVar5 = iVar5 + -1;
      pcVar6 = pcVar2 + 1;
      cVar1 = *pcVar2;
      pcVar2 = pcVar6;
    } while (cVar1 != '\0');
    pcVar2 = pcVar7 + -uVar3;
    pcVar7 = pcVar6 + -1;
    for (uVar4 = uVar3 >> 2; uVar4 != 0; uVar4 = uVar4 - 1) {
      *(undefined4 *)pcVar7 = *(undefined4 *)pcVar2;
      pcVar2 = pcVar2 + 4;
      pcVar7 = pcVar7 + 4;
    }
    for (uVar3 = uVar3 & 3; uVar3 != 0; uVar3 = uVar3 - 1) {
      *pcVar7 = *pcVar2;
      pcVar2 = pcVar2 + 1;
      pcVar7 = pcVar7 + 1;
    }
    FUN_004fcf60(local_500);
  }
  return;
}



/* ============================================================
 * Function: FUN_0076cb50 @ 0x0076cb50 (size=55)
 * Strings: D:\titan\squad.cpp
 * ============================================================ */

uint FUN_0076cb50(uint param_1)

{
  uint uVar1;
  int in_ECX;
  
  uVar1 = FUN_0068f180(2,s_D__titan_squad_cpp_00a5e9a0,0x466);
  *(uint *)(in_ECX + 0x70) = uVar1 % (param_1 >> 2) + param_1;
  return uVar1 / (param_1 >> 2);
}



/* ============================================================
 * Function: FUN_0076cc10 @ 0x0076cc10 (size=58)
 * Strings: D:\titan\squad.cpp
 * ============================================================ */

uint FUN_0076cc10(uint param_1)

{
  uint uVar1;
  int in_ECX;
  
  uVar1 = FUN_0068f180(2,s_D__titan_squad_cpp_00a5e9a0,0x48c);
  *(uint *)(in_ECX + 0x8c) = uVar1 % (param_1 >> 2) + param_1;
  return uVar1 / (param_1 >> 2);
}



/* ============================================================
 * Function: FUN_007aa480 @ 0x007aa480 (size=996)
 * Strings: D:\titan\formation.cpp
 * ============================================================ */

uint FUN_007aa480(int *param_1,undefined4 param_2)

{
  float fVar1;
  int iVar2;
  uint uVar3;
  float fVar4;
  float fVar5;
  float fVar6;
  bool bVar7;
  char cVar8;
  uint in_EAX;
  int iVar9;
  float *pfVar10;
  int iVar11;
  undefined4 *puVar12;
  undefined4 *in_ECX;
  int iVar13;
  int iVar14;
  float10 fVar15;
  char cStack_56;
  int iStack_50;
  int iStack_48;
  int iStack_40;
  float local_3c;
  int iStack_34;
  float fStack_30;
  float fStack_2c;
  float fStack_28;
  int iStack_24;
  int iStack_20;
  int iStack_1c;
  undefined4 uStack_18;
  undefined4 uStack_14;
  undefined4 uStack_10;
  undefined1 auStack_c [12];
  
  if ((param_1 != (int *)0x0) && (0 < param_1[0x2b])) {
    local_3c = 0.0;
    cVar8 = (**(code **)(*param_1 + 0x78))();
    if (cVar8 == '\0') {
      fVar15 = (float10)FUN_0052b8c0();
      local_3c = (float)fVar15;
    }
    iVar9 = param_1[0x2b];
    cVar8 = FUN_007ab880(iVar9,0);
    if ((cVar8 == '\0') || (cVar8 = FUN_007ab880(iVar9,0), cVar8 == '\0')) {
      FUN_007ab880(0,0);
      in_EAX = FUN_007ab880(0,0);
    }
    else {
      in_EAX = DAT_00a9d244;
      if (*(int *)(DAT_00a9d244 + 0x140) != 0) {
        iVar9 = *(int *)(*(int *)(DAT_00a9d244 + 0x144) + 0x8240);
        iStack_34 = 0;
        if (0 < iVar9) {
          do {
            iVar9 = FUN_0075d0f0(iStack_34);
            if (iVar9 != 0) {
              fVar1 = *(float *)(iVar9 + 0x1c);
              iVar2 = *(int *)(iVar9 + 0x10);
              iStack_40 = 0;
              fVar4 = (fVar1 + fVar1 + fVar1) * (float)iVar2;
              fVar5 = fVar4 * 0.5;
              if (0 < iVar2) {
                iVar14 = 0;
                iStack_50 = 0;
                do {
                  uVar3 = *(uint *)(iStack_50 + *(int *)(iVar9 + 0xc));
                  cStack_56 = '\0';
                  iStack_48 = 0;
                  if ((((-1 < (int)uVar3) &&
                       ((int)(uVar3 & 0x3ffff) < *(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0x10)))
                      && (iVar11 = *(int *)(*(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0xc) +
                                           (uVar3 & 0x3ffff) * 4), iVar11 != 0)) &&
                     ((*(uint *)(iVar11 + 4) == uVar3 && (iVar11 != 0)))) {
                    uStack_18 = *(undefined4 *)(iVar11 + 0x1c);
                    uStack_14 = *(undefined4 *)(iVar11 + 0x20);
                    uStack_10 = *(undefined4 *)(iVar11 + 0x24);
                    iStack_24 = param_1[7];
                    iStack_20 = param_1[8];
                    iStack_1c = param_1[9];
                    pfVar10 = (float *)FUN_0063de40(auStack_c,&iStack_24);
                    fStack_30 = *pfVar10;
                    fStack_2c = pfVar10[1];
                    fStack_28 = pfVar10[2];
                    bVar7 = true;
                    fVar6 = SQRT(fStack_30 * fStack_30 +
                                 fStack_28 * fStack_28 + fStack_2c * fStack_2c);
                    in_EAX = CONCAT22((short)((uint)fStack_28 >> 0x10),
                                      (ushort)(fVar6 < fVar5) << 8 |
                                      (ushort)(NAN(fVar6) || NAN(fVar5)) << 10 |
                                      (ushort)(fVar6 == fVar5) << 0xe);
                    if (fVar6 < fVar5) {
                      bVar7 = false;
                    }
                    do {
                      if (4 < iStack_48) {
                        if (cStack_56 == '\0') goto LAB_007aa858;
                        break;
                      }
                      if (bVar7) {
                        fVar15 = (float10)FUN_0068f280(2,0,fVar4,s_D__titan_formation_cpp_00a6017c,
                                                       0x53c);
                        fStack_30 = (float)(fVar15 - (float10)fVar5);
                        fStack_2c = local_3c;
                        fVar15 = (float10)FUN_0068f280(2,0,fVar4,s_D__titan_formation_cpp_00a6017c,
                                                       0x53e);
                        fStack_28 = (float)(fVar15 - (float10)fVar5);
                      }
                      cStack_56 = '\x01';
                      iVar11 = iStack_50;
                      if ((0 < iStack_50) && (iVar13 = 0, 0 < iStack_50)) {
                        pfVar10 = (float *)(in_ECX[2] + 0x14);
                        do {
                          if (((*pfVar10 - fVar1 < fStack_30) && (fStack_30 < fVar1 + *pfVar10)) &&
                             (pfVar10[2] - fVar1 < fStack_28)) {
                            fVar6 = fVar1 + pfVar10[2];
                            iVar11 = CONCAT22((short)((uint)iVar11 >> 0x10),
                                              (ushort)(fVar6 < fStack_28) << 8 |
                                              (ushort)(NAN(fVar6) || NAN(fStack_28)) << 10 |
                                              (ushort)(fVar6 == fStack_28) << 0xe);
                            if (fVar6 < fStack_28 == 0 && (fVar6 == fStack_28) == 0) {
                              bVar7 = true;
                              cStack_56 = '\0';
                              break;
                            }
                          }
                          iVar13 = iVar13 + 1;
                          pfVar10 = pfVar10 + 0xd;
                          iVar11 = iStack_40;
                        } while (iVar13 < iStack_40);
                      }
                      in_EAX = CONCAT31((int3)((uint)iVar11 >> 8),cStack_56);
                      iStack_48 = iStack_48 + 1;
                    } while (cStack_56 == '\0');
                    iVar11 = in_ECX[2];
                    *(undefined4 *)(iVar14 + 0x30 + iVar11) = 0xffffffff;
                    *(undefined4 *)(iVar14 + iVar11) = 0xffffffff;
                    *(undefined4 *)(iVar14 + 8 + iVar11) = 0;
                    *(undefined4 *)(iVar14 + 0xc + iVar11) = 0;
                    *(undefined4 *)(iVar14 + 0x10 + iVar11) = 0;
                    *(undefined4 *)(iVar14 + 0x14 + iVar11) = 0;
                    *(undefined4 *)(iVar14 + 0x18 + iVar11) = 0;
                    *(undefined4 *)(iVar14 + 0x1c + iVar11) = 0;
                    iVar11 = iVar14 + iVar11;
                    *(undefined4 *)(iVar11 + 0x24) = 0;
                    *(undefined4 *)(iVar11 + 0x20) = 0;
                    *(undefined4 *)(iVar11 + 0x2c) = 0;
                    *(undefined4 *)(iVar11 + 4) = 1;
                    *(undefined1 *)(iVar11 + 0x28) = 1;
                    puVar12 = (undefined4 *)(in_ECX[7] + iVar14);
                    puVar12[0xc] = 0xffffffff;
                    *puVar12 = 0xffffffff;
                    puVar12[2] = 0;
                    puVar12[3] = 0;
                    puVar12[4] = 0;
                    puVar12[5] = 0;
                    puVar12[6] = 0;
                    puVar12[7] = 0;
                    puVar12[1] = 1;
                    *(undefined1 *)(puVar12 + 10) = 1;
                    puVar12[9] = 0;
                    puVar12[8] = 0;
                    puVar12[0xb] = 0;
                    *(undefined4 *)(iVar14 + in_ECX[2]) = 0xffffffff;
                    *(undefined4 *)(iVar14 + 4 + in_ECX[2]) = *(undefined4 *)(iVar9 + 4);
                    pfVar10 = (float *)(iVar14 + 0x14 + in_ECX[2]);
                    *pfVar10 = fStack_30;
                    pfVar10[1] = fStack_2c;
                    pfVar10[2] = fStack_28;
                  }
                  iStack_50 = iStack_50 + 4;
                  iStack_40 = iStack_40 + 1;
                  iVar14 = iVar14 + 0x34;
                } while (iStack_40 < iVar2);
              }
            }
            iVar9 = *(int *)(DAT_00a9d244 + 0x144);
            iStack_34 = iStack_34 + 1;
          } while (iStack_34 < *(int *)(iVar9 + 0x8240));
        }
        *in_ECX = param_2;
        return CONCAT31((int3)((uint)iVar9 >> 8),1);
      }
    }
  }
LAB_007aa858:
  return in_EAX & 0xffffff00;
}



/* ============================================================
 * Function: FUN_00829be0 @ 0x00829be0 (size=2604)
 * Strings: transportPath
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_00829be0(int param_1)

{
  bool bVar1;
  char cVar2;
  int iVar3;
  undefined4 *puVar4;
  undefined4 uVar5;
  int iVar6;
  int iVar7;
  int iVar8;
  int *piVar9;
  int in_ECX;
  uint uVar10;
  int local_88;
  int local_80;
  int local_7c;
  undefined4 *local_78;
  int local_74;
  int local_70;
  int local_6c;
  undefined4 local_68;
  undefined4 local_64;
  undefined4 local_60;
  undefined4 local_5c;
  undefined4 local_58;
  undefined4 local_54;
  undefined1 local_50 [12];
  undefined1 local_44 [12];
  undefined4 local_38;
  undefined4 local_34;
  undefined4 local_30;
  int local_2c;
  char local_28;
  undefined *local_24;
  undefined *local_20;
  undefined4 local_1c;
  undefined1 local_18;
  undefined4 local_14;
  undefined4 local_10;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_00991ec8;
  local_c = ExceptionList;
  if (*(int *)(in_ECX + 8) == 0) {
    return 0;
  }
  local_78 = *(undefined4 **)(*(int *)(in_ECX + 8) + 8);
  if (local_78 == (undefined4 *)0x0) {
    return 0;
  }
  if (local_78[0x2e] == 0) {
    return 0;
  }
  ExceptionList = &local_c;
  iVar3 = FUN_00841c20(1,0);
  if (iVar3 == -1) {
    ExceptionList = local_c;
    return 0;
  }
  local_70 = FUN_005b2c10(iVar3);
  iVar3 = -1;
  local_88 = -1;
  if (param_1 == 1) {
    iVar3 = FUN_00841c20(6,0);
    local_88 = FUN_00841c20(7,0);
    if ((iVar3 != -1) && (local_88 != -1)) {
      puVar4 = (undefined4 *)FUN_005b3870(local_44,iVar3);
      FUN_00842130(2,0,*puVar4,puVar4[1],puVar4[2]);
      puVar4 = (undefined4 *)FUN_005b3870(local_44,local_88);
      FUN_00842130(3,0,*puVar4,puVar4[1],puVar4[2]);
      goto LAB_00829d0a;
    }
LAB_0082a5ba:
    uVar5 = 0;
  }
  else {
LAB_00829d0a:
    if (local_70 != 4) {
      FUN_008420b0(local_50,3,0);
      if (param_1 == 0) {
        uVar5 = FUN_008420b0(local_44,2,0);
        iVar3 = FUN_005dca40(uVar5);
        iVar6 = FUN_005dca40(local_50);
        if ((iVar3 == 0) || (iVar6 == 0)) goto LAB_0082a5ba;
        local_88 = (int)*(short *)(iVar6 + 0xc4);
        iVar3 = (int)*(short *)(iVar3 + 0xc4);
      }
      FUN_00842490(2);
      FUN_00842490(0x10);
      if ((DAT_00af1384 & 1) == 0) {
        DAT_00af1384 = DAT_00af1384 | 1;
        DAT_00af1374 = 0;
        DAT_00af1378 = 0;
        DAT_00af137c = 0;
        DAT_00af1380 = 0;
        DAT_00af1381 = 0;
        _DAT_00af1370 = &PTR_LAB_00997b78;
        FUN_004ce1a7(&LAB_0082a690);
      }
      iVar6 = DAT_00af1374;
      if (DAT_00af137c < 0) {
        DAT_00af137c = 1;
        iVar6 = FUN_00401080(4);
        if (iVar6 != 0) {
          uVar10 = (0 < (int)DAT_00af1378) - 1 & DAT_00af1378;
          if (DAT_00af1374 != 0) {
            iVar7 = 0;
            if (0 < (int)uVar10) {
              do {
                *(undefined4 *)(iVar6 + iVar7 * 4) = *(undefined4 *)(DAT_00af1374 + iVar7 * 4);
                iVar7 = iVar7 + 1;
              } while (iVar7 < (int)uVar10);
            }
            FUN_004010a0(DAT_00af1374);
          }
          goto LAB_00829e4b;
        }
      }
      else {
LAB_00829e4b:
        DAT_00af1374 = iVar6;
        DAT_00af1378 = 0;
      }
      local_74 = 3;
      iVar6 = FUN_004faa40(&local_74);
      if (iVar6 == -1) {
        FUN_006590f0(&local_74);
      }
      local_74 = 1;
      iVar6 = FUN_004faa40(&local_74);
      if (iVar6 == -1) {
        FUN_006590f0(&local_74);
      }
      local_74 = FUN_005b3fb0(s_transportPath_00a6fcf8);
      iVar6 = FUN_005b4290(local_74);
      if (iVar6 == 0) {
        ExceptionList = local_c;
        return 0;
      }
      if ((DAT_00af1384 & 2) == 0) {
        DAT_00af1384 = DAT_00af1384 | 2;
        DAT_00af135c = 0;
        DAT_00af1360 = 0;
        DAT_00af1364 = 0;
        DAT_00af1368 = 0;
        DAT_00af1369 = 0;
        _DAT_00af1358 = &PTR_LAB_00997b78;
        FUN_004ce1a7(&LAB_0082a670);
      }
      iVar7 = DAT_00af135c;
      if (DAT_00af1364 < 0) {
        DAT_00af1364 = 1;
        iVar7 = FUN_00401080(4);
        if (iVar7 != 0) {
          uVar10 = (0 < (int)DAT_00af1360) - 1 & DAT_00af1360;
          if (DAT_00af135c != 0) {
            iVar8 = 0;
            if (0 < (int)uVar10) {
              do {
                *(undefined4 *)(iVar7 + iVar8 * 4) = *(undefined4 *)(DAT_00af135c + iVar8 * 4);
                iVar8 = iVar8 + 1;
              } while (iVar8 < (int)uVar10);
            }
            FUN_004010a0(DAT_00af135c);
          }
          goto LAB_00829f93;
        }
      }
      else {
LAB_00829f93:
        DAT_00af135c = iVar7;
        DAT_00af1360 = 0;
      }
      FUN_00841c60(0xd,&DAT_00af1358);
      local_18 = 0;
      local_14 = 0xffffffff;
      local_10 = 0xffffffff;
      local_4 = 0;
      local_24 = &DAT_00af1358;
      local_20 = &DAT_00af1370;
      local_1c = 4;
      local_14 = FUN_005de2e0(iVar3);
      local_10 = FUN_005de2e0(local_88);
      cVar2 = FUN_00841f60(0xb,0);
      iVar7 = -1;
      if (cVar2 == '\x01') {
        iVar7 = local_70;
      }
      local_18 = 0;
      cVar2 = FUN_005dde10(local_78,iVar3,local_88,iVar6,&LAB_005ddbe0,&local_24,iVar7,0,1);
      if (cVar2 == '\0') {
        FUN_005b4180(local_74);
        local_70 = FUN_00841c20(0xe,0);
        if (-1 < local_70) {
          FUN_00841e10(0xe,0,0xffffffff);
          FUN_00841f00(0xf,0,0x7f7fffff);
          if ((DAT_00af1384 & 4) == 0) {
            DAT_00af1384 = DAT_00af1384 | 4;
            DAT_00af1344 = 0;
            DAT_00af1348 = 0;
            DAT_00af134c = 0;
            DAT_00af1350 = 0;
            DAT_00af1351 = 0;
            _DAT_00af1340 = &PTR_LAB_00997b78;
            FUN_004ce1a7(&LAB_0082a650);
          }
          iVar3 = DAT_00af1344;
          if (DAT_00af134c < 0) {
            DAT_00af134c = 1;
            iVar3 = FUN_00401080(4);
            if (iVar3 == 0) goto LAB_0082a162;
            uVar10 = (0 < (int)DAT_00af1348) - 1 & DAT_00af1348;
            if (DAT_00af1344 != 0) {
              iVar6 = 0;
              if (0 < (int)uVar10) {
                do {
                  *(undefined4 *)(iVar3 + iVar6 * 4) = *(undefined4 *)(DAT_00af1344 + iVar6 * 4);
                  iVar6 = iVar6 + 1;
                } while (iVar6 < (int)uVar10);
              }
              FUN_004010a0(DAT_00af1344);
            }
          }
          DAT_00af1344 = iVar3;
          DAT_00af1348 = 0;
LAB_0082a162:
          FUN_00841c60(0xd,&DAT_00af1340);
          FUN_005097c0(&local_70);
          FUN_00842490(0xd);
          FUN_00842210(0xd,&DAT_00af19b0,DAT_00af1348);
          iVar3 = 0;
          if (0 < (int)DAT_00af1348) {
            do {
              FUN_00841e10(0xd,iVar3,*(undefined4 *)(DAT_00af1344 + iVar3 * 4));
              iVar3 = iVar3 + 1;
            } while (iVar3 < (int)DAT_00af1348);
          }
          uVar5 = FUN_00829be0(param_1);
          ExceptionList = local_c;
          return uVar5;
        }
        goto LAB_0082a5ba;
      }
      local_6c = *(int *)(iVar6 + 0xc);
      if (local_6c == 0) {
        ExceptionList = local_c;
        return 0;
      }
      local_74 = *(int *)(iVar6 + 0x10);
      local_80 = -1;
      local_7c = -1;
      bVar1 = true;
      if ((DAT_00af1384 & 8) == 0) {
        DAT_00af1384 = DAT_00af1384 | 8;
        DAT_00af132c = (int *)0x0;
        DAT_00af1330 = 0;
        DAT_00af1334 = 0;
        DAT_00af1338 = 0;
        DAT_00af1339 = 0;
        _DAT_00af1328 = &PTR_LAB_00997b78;
        FUN_004ce1a7(&LAB_0082a630);
      }
      piVar9 = DAT_00af132c;
      if (DAT_00af1334 < 0) {
        DAT_00af1334 = 1;
        piVar9 = (int *)FUN_00401080(4);
        if (piVar9 != (int *)0x0) {
          uVar10 = (0 < (int)DAT_00af1330) - 1 & DAT_00af1330;
          if (DAT_00af132c != (int *)0x0) {
            iVar3 = 0;
            if (0 < (int)uVar10) {
              do {
                piVar9[iVar3] = DAT_00af132c[iVar3];
                iVar3 = iVar3 + 1;
              } while (iVar3 < (int)uVar10);
            }
            FUN_004010a0(DAT_00af132c);
          }
          goto LAB_0082a2c8;
        }
      }
      else {
LAB_0082a2c8:
        DAT_00af132c = piVar9;
        DAT_00af1330 = 0;
      }
      local_70 = 1;
      if (1 < local_74) {
        local_78 = (undefined4 *)(local_6c + 0xc);
        do {
          local_68 = local_78[-3];
          local_64 = local_78[-2];
          local_60 = local_78[-1];
          local_5c = *local_78;
          local_58 = local_78[1];
          local_54 = local_78[2];
          iVar3 = FUN_005dca40(&local_5c);
          iVar6 = FUN_005dca40(&local_68);
          if ((iVar3 == 0) || (iVar6 == 0)) goto LAB_0082a5ba;
          local_7c = (int)*(short *)(iVar3 + 0xc6);
          local_80 = (int)*(short *)(iVar6 + 0xc6);
          if ((DAT_00af132c != (int *)0x0) &&
             (iVar3 = 0, piVar9 = DAT_00af132c, 0 < (int)DAT_00af1330)) {
            do {
              if (*piVar9 == local_7c) {
                if (iVar3 != -1) goto LAB_0082a3af;
                break;
              }
              iVar3 = iVar3 + 1;
              piVar9 = piVar9 + 1;
            } while (iVar3 < (int)DAT_00af1330);
          }
          FUN_006590f0(&local_7c);
LAB_0082a3af:
          if ((DAT_00af132c != (int *)0x0) &&
             (iVar3 = 0, piVar9 = DAT_00af132c, 0 < (int)DAT_00af1330)) {
            do {
              if (*piVar9 == local_80) {
                if (iVar3 != -1) goto LAB_0082a3e3;
                break;
              }
              iVar3 = iVar3 + 1;
              piVar9 = piVar9 + 1;
            } while (iVar3 < (int)DAT_00af1330);
          }
          FUN_006590f0(&local_80);
LAB_0082a3e3:
          if (local_7c != local_80) {
            local_38 = DAT_00a6fd38;
            local_34 = DAT_00a6fd3c;
            local_30 = DAT_00a6fd40;
            local_28 = '\0';
            local_2c = *(int *)(*(int *)(DAT_00a9d244 + 0x140) + 0xf8);
            if (local_2c == 0) goto LAB_0082a5ba;
            FUN_006bd1b0(&local_68);
            FUN_006bd1b0(&local_5c);
            uVar5 = ftol(0,FUN_00829ba0,&local_38);
            uVar5 = ftol(uVar5);
            uVar5 = ftol(uVar5);
            uVar5 = ftol(uVar5);
            FUN_0091f020(uVar5);
            if (local_28 == '\0') {
              if (bVar1) {
                local_38 = local_68;
                local_30 = local_60;
              }
              else {
                local_38 = local_5c;
                local_30 = local_54;
              }
            }
            FUN_006bd180(&local_38);
            if (bVar1) {
              iVar3 = FUN_00841bb0(2);
              if (iVar3 < 1) {
                cVar2 = FUN_00842290(2,&DAT_00af15bc,1);
              }
              else {
                cVar2 = FUN_00842460(2,iVar3 + 1,0);
              }
              if (cVar2 == '\0') goto LAB_0082a5ba;
              FUN_00842130(2,iVar3,local_38,local_34,local_30);
              bVar1 = false;
            }
            else {
              iVar3 = FUN_00841bb0(0x10);
              if (iVar3 < 1) {
                cVar2 = FUN_00842290(0x10,&DAT_00af1ac4,1);
              }
              else {
                cVar2 = FUN_00842460(0x10,iVar3 + 1,0);
              }
              if (cVar2 == '\0') goto LAB_0082a5ba;
              FUN_00842130(0x10,iVar3,local_38,local_34,local_30);
              bVar1 = true;
            }
          }
          local_70 = local_70 + 1;
          local_78 = local_78 + 3;
        } while (local_70 < local_74);
        if (!bVar1) goto LAB_0082a5ba;
      }
      FUN_00842490(0x12);
      FUN_00842210(0x12,&DAT_00af1b7c,DAT_00af1330);
      iVar3 = 0;
      if (0 < (int)DAT_00af1330) {
        do {
          FUN_00841e10(0x12,iVar3,DAT_00af132c[iVar3]);
          iVar3 = iVar3 + 1;
        } while (iVar3 < (int)DAT_00af1330);
      }
    }
    uVar5 = 1;
  }
  ExceptionList = local_c;
  return uVar5;
}



/* ============================================================
 * Function: FUN_0083af00 @ 0x0083af00 (size=907)
 * Strings: BuildPlan(%s : %d): failing because building placement unitType(%d) is invalid. | BuildPlan(%s : %d): Failed checkPlacement, restarting plan. | buildPath
 * ============================================================ */

void FUN_0083af00(int param_1)

{
  char cVar1;
  int iVar2;
  undefined4 *puVar3;
  undefined4 uVar4;
  undefined4 uVar5;
  int *in_ECX;
  float10 fVar6;
  undefined4 uVar7;
  undefined4 uVar8;
  undefined4 uVar9;
  int iVar10;
  int iVar11;
  undefined4 local_84;
  undefined4 local_80;
  undefined4 local_7c;
  undefined4 local_78;
  undefined4 local_74;
  undefined4 local_70 [4];
  undefined1 local_60 [8];
  undefined4 uStack_58;
  undefined4 uStack_54;
  undefined4 uStack_50;
  undefined1 uStack_4c;
  undefined4 uStack_48;
  undefined4 uStack_44;
  undefined4 uStack_40;
  undefined4 uStack_3c;
  undefined4 uStack_38;
  undefined4 uStack_30;
  undefined4 uStack_2c;
  void *pvStack_10;
  void *pvStack_c;
  undefined *puStack_8;
  undefined4 uStack_4;
  
  uStack_4 = 0xffffffff;
  puStack_8 = &DAT_009920d0;
  pvStack_c = ExceptionList;
  ExceptionList = &pvStack_c;
  iVar2 = FUN_00505fe0(*(undefined4 *)(param_1 + 0xd0));
  if (iVar2 == 0) {
    FUN_007035d0(in_ECX[2],s_BuildPlan__s____d___failing_beca_00a70e20,in_ECX[1],in_ECX[3],
                 *(undefined4 *)(param_1 + 0xd0));
    FUN_00841e10(0x1a,0,0);
    (**(code **)(*in_ECX + 4))(2);
    ExceptionList = pvStack_10;
    return;
  }
  FUN_0063de90(&local_84);
  FUN_0063de90(&local_78);
  cVar1 = FUN_005a8840(0x18);
  if ((cVar1 == '\x01') ||
     (*(int *)(param_1 + 0xd0) == *(int *)(*(int *)(*(int *)(in_ECX[2] + 8) + 0x178) + 0x131c))) {
    local_84 = *(undefined4 *)(param_1 + 0x3c);
    local_80 = *(undefined4 *)(param_1 + 0x40);
    local_7c = *(undefined4 *)(param_1 + 0x44);
    local_78 = *(undefined4 *)(param_1 + 0x54);
    local_74 = *(undefined4 *)(param_1 + 0x58);
    local_70[0] = *(undefined4 *)(param_1 + 0x5c);
  }
  else {
    puVar3 = (undefined4 *)FUN_0063de90(local_60);
    local_84 = *puVar3;
    local_80 = puVar3[1];
    local_7c = puVar3[2];
    puVar3 = (undefined4 *)FUN_0063de90(local_60);
    local_78 = *puVar3;
    local_74 = puVar3[1];
    local_70[0] = puVar3[2];
  }
  cVar1 = (**(code **)(**(int **)(DAT_00a9d244 + 0x140) + 0x2c))
                    (*(undefined4 *)(param_1 + 0xd0),*(undefined4 *)(in_ECX[2] + 4),
                     (undefined4 *)(param_1 + 0x60),&local_84,&local_78,1,5,0);
  if (cVar1 == '\0') {
    FUN_007f0610(8,0);
    FUN_007035d0(in_ECX[2],s_BuildPlan__s____d___Failed_check_00a71130,in_ECX[1],in_ECX[3]);
    (**(code **)(*in_ECX + 4))(0);
    ExceptionList = pvStack_10;
    return;
  }
  uVar4 = FUN_005b2a50(*(undefined4 *)(param_1 + 0xd0));
  uVar5 = FUN_007f1cb0(uVar4);
  cVar1 = FUN_005b6870(uVar5,uVar4);
  if (cVar1 != '\x01') {
    ExceptionList = pvStack_10;
    return;
  }
  iVar2 = FUN_00841c20(0x19,0);
  FUN_00841e10(0x19,0,iVar2 + 1);
  uStack_40 = 0;
  uStack_3c = 0;
  uStack_38 = 0;
  FUN_00532720(0);
  FUN_00532720(0);
  FUN_00532720(0);
  uStack_40 = *(undefined4 *)(param_1 + 0x60);
  uStack_38 = *(undefined4 *)(param_1 + 0x68);
  uStack_3c = *(undefined4 *)(param_1 + 100);
  uStack_2c = local_80;
  puStack_8._0_1_ = 0;
  puStack_8._1_3_ = 0;
  uStack_30 = local_84;
  FUN_007f1970(local_70,1);
  fVar6 = (float10)FUN_0063e3a0(&uStack_40);
  if ((float10)10000.0 < fVar6) {
    uVar4 = FUN_005b3fb0(s_buildPath_00a71124);
    iVar2 = FUN_005b4290(uVar4);
    if (iVar2 != 0) {
      uStack_58 = 0;
      uStack_54 = 0;
      uStack_48 = 0xffffffff;
      uStack_44 = 0xffffffff;
      uStack_4c = 0;
      uStack_50 = 1;
      puStack_8._0_1_ = 1;
      FUN_005b4b70(local_70,&uStack_40,iVar2,&uStack_58);
      iVar11 = *(int *)(iVar2 + 0x10);
      if (0 < iVar11) {
        iVar10 = in_ECX[3];
        uVar4 = *(undefined4 *)(iVar2 + 0xc);
        uVar5 = *(undefined4 *)(param_1 + 8);
        uVar9 = *(undefined4 *)(param_1 + 4);
        uVar8 = *(undefined4 *)(param_1 + 0xd0);
        uVar7 = *(undefined4 *)(in_ECX[2] + 4);
        goto LAB_0083b25c;
      }
      puStack_8._0_1_ = 0;
    }
  }
  iVar10 = in_ECX[3];
  iVar11 = 0;
  uVar4 = 0;
  uVar5 = *(undefined4 *)(param_1 + 8);
  uVar9 = *(undefined4 *)(param_1 + 4);
  uVar8 = *(undefined4 *)(param_1 + 0xd0);
  uVar7 = *(undefined4 *)(in_ECX[2] + 4);
LAB_0083b25c:
  FUN_004eafe0(uVar7,uVar8,&uStack_40,uVar9,uVar5,0,0xffffffff,iVar10,uVar4,iVar11);
  (**(code **)(*in_ECX + 4))(3);
  ExceptionList = pvStack_10;
  return;
}



/* ============================================================
 * Function: FUN_00857550 @ 0x00857550 (size=836)
 * Strings: D:\core\d3drenderer.cpp | Warning - Adapter information list is NULL validating multisample mode | Error - adapter device information list is NULL validating multisample mode | Error - adapter device information list is NULL attempting reference rasterizer change validating multisample mode | Error - device mode info list is NULL validating multisample mode | CheckDeviceMultiSampleType failed %ld - %s | Error - unable to find acceptable multisample format.  Even turning off doesn't work | CheckDeviceMultiSampleType failed on depth/stencil buffer %ld - %s
 * ============================================================ */

void FUN_00857550(int *param_1)

{
  int *piVar1;
  uint uVar2;
  int iVar3;
  int iVar4;
  int iVar5;
  undefined4 uVar6;
  int in_ECX;
  int *piVar7;
  char *pcVar8;
  
  iVar4 = DAT_00aa9584;
  iVar5 = *param_1;
  if (iVar5 != 0) {
    piVar1 = (int *)(*(int *)(*(int *)(in_ECX + 0x1c68) + 4) +
                    (uint)*(ushort *)(in_ECX + 0x1bac) * 0x634);
    if (piVar1 == (int *)0x0) {
      *(char **)(DAT_00aa9584 + 0x8c00) = s_D__core_d3drenderer_cpp_00a739c0;
      *(undefined4 *)(iVar4 + 0x8c04) = 0x33a;
      *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
      FUN_0064ef60(DAT_00aa9584,s_Warning___Adapter_information_li_00a73bf0);
      *param_1 = 0;
      return;
    }
    piVar7 = piVar1 + (uint)*(ushort *)(in_ECX + 0x1bae) * 0x3e;
    if (piVar7 == (int *)0x0) {
      *(char **)(DAT_00aa9584 + 0x8c00) = s_D__core_d3drenderer_cpp_00a739c0;
      *(undefined4 *)(iVar4 + 0x8c04) = 0x344;
      *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
      FUN_0064ef60(DAT_00aa9584,s_Error___adapter_device_informati_00a73ba4);
      *param_1 = 0;
      return;
    }
    if (*(char *)(in_ECX + 0x1bd1) != '\0') {
      uVar2 = 0;
      piVar7 = piVar1;
      if (*(ushort *)(piVar1 + 0x7c) != 0) {
        do {
          if (*piVar7 == 2) {
            piVar7 = piVar1 + uVar2 * 0x3e;
            if (piVar7 != (int *)0x0) goto LAB_008576af;
            break;
          }
          uVar2 = uVar2 + 1;
          piVar7 = piVar7 + 0x3e;
        } while (uVar2 < *(ushort *)(piVar1 + 0x7c));
      }
      *(char **)(DAT_00aa9584 + 0x8c00) = s_D__core_d3drenderer_cpp_00a739c0;
      *(undefined4 *)(iVar4 + 0x8c04) = 0x357;
      *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
      FUN_0064ef60(DAT_00aa9584,s_Error___adapter_device_informati_00a73b30);
      *param_1 = 0;
      return;
    }
LAB_008576af:
    iVar3 = (uint)*(ushort *)(in_ECX + 0x1bb0) * 0x10 + piVar7[0x38];
    if (iVar3 == 0) {
      *(char **)(DAT_00aa9584 + 0x8c00) = s_D__core_d3drenderer_cpp_00a739c0;
      *(undefined4 *)(iVar4 + 0x8c04) = 0x362;
      *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
      FUN_0064ef60(DAT_00aa9584,s_Error___device_mode_info_list_is_00a73aec);
      *param_1 = 0;
      return;
    }
    do {
      iVar4 = (**(code **)(**(int **)(in_ECX + 0x1d4) + 0x2c))
                        (*(int **)(in_ECX + 0x1d4),*(undefined2 *)(in_ECX + 0x1bac),*piVar7,
                         piVar1[0x18b],*(char *)(in_ECX + 0xc) == '\0',iVar5);
      iVar5 = DAT_00aa9584;
      if (iVar4 != -0x7789f796) {
        if (iVar4 < 0) {
          *(char **)(DAT_00aa9584 + 0x8c00) = s_D__core_d3drenderer_cpp_00a739c0;
          *(undefined4 *)(iVar5 + 0x8c04) = 0x392;
          *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
          uVar6 = FUN_00673d90(iVar4);
          pcVar8 = s_CheckDeviceMultiSampleType_faile_00a73ac0;
LAB_0085787e:
          FUN_0064ef60(DAT_00aa9584,pcVar8,iVar4,uVar6);
          *param_1 = 0;
          return;
        }
        iVar4 = (**(code **)(**(int **)(in_ECX + 0x1d4) + 0x2c))
                          (*(int **)(in_ECX + 0x1d4),*(undefined2 *)(in_ECX + 0x1bac),*piVar7,
                           *(undefined4 *)(iVar3 + 0xc),*(char *)(in_ECX + 0xc) == '\0',*param_1);
        iVar5 = DAT_00aa9584;
        if (iVar4 != -0x7789f796) {
          if (-1 < iVar4) {
            return;
          }
          *(char **)(DAT_00aa9584 + 0x8c00) = s_D__core_d3drenderer_cpp_00a739c0;
          *(undefined4 *)(iVar5 + 0x8c04) = 0x3a9;
          *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
          uVar6 = FUN_00673d90(iVar4);
          pcVar8 = s_CheckDeviceMultiSampleType_faile_00a73a24;
          goto LAB_0085787e;
        }
      }
      iVar5 = DAT_00aa9584;
      if (*param_1 < 1) {
        *(char **)(DAT_00aa9584 + 0x8c00) = s_D__core_d3drenderer_cpp_00a739c0;
        *(undefined4 *)(iVar5 + 0x8c04) = 0x380;
        *(undefined1 *)(DAT_00aa9584 + 0x8c0c) = 0;
        FUN_0064ef60(DAT_00aa9584,s_Error___unable_to_find_acceptabl_00a73a68);
        *param_1 = 0;
        return;
      }
      iVar5 = *param_1 + -1;
      *param_1 = iVar5;
      if (iVar5 < 2) {
        *param_1 = 0;
      }
      iVar5 = *param_1;
    } while (iVar5 != 0);
  }
  return;
}



/* ============================================================
 * Function: FUN_0087b620 @ 0x0087b620 (size=54)
 * Strings: Can't set path for area %d -- area does not exist!
 * ============================================================ */

void FUN_0087b620(undefined4 param_1,undefined4 param_2,undefined4 param_3)

{
  int iVar1;
  
  iVar1 = FUN_007f55b0(param_1);
  if (iVar1 == 0) {
    FUN_0065cc10(s_Can_t_set_path_for_area__d____ar_00a75ea4,param_1);
    return;
  }
  FUN_00881c70(param_2,param_3);
  return;
}



/* ============================================================
 * Function: FUN_0087b660 @ 0x0087b660 (size=69)
 * Strings: Can't set path for area %d -- area does not exist!
 * ============================================================ */

void FUN_0087b660(undefined4 param_1,undefined4 param_2,undefined4 param_3,undefined4 param_4,
                 undefined4 param_5,undefined4 param_6)

{
  int iVar1;
  
  iVar1 = FUN_007f55b0(param_1);
  if (iVar1 == 0) {
    FUN_0065cc10(s_Can_t_set_path_for_area__d____ar_00a75ea4,param_1);
    return;
  }
  FUN_00881d00(param_2,param_3,param_4,param_5,param_6);
  return;
}



/* ============================================================
 * Function: FUN_009221f0 @ 0x009221f0 (size=2757)
 * Strings: Cannot build connection %s (%d), it has already been built | Cannot build connection %s (%d), random map initialization failed. | Cannot build connection %s (%d), need at least two areas to connect. | Build connection failed: could not init the pather
 * ============================================================ */

/* WARNING: Globals starting with '_' overlap smaller symbols at the same address */

undefined4 FUN_009221f0(void)

{
  int iVar1;
  bool bVar2;
  bool bVar3;
  uint uVar4;
  char cVar5;
  undefined4 uVar6;
  int iVar7;
  undefined4 *puVar8;
  int *piVar9;
  int iVar10;
  undefined4 *in_ECX;
  uint uVar11;
  int *piVar12;
  int iVar13;
  uint uVar14;
  undefined4 uVar15;
  int local_20;
  uint local_18;
  int local_14;
  uint local_10;
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_009964eb;
  local_c = ExceptionList;
  iVar13 = 0;
  if (*(char *)(in_ECX + 5) != '\0') {
    ExceptionList = &local_c;
    uVar6 = FUN_00923950(*in_ECX);
    FUN_0065cc10(s_Cannot_build_connection__s___d___00a86b40,uVar6);
    ExceptionList = local_c;
    return 0;
  }
  iVar1 = *(int *)(DAT_00a9d244 + 0xd24);
  if (iVar1 == 0) {
    ExceptionList = &local_c;
    uVar6 = FUN_00923950(*in_ECX);
    FUN_0065cc10(s_Cannot_build_connection__s___d___00a86afc,uVar6);
    ExceptionList = local_c;
    return 0;
  }
  ExceptionList = &local_c;
  *(undefined1 *)(in_ECX + 5) = 1;
  if ((in_ECX[2] == 0) && ((int)in_ECX[0x11] < 2)) {
    uVar6 = FUN_00923950(*in_ECX);
    FUN_0065cc10(s_Cannot_build_connection__s___d___00a86ab4,uVar6);
    ExceptionList = local_c;
    return 0;
  }
  local_14 = 0;
  if (0 < (int)in_ECX[0x1b]) {
    iVar7 = FUN_00401080(0x3c);
    local_4 = 0;
    if (iVar7 == 0) {
      local_14 = 0;
    }
    else {
      local_14 = FUN_00944d20();
    }
    local_4 = 0xffffffff;
    if ((local_14 == 0) ||
       (cVar5 = FUN_00944da0(*(undefined4 *)(*(int *)(DAT_00a9d244 + 0x140) + 0xf8),
                             *(undefined4 *)(DAT_00a9d244 + 0x148)), cVar5 == '\0')) {
      FUN_0065cc10(s_Build_connection_failed__could_n_00a86a80);
      ExceptionList = local_c;
      return 0;
    }
    FUN_00944ea0(in_ECX[10]);
    if (0 < (int)in_ECX[0x1b]) {
      iVar7 = 0;
      do {
        puVar8 = (undefined4 *)(in_ECX[0x1a] + iVar7);
        FUN_00944ed0(*puVar8,puVar8[1],*(undefined4 *)(in_ECX[0x1a] + 8 + iVar7));
        iVar13 = iVar13 + 1;
        iVar7 = iVar7 + 0xc;
      } while (iVar13 < (int)in_ECX[0x1b]);
    }
  }
  if ((DAT_00b0cbec & 1) == 0) {
    DAT_00b0cbec = DAT_00b0cbec | 1;
    DAT_00b0cbdc = (undefined4 *)0x0;
    DAT_00b0cbe0 = 0;
    DAT_00b0cbe4 = 0;
    DAT_00b0cbe8 = 0;
    DAT_00b0cbe9 = '\0';
    _DAT_00b0cbd8 = &PTR_LAB_00997b78;
    FUN_004ce1a7(&LAB_00922d00);
  }
  puVar8 = DAT_00b0cbdc;
  if (DAT_00b0cbe4 < 0) {
    DAT_00b0cbe4 = 1;
    puVar8 = (undefined4 *)FUN_00401080(4);
    if (puVar8 != (undefined4 *)0x0) {
      uVar11 = (0 < (int)DAT_00b0cbe0) - 1 & DAT_00b0cbe0;
      if (DAT_00b0cbdc != (undefined4 *)0x0) {
        iVar13 = 0;
        if (0 < (int)uVar11) {
          do {
            puVar8[iVar13] = DAT_00b0cbdc[iVar13];
            iVar13 = iVar13 + 1;
          } while (iVar13 < (int)uVar11);
        }
        FUN_004010a0(DAT_00b0cbdc);
      }
      goto LAB_00922458;
    }
  }
  else {
LAB_00922458:
    DAT_00b0cbdc = puVar8;
    DAT_00b0cbe0 = 0;
  }
  if ((DAT_00b0cbec & 2) == 0) {
    DAT_00b0cbec = DAT_00b0cbec | 2;
    DAT_00b0cbc4 = (int *)0x0;
    DAT_00b0cbc8 = 0;
    DAT_00b0cbcc = 0;
    DAT_00b0cbd0 = 0;
    DAT_00b0cbd1 = '\0';
    _DAT_00b0cbc0 = &PTR_LAB_00997b78;
    FUN_004ce1a7(&LAB_00922ce0);
  }
  piVar9 = DAT_00b0cbc4;
  if (DAT_00b0cbcc < 0) {
    DAT_00b0cbcc = 1;
    piVar9 = (int *)FUN_00401080(4);
    if (piVar9 == (int *)0x0) goto LAB_00922546;
    uVar11 = (0 < (int)DAT_00b0cbc8) - 1 & DAT_00b0cbc8;
    if (DAT_00b0cbc4 != (int *)0x0) {
      iVar13 = 0;
      if (0 < (int)uVar11) {
        do {
          piVar9[iVar13] = DAT_00b0cbc4[iVar13];
          iVar13 = iVar13 + 1;
        } while (iVar13 < (int)uVar11);
      }
      FUN_004010a0(DAT_00b0cbc4);
    }
  }
  DAT_00b0cbc4 = piVar9;
  DAT_00b0cbc8 = 0;
LAB_00922546:
  local_20 = 0;
  if (0 < *(int *)(iVar1 + 0xb8)) {
    do {
      puVar8 = DAT_00b0cbdc;
      if (DAT_00b0cbe4 < 0) {
        DAT_00b0cbe4 = 1;
        puVar8 = (undefined4 *)FUN_00401080(4);
        if (puVar8 != (undefined4 *)0x0) {
          uVar11 = (0 < (int)DAT_00b0cbe0) - 1 & DAT_00b0cbe0;
          if (DAT_00b0cbdc != (undefined4 *)0x0) {
            iVar13 = 0;
            if (0 < (int)uVar11) {
              do {
                puVar8[iVar13] = DAT_00b0cbdc[iVar13];
                iVar13 = iVar13 + 1;
              } while (iVar13 < (int)uVar11);
            }
            FUN_004010a0(DAT_00b0cbdc);
          }
          goto LAB_009225e2;
        }
      }
      else {
LAB_009225e2:
        DAT_00b0cbdc = puVar8;
        DAT_00b0cbe0 = 0;
      }
      piVar9 = DAT_00b0cbc4;
      if (DAT_00b0cbcc < 0) {
        DAT_00b0cbcc = 1;
        piVar9 = (int *)FUN_00401080(4);
        if (piVar9 != (int *)0x0) {
          uVar11 = (0 < (int)DAT_00b0cbc8) - 1 & DAT_00b0cbc8;
          if (DAT_00b0cbc4 != (int *)0x0) {
            iVar13 = 0;
            if (0 < (int)uVar11) {
              do {
                piVar9[iVar13] = DAT_00b0cbc4[iVar13];
                iVar13 = iVar13 + 1;
              } while (iVar13 < (int)uVar11);
            }
            FUN_004010a0(DAT_00b0cbc4);
          }
          goto LAB_0092266e;
        }
      }
      else {
LAB_0092266e:
        DAT_00b0cbc4 = piVar9;
        DAT_00b0cbc8 = 0;
      }
      bVar3 = true;
      switch(in_ECX[2]) {
      case 0:
        iVar7 = 0;
        iVar13 = DAT_00b0cbe4;
        if (0 < (int)in_ECX[0x11]) {
          do {
            uVar11 = DAT_00b0cbe0;
            iVar10 = in_ECX[0x10];
            if ((((int)(DAT_00b0cbe0 + 1) <= iVar13) || (DAT_00b0cbe9 == '\0')) &&
               (cVar5 = FUN_004ccd90(DAT_00b0cbe0 + 1,0), iVar13 = DAT_00b0cbe4, cVar5 != '\0')) {
              DAT_00b0cbdc[uVar11] = *(undefined4 *)(iVar10 + iVar7 * 4);
              iVar13 = DAT_00b0cbe4;
            }
            iVar7 = iVar7 + 1;
          } while (iVar7 < (int)in_ECX[0x11]);
        }
        break;
      case 1:
        iVar13 = 0;
        if (0 < *(int *)(iVar1 + 0x90)) {
          do {
            uVar6 = FUN_006630c0(iVar13);
            uVar6 = FUN_0065d930(uVar6);
            uVar11 = DAT_00b0cbe0;
            if ((((int)(DAT_00b0cbe0 + 1) <= DAT_00b0cbe4) || (DAT_00b0cbe9 == '\0')) &&
               (cVar5 = FUN_004ccd90(DAT_00b0cbe0 + 1,0), cVar5 != '\0')) {
              DAT_00b0cbdc[uVar11] = uVar6;
            }
            iVar13 = iVar13 + 1;
          } while (iVar13 < *(int *)(iVar1 + 0x90));
        }
        break;
      case 2:
        iVar7 = 0;
        iVar13 = FUN_00663120(local_20);
        if (0 < iVar13) {
          do {
            uVar6 = FUN_00663150(local_20,iVar7);
            uVar6 = FUN_0065d930(uVar6);
            uVar11 = DAT_00b0cbe0;
            if ((((int)(DAT_00b0cbe0 + 1) <= DAT_00b0cbe4) || (DAT_00b0cbe9 == '\0')) &&
               (cVar5 = FUN_004ccd90(DAT_00b0cbe0 + 1,0), cVar5 != '\0')) {
              DAT_00b0cbdc[uVar11] = uVar6;
            }
            iVar7 = iVar7 + 1;
            iVar13 = FUN_00663120(local_20);
          } while (iVar7 < iVar13);
        }
        bVar3 = false;
        break;
      case 3:
        iVar13 = local_20 + 1;
        if (iVar13 < *(int *)(iVar1 + 0xb8)) {
          do {
            iVar10 = 0;
            iVar7 = FUN_00666040(iVar13);
            if (0 < iVar7) {
              do {
                uVar6 = FUN_006630f0(iVar13,iVar10);
                uVar6 = FUN_0065d930(uVar6);
                uVar11 = DAT_00b0cbe0;
                if ((((int)(DAT_00b0cbe0 + 1) <= DAT_00b0cbe4) || (DAT_00b0cbe9 == '\0')) &&
                   (cVar5 = FUN_004ccd90(DAT_00b0cbe0 + 1,0), cVar5 != '\0')) {
                  DAT_00b0cbdc[uVar11] = uVar6;
                }
                iVar10 = iVar10 + 1;
                iVar7 = FUN_00666040(iVar13);
              } while (iVar10 < iVar7);
            }
            iVar13 = iVar13 + 1;
          } while (iVar13 < *(int *)(iVar1 + 0xb8));
        }
      }
      uVar4 = DAT_00b0cbe0;
      uVar11 = DAT_00b0cbe0;
      if (in_ECX[2] == 3) {
        iVar13 = FUN_00666040(local_20);
        uVar11 = iVar13 * uVar4;
      }
      if ((1 < (int)uVar11) || ((in_ECX[2] == 3 && (0 < (int)uVar11)))) {
        local_18 = 0;
        if ((2 < (int)uVar11) && ((float)in_ECX[4] < 1.0)) {
          if (in_ECX[2] != 3) {
            if (*(char *)(in_ECX + 3) == '\0') {
              if ((bVar3) && (2 < (int)uVar4)) {
                local_18 = uVar4;
                uVar11 = local_18;
              }
              else {
                uVar11 = uVar4 - 1;
              }
            }
            else {
              uVar11 = local_18;
              if (0 < (int)(uVar4 - 1)) {
                uVar11 = 0;
                iVar13 = 1;
                do {
                  if (iVar13 < (int)uVar4) {
                    uVar11 = uVar11 + (uVar4 - iVar13);
                  }
                  bVar2 = iVar13 < (int)(uVar4 - 1);
                  iVar13 = iVar13 + 1;
                } while (bVar2);
              }
            }
          }
          local_18 = uVar11;
          local_10 = ftol();
          if ((int)(local_18 - local_10) < 1) {
            local_10 = local_18 - 1;
          }
          iVar13 = 0;
          if (0 < (int)local_18) {
            do {
              uVar11 = DAT_00b0cbc8;
              if ((((int)(DAT_00b0cbc8 + 1) <= DAT_00b0cbcc) || (DAT_00b0cbd1 == '\0')) &&
                 (cVar5 = FUN_004ccd90(DAT_00b0cbc8 + 1,0), cVar5 != '\0')) {
                DAT_00b0cbc4[uVar11] = iVar13;
              }
              iVar13 = iVar13 + 1;
            } while (iVar13 < (int)local_18);
          }
          iVar13 = 0;
          if (0 < (int)local_18) {
            do {
              piVar9 = DAT_00b0cbc4;
              iVar10 = FUN_0068f1c0(3,local_18 - 1,s_D__titan_rmConnection_cpp_00a86a64,0xe5);
              iVar7 = piVar9[iVar13];
              piVar9[iVar13] = piVar9[iVar10];
              piVar9[iVar10] = iVar7;
              iVar13 = iVar13 + 1;
            } while (iVar13 < (int)local_18);
          }
          piVar9 = DAT_00b0cbc4;
          if (DAT_00b0cbcc < (int)local_10) {
            if (DAT_00b0cbcc < 1) {
              DAT_00b0cbcc = 1;
            }
            for (; DAT_00b0cbcc < (int)local_10; DAT_00b0cbcc = DAT_00b0cbcc * 2) {
            }
            piVar9 = (int *)FUN_00401080(DAT_00b0cbcc << 2);
            if (piVar9 == (int *)0x0) goto LAB_00922a8c;
            uVar11 = DAT_00b0cbc8;
            if ((int)local_10 < (int)DAT_00b0cbc8) {
              uVar11 = local_10;
            }
            if (DAT_00b0cbc4 != (int *)0x0) {
              iVar13 = 0;
              if (0 < (int)uVar11) {
                do {
                  piVar9[iVar13] = DAT_00b0cbc4[iVar13];
                  iVar13 = iVar13 + 1;
                } while (iVar13 < (int)uVar11);
              }
              FUN_004010a0(DAT_00b0cbc4);
            }
          }
          DAT_00b0cbc4 = piVar9;
          DAT_00b0cbc8 = local_10;
        }
LAB_00922a8c:
        if (in_ECX[2] == 3) {
          iVar7 = 0;
          local_10 = 0;
          iVar13 = FUN_00666040(local_20);
          if (0 < iVar13) {
            do {
              uVar6 = FUN_006630f0(local_20,local_10);
              uVar6 = FUN_0065d930(uVar6);
              iVar13 = 0;
              uVar11 = DAT_00b0cbc8;
              piVar9 = DAT_00b0cbc4;
              if (0 < (int)uVar4) {
                do {
                  if ((piVar9 != (int *)0x0) && (iVar10 = 0, piVar12 = piVar9, 0 < (int)uVar11)) {
                    do {
                      if (*piVar12 == iVar7) {
                        if (iVar10 != -1) goto LAB_00922b2d;
                        break;
                      }
                      iVar10 = iVar10 + 1;
                      piVar12 = piVar12 + 1;
                    } while (iVar10 < (int)uVar11);
                  }
                  FUN_00922d20(uVar6,DAT_00b0cbdc[iVar13],local_14);
                  uVar11 = DAT_00b0cbc8;
                  piVar9 = DAT_00b0cbc4;
LAB_00922b2d:
                  iVar7 = iVar7 + 1;
                  iVar13 = iVar13 + 1;
                } while (iVar13 < (int)uVar4);
              }
              local_10 = local_10 + 1;
              iVar13 = FUN_00666040(local_20);
            } while ((int)local_10 < iVar13);
          }
        }
        else if (*(char *)(in_ECX + 3) == '\0') {
          iVar13 = 0;
          if (0 < (int)uVar4) {
            do {
              if ((DAT_00b0cbc4 != (int *)0x0) &&
                 (iVar7 = 0, piVar9 = DAT_00b0cbc4, 0 < (int)DAT_00b0cbc8)) {
                do {
                  if (*piVar9 == iVar13) {
                    if (iVar7 != -1) goto LAB_00922c6f;
                    break;
                  }
                  iVar7 = iVar7 + 1;
                  piVar9 = piVar9 + 1;
                } while (iVar7 < (int)DAT_00b0cbc8);
              }
              if (iVar13 == uVar4 - 1) {
                if ((bVar3) && (2 < (int)uVar4)) {
                  uVar6 = *DAT_00b0cbdc;
                  uVar15 = DAT_00b0cbdc[iVar13];
                  goto LAB_00922c68;
                }
              }
              else {
                uVar6 = DAT_00b0cbdc[iVar13 + 1];
                uVar15 = DAT_00b0cbdc[iVar13];
LAB_00922c68:
                FUN_00922d20(uVar15,uVar6,local_14);
              }
LAB_00922c6f:
              iVar13 = iVar13 + 1;
            } while (iVar13 < (int)uVar4);
          }
        }
        else {
          iVar13 = 0;
          if (0 < (int)(uVar4 - 1)) {
            iVar7 = 0;
            local_10 = 1;
            uVar11 = DAT_00b0cbc8;
            puVar8 = DAT_00b0cbdc;
            uVar14 = local_10;
            do {
              for (; (int)uVar14 < (int)uVar4; uVar14 = uVar14 + 1) {
                if ((DAT_00b0cbc4 != (int *)0x0) &&
                   (iVar10 = 0, piVar9 = DAT_00b0cbc4, 0 < (int)uVar11)) {
                  do {
                    if (*piVar9 == iVar13) {
                      if (iVar10 != -1) goto LAB_00922bdb;
                      break;
                    }
                    iVar10 = iVar10 + 1;
                    piVar9 = piVar9 + 1;
                  } while (iVar10 < (int)uVar11);
                }
                FUN_00922d20(*(undefined4 *)(iVar7 + (int)puVar8),puVar8[uVar14],local_14);
                uVar11 = DAT_00b0cbc8;
                puVar8 = DAT_00b0cbdc;
LAB_00922bdb:
                iVar13 = iVar13 + 1;
              }
              uVar14 = local_10 + 1;
              iVar7 = iVar7 + 4;
              bVar3 = (int)local_10 < (int)(uVar4 - 1);
              local_10 = uVar14;
            } while (bVar3);
          }
        }
      }
    } while (((in_ECX[2] == 2) || (in_ECX[2] == 3)) &&
            (local_20 = local_20 + 1, local_20 < *(int *)(iVar1 + 0xb8)));
  }
  if (local_14 != 0) {
    FUN_00944d50();
    FUN_004010a0(local_14);
  }
  ExceptionList = local_c;
  return 1;
}



/* ============================================================
 * Function: FUN_0094ace2 @ 0x0094ace2 (size=37)
 * Strings: GetTempPathW | kernel32.dll
 * ============================================================ */

void FUN_0094ace2(void)

{
  FUN_004cdc0e("kernel32.dll","GetTempPathW",&PTR_FUN_00a9a000,DAT_00b0ce8c,&LAB_004cde42);
                    /* WARNING: Could not recover jumptable at 0x0094ad01. Too many branches */
                    /* WARNING: Treating indirect jump as call */
  (*(code *)PTR_FUN_00a9a000)();
  return;
}



