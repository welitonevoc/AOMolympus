#!/bin/bash
# ============================================================================
# sync-to-sdcard.sh — Sincronização Workspace → /sdcard
# ============================================================================
# Copia TUDO do workspace para /sdcard/Documents/age of mythology olympus
# exceto .git, node_modules, .agenfk-install, .freellmapi-install, debug_model_diag.txt
# Execute após qualquer commit/procedimento para manter o device atualizado.
# ============================================================================
SRC="/root/Documents/deepseek-harness/default-workspace/age of mythology olympus"
DST="/sdcard/Documents/age of mythology olympus"

mkdir -p "$DST"

# Excluir arquivos/diretórios que não devem ir pro device
EXCLUDES=(
    ".git"
    "node_modules"
    ".agenfk-install"
    ".freellmapi-install"
    "debug_model_diag.txt"
    "*.log"
    "*.tmp"
)

# Build rsync exclude args
EXCLUDE_ARGS=()
for pattern in "${EXCLUDES[@]}"; do
    EXCLUDE_ARGS+=("--exclude=$pattern")
done

# Sincronizar com rsync (mais rápido e confiável que cp)
rsync -av --delete "${EXCLUDE_ARGS[@]}" "$SRC/" "$DST/"

echo "✅ [Sync Workspace → SDCard] Sincronizado de $SRC para $DST (excluídos: ${EXCLUDES[*]})"