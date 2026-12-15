#!/usr/bin/env bash
set -euo pipefail
source /home/viethung_k67/Desktop/uart2/env_cadence.sh
cd "${UART_BASE}/lint_cdc"
mkdir -p reports
rm -rf jg_superlint_proj jg_cdc_proj

echo "=== [1] Cadence HAL RTL Lint ==="
hal -64bit -top top_spi2apb_uart \
  ../rtl/baud_rate_gen.v ../rtl/uart_tx.v ../rtl/uart_rx.v \
  ../rtl/apb_uart.v ../rtl/spi2apb.v ../rtl/top_spi2apb_uart.v \
  -logfile reports/hal_lint.log || true

echo "=== [2] JasperGold Superlint ==="
jg -superlint -batch -tcl superlint.tcl -proj jg_superlint_proj \
  > reports/jg_superlint_run.log 2>&1 || true

echo "=== [3] JasperGold CDC ==="
jg -cdc -batch -tcl cdc.tcl -proj jg_cdc_proj \
  > reports/jg_cdc_run.log 2>&1 || true

echo "=== LINT & CDC DONE ==="
