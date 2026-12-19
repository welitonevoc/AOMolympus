// Auto-decompiled by Ghidra 12.1.4 ARM64 | Program: aomxnocd.exe | Subsystem: granny_3d

/* ============================================================
 * Function: FUN_00447780 @ 0x00447780 (size=770)
 * Strings: binkw32.dll | esoclientX.dll | granny.dll | mss32.dll | rockalldll.dll | unicows.dll | zoneaccessx.dll | data\proto.xmb | data\protox.xmb | data\techtree.xmb | data\techtreex.xmb | data\protox.xml
 * ============================================================ */

uint FUN_00447780(void)

{
  undefined1 *puVar1;
  undefined4 uVar2;
  uint uVar3;
  uint uVar4;
  undefined1 local_214 [508];
  void *pvStack_18;
  undefined4 uStack_10;
  void *pvStack_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0096ba6b;
  pvStack_c = ExceptionList;
  ExceptionList = &pvStack_c;
  FUN_004fbd10();
  local_4 = 0;
  (*(code *)PTR_FUN_00a99fe8)(0,local_214,0x104);
  puVar1 = puStack_8;
  uVar2 = FUN_0067bb50(&stack0xfffffde0,0,puStack_8);
  FUN_004fcf40(u_binkw32_dll_00a0a948);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_binkw32_dll_00a0a948);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_esoclientX_dll_00a0a928);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_granny_dll_00a0a910);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_mss32_dll_00a0a8fc);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_rockalldll_dll_00a0a8dc);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_unicows_dll_00a0a8c4);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_zoneaccessx_dll_00a0a8a4);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_data_proto_xmb_00a0a884);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_data_protox_xmb_00a0a864);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_data_techtree_xmb_00a0a840);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_data_techtreex_xmb_00a0a818);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_data_protox_xml_00a0a7f8);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_data_techtreex_xml_00a0a7d0);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_startup_gamex_cfg_00a0a7ac);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_startup_production_cfg_00a0a77c);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar2 = FUN_0067bb50(uVar2);
  FUN_004fcf40(u_trigger2_basicvcnomain_xs_00a0a748);
  uVar2 = FUN_004fcc30(uVar2,puVar1);
  uVar3 = FUN_0067bb50(uVar2);
  uVar4 = 0;
  if (DAT_00aa0ec0 != 0) {
    uVar4 = FUN_0067ace0();
  }
  uStack_10 = 0xffffffff;
  thunk_FUN_004fd150();
  ExceptionList = pvStack_18;
  return uVar3 ^ uVar4;
}



/* ============================================================
 * Function: FUN_0062c500 @ 0x0062c500 (size=180)
 * Strings: VisualNone | Visual | VisualMesh | VisualSprite | VisualParticle | VisualGranny | VisualLightning
 * ============================================================ */

int FUN_0062c500(char *param_1)

{
  int iVar1;
  
  if (param_1 == (char *)0x0) {
    return -2;
  }
  iVar1 = stricmp(param_1,s_VisualNone_00a26334);
  if (iVar1 == 0) {
    return -1;
  }
  iVar1 = stricmp(param_1,s_Visual_00a2632c);
  if (iVar1 == 0) {
    return 0;
  }
  iVar1 = stricmp(param_1,s_VisualMesh_00a26320);
  if (iVar1 == 0) {
    return 0;
  }
  iVar1 = stricmp(param_1,s_VisualSprite_00a26310);
  if (iVar1 == 0) {
    return 1;
  }
  iVar1 = stricmp(param_1,s_VisualParticle_00a26300);
  if (iVar1 == 0) {
    return 2;
  }
  iVar1 = stricmp(param_1,s_VisualGranny_00a262f0);
  if (iVar1 == 0) {
    return 3;
  }
  iVar1 = stricmp(param_1,s_VisualLightning_00a262e0);
  return (-(uint)(iVar1 != 0) & 0xfffffffa) + 4;
}



/* ============================================================
 * Function: FUN_0076a110 @ 0x0076a110 (size=1888)
 * Strings: %s%s_anim | %stemporary_anim.txt | Visual | VisualGranny | VisualNone
 * ============================================================ */

