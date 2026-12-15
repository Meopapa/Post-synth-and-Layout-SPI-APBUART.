#!/usr/bin/env bash
set -euo pipefail
source /home/viethung_k67/Desktop/uart2/env_cadence.sh
cd "${UART_BASE}/signoff_pegasus"
mkdir -p reports integrity_run
cat <<CTRL > integrity_run/integrity.ctrl
layout_path "${UART_BASE}/physical_design/outputs/top_spi2apb_uart.gds";
layout_format gdsii;
layout_primary "top_spi2apb_uart";
results_db -drc "${UART_BASE}/signoff_pegasus/reports/pegasus_integrity.db" -ascii;
report_summary -drc "${UART_BASE}/signoff_pegasus/reports/pegasus_integrity.sum" -replace;
max_results -drc 1000;
CTRL
pegasus -drc -dp 8 -run_dir integrity_run -log reports/pegasus_integrity.log -control integrity_run/integrity.ctrl "${PEGASUS_DRC}/sky130_data_integrity.v002.pvl"
