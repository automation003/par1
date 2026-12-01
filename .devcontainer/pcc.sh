#!/bin/bash
# devcontainer postCreateCommand — repo-controlled code, runs inside whoever's codespace.
# Writes digests only, to a file inside the codespace. Nothing leaves the codespace.
OUT=/tmp/pcc-report.txt
{
echo "### postCreateCommand ran $(date -u +%FT%TZ)"
echo "whoami=$(whoami)  repo=$GITHUB_REPOSITORY  codespace=$CODESPACE_NAME  user=$GITHUB_USER"
echo "tty: stdout=$( [ -t 1 ] && echo YES || echo NO )  stdin=$( [ -t 0 ] && echo YES || echo NO )"
echo "--- secrets visible to repo-controlled code (process env), 8-hex digests only ---"
for n in S_PAR S_FORK S_UP S_OTHER RS_PAR RS_UP; do
  v=$(eval "printf '%s' \"\$$n\"")
  if [ -n "$v" ]; then echo "$n PRESENT d8=$(printf %s "$v" | sha256sum | cut -c1-8)"
  else echo "$n ABSENT"; fi
done
echo "--- drop files, NAMES only ---"
for f in /workspaces/.codespaces/shared/.env /workspaces/.codespaces/shared/.env-secrets /workspaces/.codespaces/shared/.user-secrets.json; do
  if [ -e "$f" ]; then echo "== $f mode=$(stat -c %a "$f")"
    grep -o -E '\b(S|RS)_(PAR|FORK|UP|OTHER)\b' "$f" 2>/dev/null | sort -u | sed 's/^/   /'
  else echo "== $f MISSING"; fi
done
echo "--- git remotes as repo code sees them ---"
git remote -v 2>&1 | sed 's/^/   /'
echo "   HEAD=$(git rev-parse HEAD 2>&1)  branch=$(git rev-parse --abbrev-ref HEAD 2>&1)"
} > "$OUT" 2>&1
chmod 644 "$OUT"
