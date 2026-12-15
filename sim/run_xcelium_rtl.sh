#!/usr/bin/env bash
set -euo pipefail
source /home/viethung_k67/Desktop/uart2/env_cadence.sh
cd "${UART_BASE}/sim"
mkdir -p reports

echo "=== [1] Xcelium RTL Sim: tb_testplan_full (779 TCs on apb_uart) ==="
rm -rf cov_work_apb xcelium.d
xrun -64bit -clean -sv -timescale 1ns/1ps -access +rwc \
  -coverage all -covoverwrite -covworkdir cov_work_apb -covtest apb_uart_full \
  -f rtl.f ../tb/tb_testplan_full.v \
  -l xrun_testplan_full.log </dev/null

echo "=== [2] Xcelium RTL Sim: tb_spi2apb_uart (top_spi2apb_uart) ==="
rm -rf cov_work_top xcelium.d
xrun -64bit -clean -sv -timescale 1ns/1ps -access +rwc \
  -coverage all -covoverwrite -covworkdir cov_work_top -covtest top_spi2apb_uart \
  ../rtl/baud_rate_gen.v ../rtl/uart_tx.v ../rtl/uart_rx.v \
  ../rtl/apb_uart.v ../rtl/spi2apb.v ../rtl/top_spi2apb_uart.v \
  ../tb/tb_spi2apb_uart.v \
  -l xrun_top_spi2apb_uart.log </dev/null

echo "=== [3] IMC Coverage Report: apb_uart ==="
cat <<'EOF' > imc_apb.cmd
load cov_work_apb/scope/apb_uart_full
report -summary -metrics all -out reports/coverage_apb_uart_summary.rpt
report -detail -metrics block:branch:fsm:toggle -out reports/coverage_apb_uart_detail.rpt
exit
EOF
imc -batch -exec imc_apb.cmd > reports/imc_apb.log 2>&1

echo "=== [4] IMC Coverage Report: top_spi2apb_uart ==="
cat <<'EOF' > imc_top.cmd
load cov_work_top/scope/top_spi2apb_uart
report -summary -metrics all -out reports/coverage_top_summary.rpt
report -detail -metrics block:branch:fsm:toggle -out reports/coverage_top_detail.rpt
exit
EOF
imc -batch -exec imc_top.cmd > reports/imc_top.log 2>&1

echo "=== RTL SIM & IMC COVERAGE DONE ==="
