#!/usr/bin/env bash
set -euo pipefail
source /home/viethung_k67/Desktop/uart2/env_cadence.sh
cd "${UART_BASE}/equivalence_checking"

STAGE="${1:-synth}"
if [[ "$STAGE" == "synth" ]]; then
    lec -LP -Nogui -Dofile lec_synth.do
elif [[ "$STAGE" == "layout" ]]; then
    lec -LP -Nogui -Dofile lec_layout.do
else
    echo "Usage: $0 [synth|layout]"
    exit 1
fi