undefined4 FUN_0076a110(void)

{
  bool bVar1;
  char cVar2;
  int iVar3;
  undefined4 uVar4;
  int iVar5;
  char *pcVar6;
  int iVar7;
  int in_ECX;
  uint uVar8;
  uint uVar9;
  char *pcVar10;
  char *pcVar11;
  int local_c44;
  int local_c40;
  int local_c3c;
  undefined **local_c38;
  int local_c34;
  int local_c30;
  int local_c2c;
  undefined1 local_c28;
  char local_c27;
  int local_c24;
  char local_c1c [260];
  char local_b18 [260];
  undefined1 local_a14 [260];
  char local_910 [260];
  char local_80c [1024];
  char local_40c [1024];
  void *local_c;
  undefined1 *puStack_8;
  undefined4 local_4;
  
  local_4 = 0xffffffff;
  puStack_8 = &LAB_0098dd6e;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  iVar3 = FUN_00505fe0(*(undefined4 *)(in_ECX + 0x40));
  if (iVar3 != 0) {
    uVar4 = FUN_004fcc40(*(undefined4 *)(iVar3 + 0xc));
    FUN_00659bb0(local_910,0x104,s__s_s_anim_00a5e8b8,uVar4);
    uVar8 = 0xffffffff;
    pcVar6 = local_910;
    do {
      pcVar11 = pcVar6;
      if (uVar8 == 0) break;
      uVar8 = uVar8 - 1;
      pcVar11 = pcVar6 + 1;
      cVar2 = *pcVar6;
      pcVar6 = pcVar11;
    } while (cVar2 != '\0');
    uVar8 = ~uVar8;
    pcVar6 = pcVar11 + -uVar8;
    pcVar11 = local_c1c;
    for (uVar9 = uVar8 >> 2; uVar9 != 0; uVar9 = uVar9 - 1) {
      *(undefined4 *)pcVar11 = *(undefined4 *)pcVar6;
      pcVar6 = pcVar6 + 4;
      pcVar11 = pcVar11 + 4;
    }
    for (uVar8 = uVar8 & 3; uVar8 != 0; uVar8 = uVar8 - 1) {
      *pcVar11 = *pcVar6;
      pcVar6 = pcVar6 + 1;
      pcVar11 = pcVar11 + 1;
    }
    uVar8 = 0xffffffff;
    pcVar6 = &DAT_00a5e8b0;
    do {
      pcVar11 = pcVar6;
      if (uVar8 == 0) break;
      uVar8 = uVar8 - 1;
      pcVar11 = pcVar6 + 1;
      cVar2 = *pcVar6;
      pcVar6 = pcVar11;
    } while (cVar2 != '\0');
    uVar8 = ~uVar8;
    iVar3 = -1;
    pcVar6 = local_c1c;
    do {
      pcVar10 = pcVar6;
      if (iVar3 == 0) break;
      iVar3 = iVar3 + -1;
      pcVar10 = pcVar6 + 1;
      cVar2 = *pcVar6;
      pcVar6 = pcVar10;
    } while (cVar2 != '\0');
    pcVar6 = pcVar11 + -uVar8;
    pcVar11 = pcVar10 + -1;
    for (uVar9 = uVar8 >> 2; uVar9 != 0; uVar9 = uVar9 - 1) {
      *(undefined4 *)pcVar11 = *(undefined4 *)pcVar6;
      pcVar6 = pcVar6 + 4;
      pcVar11 = pcVar11 + 4;
    }
    for (uVar8 = uVar8 & 3; uVar8 != 0; uVar8 = uVar8 - 1) {
      *pcVar11 = *pcVar6;
      pcVar6 = pcVar6 + 1;
      pcVar11 = pcVar11 + 1;
    }
    uVar8 = 0xffffffff;
    pcVar6 = local_910;
    do {
      pcVar11 = pcVar6;
      if (uVar8 == 0) break;
      uVar8 = uVar8 - 1;
      pcVar11 = pcVar6 + 1;
      cVar2 = *pcVar6;
      pcVar6 = pcVar11;
    } while (cVar2 != '\0');
    uVar8 = ~uVar8;
    pcVar6 = pcVar11 + -uVar8;
    pcVar11 = local_b18;
    for (uVar9 = uVar8 >> 2; uVar9 != 0; uVar9 = uVar9 - 1) {
      *(undefined4 *)pcVar11 = *(undefined4 *)pcVar6;
      pcVar6 = pcVar6 + 4;
      pcVar11 = pcVar11 + 4;
    }
    for (uVar8 = uVar8 & 3; uVar8 != 0; uVar8 = uVar8 - 1) {
      *pcVar11 = *pcVar6;
      pcVar6 = pcVar6 + 1;
      pcVar11 = pcVar11 + 1;
    }
    uVar8 = 0xffffffff;
    pcVar6 = &DAT_00a1ced0;
    do {
      pcVar11 = pcVar6;
      if (uVar8 == 0) break;
      uVar8 = uVar8 - 1;
      pcVar11 = pcVar6 + 1;
      cVar2 = *pcVar6;
      pcVar6 = pcVar11;
    } while (cVar2 != '\0');
    uVar8 = ~uVar8;
    iVar3 = -1;
    pcVar6 = local_b18;
    do {
      pcVar10 = pcVar6;
      if (iVar3 == 0) break;
      iVar3 = iVar3 + -1;
      pcVar10 = pcVar6 + 1;
      cVar2 = *pcVar6;
      pcVar6 = pcVar10;
    } while (cVar2 != '\0');
    pcVar6 = pcVar11 + -uVar8;
    pcVar11 = pcVar10 + -1;
    for (uVar9 = uVar8 >> 2; uVar9 != 0; uVar9 = uVar9 - 1) {
      *(undefined4 *)pcVar11 = *(undefined4 *)pcVar6;
      pcVar6 = pcVar6 + 4;
      pcVar11 = pcVar11 + 4;
    }
    for (uVar8 = uVar8 & 3; uVar8 != 0; uVar8 = uVar8 - 1) {
      *pcVar11 = *pcVar6;
      pcVar6 = pcVar6 + 1;
      pcVar11 = pcVar11 + 1;
    }
    FUN_004fbd60(local_c1c);
    local_4 = 0;
    iVar3 = FUN_00518f90(&local_c40,1,6,0);
    local_4 = 0xffffffff;
    thunk_FUN_004fd150();
    if (iVar3 != 0) {
      uVar4 = FUN_004fcc40();
      FUN_00659bb0(local_a14,0x104,s__stemporary_anim_txt_00a5e898,uVar4);
      FUN_004fbd60(local_a14);
      local_4 = 1;
      iVar3 = FUN_00518f90(&local_c40,2,6,0);
      local_4 = 0xffffffff;
      thunk_FUN_004fd150();
      if (iVar3 == 0) {
        FUN_0051b780();
        ExceptionList = local_c;
        return 0;
      }
      local_c40 = 0;
      local_c24 = -1;
      local_c44 = -1;
      local_c34 = 0;
      local_c30 = 0;
      local_c2c = 0;
      local_c27 = '\0';
      local_c38 = &PTR_LAB_0099e8e8;
      local_4._0_1_ = 2;
      local_4._1_3_ = 0;
      local_c28 = 1;
      FUN_004bf820(0,0);
      local_c3c = 0;
      bVar1 = false;
      iVar5 = FUN_0051ac90(local_80c,0x400);
      while (iVar5 != 0) {
        local_c40 = local_c40 + 1;
        uVar8 = 0xffffffff;
        pcVar6 = local_80c;
        do {
          pcVar11 = pcVar6;
          if (uVar8 == 0) break;
          uVar8 = uVar8 - 1;
          pcVar11 = pcVar6 + 1;
          cVar2 = *pcVar6;
          pcVar6 = pcVar11;
        } while (cVar2 != '\0');
        uVar8 = ~uVar8;
        pcVar6 = pcVar11 + -uVar8;
        pcVar11 = local_40c;
        for (uVar9 = uVar8 >> 2; uVar9 != 0; uVar9 = uVar9 - 1) {
          *(undefined4 *)pcVar11 = *(undefined4 *)pcVar6;
          pcVar6 = pcVar6 + 4;
          pcVar11 = pcVar11 + 4;
        }
        for (uVar8 = uVar8 & 3; uVar8 != 0; uVar8 = uVar8 - 1) {
          *pcVar11 = *pcVar6;
          pcVar6 = pcVar6 + 1;
          pcVar11 = pcVar11 + 1;
        }
        pcVar6 = strtok(local_40c,&DAT_00a5e870);
        if (pcVar6 == (char *)0x0) {
LAB_0076a5d0:
          FUN_0051aaa0(iVar3,local_80c);
        }
        else {
          uVar8 = 0xffffffff;
          pcVar11 = pcVar6;
          do {
            if (uVar8 == 0) break;
            uVar8 = uVar8 - 1;
            cVar2 = *pcVar11;
            pcVar11 = pcVar11 + 1;
          } while (cVar2 != '\0');
          if (((1 < ~uVar8 - 1) && (*pcVar6 == '/')) && (pcVar6[1] == '*')) {
            if (!bVar1) {
              bVar1 = true;
              goto LAB_0076a5d0;
            }
LAB_0076a669:
            FUN_0051b780();
            FUN_0051b780();
            goto LAB_0076a839;
          }
          uVar8 = 0xffffffff;
          pcVar11 = pcVar6;
          do {
            if (uVar8 == 0) break;
            uVar8 = uVar8 - 1;
            cVar2 = *pcVar11;
            pcVar11 = pcVar11 + 1;
          } while (cVar2 != '\0');
          if (((1 < ~uVar8 - 1) && (*pcVar6 == '*')) && (pcVar6[1] == '/')) {
            if (!bVar1) goto LAB_0076a669;
            bVar1 = false;
            goto LAB_0076a5d0;
          }
          if (bVar1) goto LAB_0076a5d0;
          if ((*pcVar6 == '/') && (pcVar6[1] == '/')) {
            if ((pcVar6[2] == '-') && (pcVar6[3] == '-')) goto LAB_0076a623;
            goto LAB_0076a5d0;
          }
          iVar5 = stricmp(pcVar6,&DAT_00a5e890);
          if (iVar5 == 0) {
            if (local_c3c == 0) {
              local_c3c = 1;
              pcVar6 = strtok((char *)0x0,&DAT_00a5e870);
              if (pcVar6 != (char *)0x0) {
                local_c44 = -1;
                uVar4 = FUN_0058c3b0(pcVar6);
                cVar2 = FUN_0040e510(pcVar6,uVar4,&local_c44);
                if (cVar2 == '\0') {
                  local_c44 = -1;
                }
                if (-1 < local_c44) goto LAB_0076a5d0;
              }
            }
            goto LAB_0076a669;
          }
          iVar7 = stricmp(pcVar6,&DAT_00a5e88c);
          iVar5 = local_c30;
          if (iVar7 == 0) {
            local_c24 = local_c24 + 1;
            if (local_c30 == local_c24) {
              if (((local_c30 + 1 <= local_c2c) || (local_c27 == '\0')) &&
                 (cVar2 = FUN_004bf820(local_c30 + 1,0), cVar2 != '\0')) {
                *(undefined1 *)(local_c34 + iVar5) = 0;
              }
            }
            else {
              *(char *)(local_c34 + local_c24) = *(char *)(local_c34 + local_c24) + '\x01';
            }
            goto LAB_0076a5d0;
          }
          iVar5 = stricmp(pcVar6,&DAT_00a5e888);
          if (iVar5 == 0) {
            local_c24 = local_c24 + -1;
            if (local_c24 == -1) {
              local_c3c = 0;
            }
            if ((local_c30 + -1 != -1) && (local_c24 < local_c30 + -2)) {
              FUN_004bf820(local_c30 + -1,0);
            }
            goto LAB_0076a5d0;
          }
          iVar5 = stricmp(pcVar6,s_Visual_00a2632c);
          if (((iVar5 == 0) || (iVar5 = stricmp(pcVar6,s_VisualGranny_00a262f0), iVar5 == 0)) ||
             (iVar5 = stricmp(pcVar6,s_VisualNone_00a26334), iVar5 == 0)) {
            FUN_0051aaa0(iVar3,local_80c);
            if ((local_c3c != 0) &&
               (cVar2 = FUN_0076a870(iVar3,local_c44,&local_c38,local_c1c,local_c40,local_c24),
               cVar2 == '\0')) goto LAB_0076a669;
          }
          else {
            iVar5 = stricmp(pcVar6,(char *)&PTR_LAB_00676170_4_00a5e884);
            if (iVar5 != 0) goto LAB_0076a5d0;
          }
        }
LAB_0076a623:
        iVar5 = FUN_0051ac90(local_80c,0x400);
      }
      FUN_0051b780();
      FUN_0051b780();
      if (!bVar1) {
        FUN_004fbd60(local_b18);
        local_4._0_1_ = 3;
        cVar2 = FUN_00519570(&local_c44,0);
        local_4._0_1_ = 2;
        thunk_FUN_004fd150();
        if (cVar2 != '\0') {
          FUN_004fbd60(local_b18);
          local_4._0_1_ = 4;
          FUN_005196e0(&local_c44,0x80,0);
          local_4._0_1_ = 2;
          thunk_FUN_004fd150();
          FUN_004fbd60(local_b18);
          local_4._0_1_ = 5;
          FUN_00519960(&local_c44,0);
          local_4._0_1_ = 2;
          thunk_FUN_004fd150();
        }
        FUN_004fbd60(local_c1c);
        local_4._0_1_ = 6;
        FUN_004fbd60(local_b18);
        local_4._0_1_ = 7;
        cVar2 = FUN_00519b80(&local_c40,&local_c44,0);
        local_4._0_1_ = 6;
        thunk_FUN_004fd150();
        local_4._0_1_ = 2;
        thunk_FUN_004fd150();
        if (cVar2 != '\0') {
          FUN_004fbd60(local_a14);
          local_4._0_1_ = 8;
          FUN_004fbd60(local_c1c);
          local_4._0_1_ = 9;
          cVar2 = FUN_00519b80(&local_c3c,&local_c44,0);
          local_4._0_1_ = 8;
          thunk_FUN_004fd150();
          local_4._0_1_ = 2;
          thunk_FUN_004fd150();
          local_c38 = &PTR_LAB_0099e8e8;
          if (cVar2 != '\0') {
            if (local_c34 != 0) {
              FUN_004010a0(local_c34);
            }
            ExceptionList = local_c;
            return 1;
          }
        }
      }
LAB_0076a839:
      local_c38 = &PTR_LAB_0099e8e8;
      if (local_c34 != 0) {
        FUN_004010a0(local_c34);
      }
    }
  }
  ExceptionList = local_c;
  return 0;
}



