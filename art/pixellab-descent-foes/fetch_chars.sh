#!/bin/bash
# usage: fetch_chars.sh name:id ...
for n in "$@"; do k=${n%%:*}; id=${n##*:}; d=art/pixellab-descent-foes/raw/$k; mkdir -p $d
 for i in 1 2 3 4 5 6; do (cd $d && curl -sS -m 60 -o c.zip "https://api.pixellab.ai/mcp/characters/$id/download" && unzip -qo c.zip 2>/dev/null && rm -f c.zip) && [ -d $d/Idle ] && break; sleep 20; done; ls $d | tr '\n' ' '; echo; done
