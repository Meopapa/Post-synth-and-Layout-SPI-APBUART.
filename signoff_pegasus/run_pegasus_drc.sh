#!/usr/bin/env bash
set -euo pipefail
source /home/viethung_k67/Desktop/uart2/env_cadence.sh
cd "${UART_BASE}/signoff_pegasus"
mkdir -p reports drc_run

GDS_IN="${UART_BASE}/physical_design/outputs/top_spi2apb_uart.gds"
RULE_DECK="${PEGASUS_DRC}/sky130_rev_0.0_2.8.drc.pvl"

cat <<EOF > drc_run/pegasus_drc.ctrl
layout_path "${GDS_IN}";
layout_format gdsii;
layout_primary "top_spi2apb_uart";
results_db -drc "${UART_BASE}/signoff_pegasus/reports/pegasus_drc.db" -ascii;
report_summary -drc "${UART_BASE}/signoff_pegasus/reports/pegasus_drc.sum" -replace;
max_results -drc 1000;
EOF

echo "=== [PEGASUS DRC] Running on ${GDS_IN} ==="
pegasus -drc -dp 8 \
  -run_dir drc_run \
  -log reports/pegasus_drc.log \
  -control drc_run/pegasus_drc.ctrl \
  "${RULE_DECK}"
echo "=== [PEGASUS DRC DONE] Summary: reports/pegasus_drc.sum ==="
