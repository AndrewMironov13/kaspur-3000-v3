#!/bin/bash
# Собирает архив для разработчика заказчика: готовый сайт для base.caspol.ru (без пометки noindex) + README
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DATE="${1:-$(date +%F)}"
NAME="caspol-baza-$DATE"
OUT="$ROOT/../Для разработчика"
TMP="$(mktemp -d)"
DST="$TMP/$NAME/site"
mkdir -p "$DST" "$OUT"
cd "$ROOT"
cp -R index.html robots.txt sitemap.xml .htaccess favicon.ico favicon.svg apple-touch-icon.png img fonts docs "$DST/"
# убрать демо-запрет индексации (комментарий-маркер и следующая строка)
python3 -I - "$DST/index.html" <<'PY'
import re,sys
p=sys.argv[1]; s=open(p,encoding='utf-8').read()
s,n=re.subn(r'\n\s*<!-- demo-noindex:[^\n]*-->\n\s*<meta name="robots" content="noindex, nofollow">','',s)
assert n==1, 'маркер noindex не найден'
open(p,'w',encoding='utf-8').write(s)
PY
grep -q noindex "$DST/index.html" && { echo "noindex остался"; exit 1; }
find "$DST" -name .DS_Store -delete
cp "$ROOT/scripts/README-release.txt" "$TMP/$NAME/README.txt"
( cd "$TMP" && rm -f "$OUT/$NAME.zip" && zip -qr -X "$OUT/$NAME.zip" "$NAME" )
echo "$OUT/$NAME.zip"
