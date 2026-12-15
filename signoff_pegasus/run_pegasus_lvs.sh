#!/usr/bin/env bash
set -euo pipefail
source /home/viethung_k67/Desktop/uart2/env_cadence.sh
cd "${UART_BASE}/signoff_pegasus"
mkdir -p reports lvs_run

GDS_IN="${UART_BASE}/physical_design/outputs/top_spi2apb_uart.gds"
PG_VERILOG="${UART_BASE}/physical_design/outputs/top_spi2apb_uart_layout_pg.v"
STDCELL_CDL="${UART_BASE}/pdk/cdl/sky130_scl_9T.cdl"
RULE_DECK="${PEGASUS_LVS}/sky130.lvs.pvl"

echo "=== [1] Converting Hierarchical Post-Layout PG Verilog -> CDL (matched to sky130_scl_9T.cdl) ==="
python3 - "${PG_VERILOG}" "${STDCELL_CDL}" lvs_run/top_spi2apb_uart.cdl <<'PYEOF'
import re, sys

pg_v, std_cdl, out_cdl = sys.argv[1], sys.argv[2], sys.argv[3]

# 1. Parse .SUBCKT pin orders from sky130_scl_9T.cdl
subckt_pins = {}
stdcells = set()
with open(std_cdl) as f:
    cdl_text = f.read()
for m in re.finditer(r"^\.SUBCKT\s+(\S+)\s+([^\n]+)", cdl_text, re.M):
    cell = m.group(1)
    pins = m.group(2).strip().split()
    subckt_pins[cell] = pins
    stdcells.add(cell)

with open(pg_v) as f:
    v_text = f.read()

# Strip comments
v_text = re.sub(r"/\*.*?\*/", "", v_text, flags=re.S)
v_text = re.sub(r"//.*", "", v_text)

top_ports = [
    *[f"ui_in[{i}]" for i in range(7, -1, -1)],
    *[f"uo_out[{i}]" for i in range(7, -1, -1)],
    *[f"uio_in[{i}]" for i in range(7, -1, -1)],
    *[f"uio_out[{i}]" for i in range(7, -1, -1)],
    *[f"uio_oe[{i}]" for i in range(7, -1, -1)],
    "ena", "clk", "rst_n", "VDD", "VSS"
]

mod_re = re.compile(r"\bmodule\s+(\S+)\s*\((.*?)\)\s*;(.*?)\bendmodule\b", re.S)
inst_re = re.compile(r"\b([A-Za-z_][A-Za-z0-9_]*)\s+(\\?\S+)\s*\((.*?)\)\s*;", re.S)

lines = [cdl_text, ""]
nc_idx = 0
inst_cnt = 0
skipped_fill = 0
mod_cnt = 0

for mm in mod_re.finditer(v_text):
    mname, raw_ports, mbody = mm.group(1), mm.group(2), mm.group(3)
    if mname == "top_spi2apb_uart":
        mports = top_ports
    else:
        mports = [p.strip() for p in raw_ports.split(",") if p.strip()]
    subckt_pins[mname] = mports
    lines.append(f".SUBCKT {mname} " + " ".join(mports))
    mod_cnt += 1

    for im in inst_re.finditer(mbody):
        cell, inst, body = im.group(1), im.group(2), im.group(3)
        if cell in ("module", "input", "output", "inout", "wire", "assign"):
            continue
        if cell.startswith("FILL"):
            skipped_fill += 1
            continue
        if cell not in subckt_pins:
            print(f"WARN: Cell {cell} not in CDL subckts!", file=sys.stderr)
            continue
        is_std = cell in stdcells
        conns = {}
        for cm in re.finditer(r"\.(\w+)\s*\(\s*([^)]*)\s*\)", body):
            p, net = cm.group(1), cm.group(2).strip()
            if is_std:
                if p == "VDD": p = "inh_VDD"
                elif p == "VSS": p = "inh_VSS"
            if net == "1'b0": net = "VSS"
            elif net == "1'b1": net = "VDD"
            conns[p] = net
        ordered_nets = []
        for p in subckt_pins[cell]:
            net = conns.get(p, "")
            if not net:
                if p in ("inh_VDD", "VDD"):
                    net = "VDD"
                elif p in ("inh_VSS", "VSS"):
                    net = "VSS"
                else:
                    nc_idx += 1
                    net = f"NC_{nc_idx}"
            ordered_nets.append(net)
        clean_inst = inst.lstrip("\\")
        lines.append(f"X{clean_inst} " + " ".join(ordered_nets) + f" {cell}")
        inst_cnt += 1

    lines.append(f".ENDS {mname}")
    lines.append("")

with open(out_cdl, "w") as f:
    f.write("\n".join(lines) + "\n")
print(f"CDL generated: {mod_cnt} modules, {inst_cnt} instances, {skipped_fill} filler cells skipped.")
PYEOF

cat <<EOF > lvs_run/pegasus_lvs.ctrl
layout_path "${GDS_IN}";
layout_format gdsii;
layout_primary "top_spi2apb_uart";
schematic_path "${UART_BASE}/signoff_pegasus/lvs_run/top_spi2apb_uart.cdl";
schematic_format cdl;
schematic_primary "top_spi2apb_uart";
lvs_power_name "VDD";
lvs_ground_name "VSS";
lvs_find_shorts yes;
report_summary -lvs "${UART_BASE}/signoff_pegasus/reports/pegasus_lvs.sum" -replace;
lvs_report_file "${UART_BASE}/signoff_pegasus/reports/pegasus_lvs.rep";
EOF

echo "=== [2] Running Pegasus LVS ==="
pegasus -lvs -dp 8 \
  -run_dir lvs_run \
  -log reports/pegasus_lvs.log \
  -control lvs_run/pegasus_lvs.ctrl \
  "${RULE_DECK}"
echo "=== [PEGASUS LVS DONE] ==="
