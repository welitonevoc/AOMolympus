#!/usr/bin/env bash
# Instala hooks git do projeto Olympus.
# Uso: bash scripts/hooks/install_hooks.sh
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
HOOKS="$ROOT/.git/hooks"
mkdir -p "$HOOKS"

# ---------- pre-commit: bloqueia commit na main ----------
cat > "$HOOKS/pre-commit" << 'EOF'
#!/usr/bin/env bash
branch="$(git rev-parse --abbrev-ref HEAD)"
if [ "$branch" = "main" ]; then
  echo "ERRO (R1): commit direto na 'main' é proibido. Use 'develop'." >&2
  exit 1
fi
exit 0
EOF

# ---------- commit-msg: valida formato ----------
cat > "$HOOKS/commit-msg" << 'EOF'
#!/usr/bin/env bash
msg_file="$1"
first="$(head -n1 "$msg_file")"

# Permite merge e revert gerados pelo git
case "$first" in
  Merge*|Revert*) exit 0 ;;
esac

pattern='^(feat|fix|refactor|docs|chore|perf)\([a-z0-9_-]+\): .+'
if ! echo "$first" | grep -Eq "$pattern"; then
  echo "ERRO: primeira linha deve ser 'tipo(área): resumo'." >&2
  echo "Tipos: feat|fix|refactor|docs|chore|perf" >&2
  exit 1
fi

if ! grep -Eq '^Card: .+' "$msg_file"; then
  echo "ERRO: faltou a linha 'Card: <id do AgEnFK>' no commit." >&2
  exit 1
fi
exit 0
EOF

# ---------- pre-push: bloqueia main e push forçado ----------
cat > "$HOOKS/pre-push" << 'EOF'
#!/usr/bin/env bash
zero="0000000000000000000000000000000000000000"
while read -r local_ref local_sha remote_ref remote_sha; do
  if [ "$remote_ref" = "refs/heads/main" ]; then
    echo "ERRO (R1): push para 'main' é proibido." >&2
    exit 1
  fi
  # Bloqueia push não fast-forward (equivale a force / reescrita de histórico)
  if [ "$remote_sha" != "$zero" ] && [ "$local_sha" != "$zero" ]; then
    if ! git merge-base --is-ancestor "$remote_sha" "$local_sha" 2>/dev/null; then
      echo "ERRO (R2): push não fast-forward (reescrita de histórico) bloqueado." >&2
      echo "Use 'git revert' para desfazer commits." >&2
      exit 1
    fi
  fi
done
exit 0
EOF

chmod +x "$HOOKS/pre-commit" "$HOOKS/commit-msg" "$HOOKS/pre-push"
echo "Hooks instalados em $HOOKS"
