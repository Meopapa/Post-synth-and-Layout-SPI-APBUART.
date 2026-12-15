#!/usr/bin/env bash
set -euo pipefail
source /home/viethung_k67/Desktop/uart2/env_cadence.sh
cd "${UART_BASE}/gate_level_simulation"

STAGE="${1:-synth}"   # synth | layout
MODE="${2:-sdf_max}"  # zero_delay | sdf_max | sdf_min

STDCELL="../pdk/verilog/sky130_scl_9T.v"
if [[ "$STAGE" == "synth" ]]; then
    NETLIST="../synthesis/outputs/top_spi2apb_uart_syn.v"
    SDF_MAX="../synthesis/outputs/mapped.sdf"
    SDF_MIN="../synthesis/outputs/mapped.sdf"
    VCD_FILE="gls_synth_${MODE}.vcd"
    LOG_FILE="xrun_gls_synth_${MODE}.log"
elif [[ "$STAGE" == "layout" ]]; then
    NETLIST="../physical_design/outputs/top_spi2apb_uart_layout.v"
    SDF_MAX="../physical_design/outputs/top_spi2apb_uart_layout_ss.sdf"
    SDF_MIN="../physical_design/outputs/top_spi2apb_uart_layout_ff.sdf"
    if [[ "$MODE" == "sdf_max" ]]; then
        VCD_FILE="mapped.vcd"
    else
        VCD_FILE="gls_layout_${MODE}.vcd"
    fi
    LOG_FILE="xrun_gls_layout_${MODE}.log"
else
    echo "Usage: $0 [synth|layout] [zero_delay|sdf_max|sdf_min]"
    exit 1
fi

XRUN_OPTS=(
    -64bit
    -clean
    -sv
    -timescale 1ns/1ps
    -access +rwc
    -top tb_gls
    -define "VCD_FILE=\"${VCD_FILE}\""
    -l "${LOG_FILE}"
)

case "$MODE" in
    zero_delay)
        XRUN_OPTS+=(-nospecify -notimingchecks -define NO_VCD)
        ;;
    sdf_max)
        XRUN_OPTS+=(
            -define USE_SDF
            -define "SDF_FILE=\"${SDF_MAX}\""
            -define 'SDF_MTM="MAXIMUM"'
            -maxdelays
            -sdf_verbose
            -negdelay
        )
        ;;
    sdf_min)
        XRUN_OPTS+=(
            -define USE_SDF
            -define "SDF_FILE=\"${SDF_MIN}\""
            -define 'SDF_MTM="MINIMUM"'
            -mindelays
            -sdf_verbose
            -negdelay
            -define NO_VCD
        )
        ;;
    *)
        echo "Invalid mode: $MODE"
        exit 1
        ;;
esac

echo "=== [GLS] Stage=${STAGE} | Mode=${MODE} | Netlist=${NETLIST} ==="
xrun "${XRUN_OPTS[@]}" "${STDCELL}" "${NETLIST}" ./tb_gls.v </dev/null
echo "=== [GLS DONE] Log=${LOG_FILE} ==="
