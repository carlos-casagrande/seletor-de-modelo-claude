#!/usr/bin/env bash
# Gera o zip e as notas da release a partir do LEIA-ME.md.
# Uso: scripts/empacotar-release.sh <pasta-de-saida>
# Saída: <pasta>/Seletor-de-Modelo-IA-X.Y.Z.zip, <pasta>/notas.md, <pasta>/versao.txt
set -euo pipefail
out="${1:?uso: empacotar-release.sh <pasta-de-saida>}"
mkdir -p "$out"

versao=$(sed -n 's/^\*\*Versão \([0-9][0-9.]*\) — .*/\1/p' LEIA-ME.md | head -n1)
[ -n "$versao" ] || { echo "Linha '**Versão X.Y.Z — ...**' não encontrada no LEIA-ME.md" >&2; exit 1; }

# Entrada do histórico: da linha "- **X.Y.Z (" até a próxima entrada, linha em branco ou título.
notas=$(awk -v v="$versao" '
  $0 ~ "^- \\*\\*" v " \\(" { dentro=1; sub(/^- \*\*[^*]*\*\* — /, ""); print; next }
  dentro && ($0 ~ /^- \*\*/ || $0 ~ /^[[:space:]]*$/ || $0 ~ /^## /) { exit }
  dentro { sub(/^[[:space:]]+/, ""); print }
' LEIA-ME.md | paste -sd' ' -)
[ -n "$notas" ] || { echo "Entrada $versao não encontrada no Histórico de versões do LEIA-ME.md" >&2; exit 1; }

notas="$(printf "%s" "$notas" | sed "s/^./\U&/")"
printf '%s\n\nInstalação e histórico completo no LEIA-ME.md. O zip anexo traz o pacote inteiro.\n' "$notas" > "$out/notas.md"
printf '%s' "$versao" > "$out/versao.txt"
rm -f "$out/Seletor-de-Modelo-IA-$versao.zip"
zip -q -X "$out/Seletor-de-Modelo-IA-$versao.zip" \
  LEIA-ME.md LICENSE.md settings-hook-exemplo.json skills/seletor-de-modelo/SKILL.md
echo "Versão $versao empacotada em $out"