/* ============================================================
 * Function: FUN_008c3e80 @ 0x008c3e80 (size=595)
 * Strings: Granny | Scale
 * ============================================================ */

void FUN_008c3e80(void)

{
  float *pfVar1;
  float fVar2;
  undefined1 *puVar3;
  char cVar4;
  int iVar5;
  int iVar6;
  undefined4 *puVar7;
  int extraout_ECX;
  uint uVar8;
  uint uVar9;
  char *pcVar10;
  char *pcVar11;
  undefined1 *in_stack_00000118;
  void *in_stack_00002994;
  char *in_stack_000029a4;
  wchar_t *pwVar12;
  undefined4 uVar13;
  void *local_c;
  undefined1 *local_8;
  int local_4;
  
  local_4 = -1;
  local_8 = &LAB_00994d56;
  local_c = ExceptionList;
  ExceptionList = &local_c;
  FUN_004ce350();
  uVar8 = 0xffffffff;
  pcVar10 = in_stack_000029a4;
  do {
    pcVar11 = pcVar10;
    if (uVar8 == 0) break;
    uVar8 = uVar8 - 1;
    pcVar11 = pcVar10 + 1;
    cVar4 = *pcVar10;
    pcVar10 = pcVar11;
  } while (cVar4 != '\0');
  uVar8 = ~uVar8;
  pcVar10 = pcVar11 + -uVar8;
  pcVar11 = &stack0x0000000c;
  for (uVar9 = uVar8 >> 2; uVar9 != 0; uVar9 = uVar9 - 1) {
    *(undefined4 *)pcVar11 = *(undefined4 *)pcVar10;
    pcVar10 = pcVar10 + 4;
    pcVar11 = pcVar11 + 4;
  }
  for (uVar8 = uVar8 & 3; uVar8 != 0; uVar8 = uVar8 - 1) {
    *pcVar11 = *pcVar10;
    pcVar10 = pcVar10 + 1;
    pcVar11 = pcVar11 + 1;
  }
  uVar8 = 0xffffffff;
  do {
    if (uVar8 == 0) break;
    uVar8 = uVar8 - 1;
    cVar4 = *in_stack_000029a4;
    in_stack_000029a4 = in_stack_000029a4 + 1;
  } while (cVar4 != '\0');
  uVar8 = ~uVar8;
  (&stack0x00000008)[uVar8] = 0x78;
  (&stack0x00000009)[uVar8] = 0x6d;
  (&stack0x0000000a)[uVar8] = 0x6c;
  FUN_004fbd60(&stack0x0000000c);
  iVar5 = FUN_00518f90(&local_8,1,6,0);
  thunk_FUN_004fd150();
  if (iVar5 != 0) {
    FUN_0051b780();
    FUN_0055ef80();
    cVar4 = FUN_0055f400(&stack0x0000000c,0,1);
    puVar3 = in_stack_00000118;
    if ((cVar4 != '\0') && (local_8 = in_stack_00000118, in_stack_00000118 != (undefined1 *)0x0)) {
      uVar13 = 0;
      pwVar12 = u_Granny_00a84714;
      FUN_0055e1b0(u_Granny_00a84714,0);
      iVar5 = FUN_004fcab0(pwVar12,uVar13);
      if (iVar5 == 0) {
        local_4 = *(int *)(puVar3 + 0x10);
        iVar5 = 0;
        if (0 < local_4) {
          do {
            iVar6 = FUN_0055e060(iVar5);
            if (iVar6 != 0) {
              FUN_0055e1b0();
              iVar6 = FUN_004fcab0(u_Scale_00a84708,0);
              if (((iVar6 == 0) && (cVar4 = FUN_0055de50(&local_c), cVar4 != '\0')) &&
                 (*(void **)(extraout_ECX + 0x48) = local_c, (float)local_c != 1.0)) {
                pfVar1 = (float *)(extraout_ECX + 0x20);
                *pfVar1 = (float)local_c * *pfVar1;
                *(float *)(extraout_ECX + 0x24) = (float)local_c * *(float *)(extraout_ECX + 0x24);
                *(float *)(extraout_ECX + 0x28) = (float)local_c * *(float *)(extraout_ECX + 0x28);
                fVar2 = *(float *)(extraout_ECX + 0x48);
                *(float *)(extraout_ECX + 0x2c) = fVar2 * *(float *)(extraout_ECX + 0x2c);
                *(float *)(extraout_ECX + 0x30) = fVar2 * *(float *)(extraout_ECX + 0x30);
                *(float *)(extraout_ECX + 0x34) = fVar2 * *(float *)(extraout_ECX + 0x34);
                puVar7 = (undefined4 *)FUN_0063de40(&stack0x00000000,pfVar1);
                *(undefined4 *)(extraout_ECX + 0x14) = *puVar7;
                *(undefined4 *)(extraout_ECX + 0x18) = puVar7[1];
                *(undefined4 *)(extraout_ECX + 0x1c) = puVar7[2];
                fVar2 = *(float *)(extraout_ECX + 0x18) * 0.5;
                *(float *)(extraout_ECX + 0x44) = fVar2;
                *(undefined4 *)(extraout_ECX + 0x38) = 0;
                *(undefined4 *)(extraout_ECX + 0x40) = 0;
                *(float *)(extraout_ECX + 0x3c) = fVar2 + *(float *)(extraout_ECX + 0x24);
              }
            }
            iVar5 = iVar5 + 1;
          } while (iVar5 < local_4);
        }
      }
    }
    FUN_0055f140();
  }
  ExceptionList = in_stack_00002994;
  return;
}



