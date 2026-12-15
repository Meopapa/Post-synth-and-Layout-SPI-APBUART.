# Post-Synthesis & Physical Layout Signoff — SPI-to-APB4 UART IP Core (`top_spi2apb_uart`, SKY130)

[![PDK](https://img.shields.io/badge/PDK-SkyWater%20SKY130%209T-blue)](#)
[![Flow](https://img.shields.io/badge/Flow-Cadence%20Full%20RTL--to--GDSII-green)](#)
[![Fmax](https://img.shields.io/badge/Fmax%20(SS%201.62V%2F125C)-222.2%20MHz-brightgreen)](#)
[![Power](https://img.shields.io/badge/VCD%20Power%20(TT%2025MHz)-0.143%20mW-success)](#)
[![LVS](https://img.shields.io/badge/Pegasus%20LVS-MATCH%20100%25-brightgreen)](#)
[![DRC](https://img.shields.io/badge/Top--Level%20DRC%20%26%20Density-0%20Violations-brightgreen)](#)

Kho lưu trữ này chứa trọn bộ kịch bản (scripts), kết quả tổng hợp logic, triển khai vật lý (Place & Route), xác minh Signoff chuẩn công nghiệp và bộ sản phẩm bàn giao Hard IP Macro (**GDSII, LEF Abstract, ETM `.lib`, Netlist, DEF, SDC, 4-Corner IQuantus SPEF, SS/FF SDF**) cho lõi IP **`top_spi2apb_uart`** trên công nghệ **SkyWater 130 nm (`sky130_scl_9T_0.0.3` + `sky130_release_0.0.9`)**.

---

## 1. Tổng Quan Thiết Kế & Kiến Trúc

- **Top Module:** `top_spi2apb_uart` (6 file Verilog-2001 trong `rtl/`):
  - `spi2apb.v`: Giao diện SPI Slave chuyển đổi giao thức sang bus APB4 nội bộ (hỗ trợ kiểm tra địa chỉ, báo lỗi `cmd_err`/`pslverr`).
  - `apb_uart.v`: Khối điều khiển thanh ghi APB4 (`TXDATA`, `RXDATA`, `STAT`, `CTRL`, `BAUD`, `IER`) tích hợp đầy đủ bộ phát/thu UART.
  - `baud_rate_gen.v`: Bộ tạo xung nhịp baud phân số chính xác (integer + fractional divider).
  - `uart_tx.v` & `uart_rx.v`: Bộ truyền/nhận UART hỗ trợ cấu hình số bit dữ liệu, parity, stop bit và điều khiển luồng phần cứng CTS/RTS.
- **Chế độ triển khai:** **Hard IP Macro (Phương án 5A)**, **Non-DFT** (tối ưu hiệu năng/diện tích/công suất thuần chức năng, giao diện 43 chân tín hiệu chuẩn Tiny Tapeout / Caravel + 2 lưới nguồn `VDD`/`VSS`).
- **Tối ưu đồng thời PPA (PPA-Max Champion):**
  - Chèn **Discrete Clock Gating (`23× TLATX1 + CLKAND2X2`)** đạt tỷ lệ **87,91% Flip-Flop được gate xung nhịp (`189 / 215` FF)** mà không cần cell `ICGX1` (bị thiếu trong `sky130_scl_9T.gds`).
  - Tái cấu trúc đường găng `baud_rate_gen` ở mức `3,8 ns` trong Genus, đóng sạch timing sau layout ở **`4,5 ns` (`222,2 MHz` @ SS `1,62 V / 125°C`)** với mật độ lõi **`86,08%`**.
  - Đổ **Dummy Metal Fill (`met1–met4` trên datatype foundry `99`)** xóa sạch 100% cảnh báo mật độ kim loại `m1.pd.1`–`m4.pd.1` trong Pegasus DRC.

---

## 2. Sơ Đồ Quy Trình RTL-to-GDSII (Cadence Full Signoff Flow)

```mermaid
flowchart TD
    A["RTL Verilog (6 files)\nrtl/top_spi2apb_uart.v"] --> B["1. RTL Lint & CDC Formal\nJasperGold Superlint & CDC + HAL\n0 Error / 0 Warning"]
    B --> C["2. RTL Sim & Coverage\nXcelium 24.09 + IMC 23.09\n14/14 PASS | 100% FSM"]
    C --> D["3. PPA-Max Synthesis\nGenus 21.19 (t_3.8)\n87.9% Discrete Clock Gating"]
    D --> E["4. Equivalence Check Moc 1\nConformal LEC 24.1\n100% Equivalent (239/239)"]
    D --> F["5. High-Density LP PnR\nInnovus 21.19 (-stylus)\nUtil 86.08% | 0 DRC/Conn/Ant"]
    F --> G["6. Dummy Metal Fill (met1..4)\n+ PG Vias Check + LEF Abstract\n0 DRC / 0 PG-Via"]
    G --> H["7. Signoff RC Extraction\nIntegrated Quantus (IQuantus High)\n4-Corner Coupled SPEF (346 KB)"]
    H --> I["8. SI-Aware MMMC STA + Noise + ETM\nTempus 23.14 (4 RC Corners)\n222.2 MHz | 0 SI Noise | SS/FF .lib"]
    H --> J["9. Post-Layout GLS + VCD\nXcelium 24.09 (SS MAX & FF MIN)\n14/14 PASS + mapped.vcd"]
    J --> K["10. 3-Corner Power & Rail Signoff\nVoltus 23.14 Static/Dynamic IR & RLRP\n0.143 mW | Static 40.7uV | Dyn 2.48mV"]
    G --> L["11. Equivalence Check Moc 3\nConformal LEC 24.1\n100% Equivalent"]
    G --> M["12. Physical Signoff (Pegasus 24.11)\nLVS MATCH (11,956/11,956 FET)\n0 Top-Level DRC & 0 m1..m4.pd.1\nData Integrity PASS"]
```

---

## 3. So Sánh Hiệu Quả Tối Ưu PPA (Baseline 25 MHz vs PPA-Max Champion)

Bản Baseline gốc được lưu nguyên vẹn tại `baseline_25mhz/` để đối chứng trực tiếp với bản tối ưu cuối cùng trong `uart2`:

| Chỉ số Signoff | Baseline (25 MHz) | **PPA-Max (`uart2`, có Metal Fill & IQuantus)** | Cải thiện |
|---|---:|---:|---:|
| **$F_{\max}$ Signoff (Tempus 23.14 SI, SS `1,62 V / 125°C`, 4 góc RC)** | `142,7 MHz` (`7,007 ns`) | **`222,2 MHz`** (`4,500 ns`, `WNS = +0,000 ns`) | **🚀 `+55,7%` nhanh hơn** |
| **Hold / CG-Hold / Async Removal (Tempus SI, FF `1,98 V / 0°C`)** | `+0,051 ns` (`0` vi phạm) | **`+0,513 ns`** (`0` vi phạm) | **✅ Biên an toàn `10×`** |
| **Công suất VCD @ 25 MHz — TT (`1,80 V / 25°C`)** | `0,2958 mW` | **`0,1432 mW`** (`87,91%` FF Clock-Gated) | **⚡ `-51,6%` (`2,07×` tiết kiệm)** |
| **Công suất VCD @ 25 MHz — SS (`1,62 V / 125°C`)** | `0,2202 mW` | **`0,1161 mW`** | **⚡ `-47,3%`** |
| **Công suất VCD @ 25 MHz — FF (`1,98 V / 0°C`)** | `0,3642 mW` | **`0,1769 mW`** | **⚡ `-51,4%`** |
| **Năng lượng mỗi chu kỳ ($E_{\text{cycle}}$ @ TT)** | `11,83 pJ/cycle` | **`5,73 pJ/cycle`** | **⚡ `-51,6%`** |
| **Diện tích Chip (`Chip Area` / `Core` / `Util`)** | `27.728,7 µm²` (`74,26%`) | **`23.177,8 µm²`** (`20.460,9 µm²`, **`86,08%`**) | **📦 `-16,4%` nhỏ hơn** |
| **Số Transistor (Pegasus LVS)** | `12.510` FET | **`11.956` FET** (`-554` transistor) | **📦 `-4,4%`** |
| **Voltus 23.14 Static IR-Drop (VSS / Total I)** | `65,72 µV` / `136 µA` | **`40,68 µV`** / **`71,7 µA`** | **🔋 `-38,1%` sụt áp tĩnh** |
| **Voltus 23.14 Dynamic IR-Drop (VDD / VSS @ 25 MHz)** | `~3,0 mV` / `4,166 mV` | **`~2,0 mV`** (`1,618 V`) / **`2,484 mV`** | **🔋 `-40,4%` sụt áp động** |
| **Pegasus DRC Mật độ kim loại (`m1..m4.pd.1`)** | `3` cảnh báo (`m2..m4.pd.1`) | **`0` vi phạm** *(sau Dummy Metal Fill)* | **✅ Sạch 100%** |
| **🏆 Tích PPA: $\text{FoM}_{\text{PPA}} = \frac{F_{\max}}{P_{25\text{MHz}} \times A_{\text{chip}}}$** | **`17.397`** | **`66.947 MHz / (mW·mm²)`** | **🏆 GẤP `3,85×` (`+285%`)** |
| **🏆 Hiệu suất Năng lượng–Diện tích: $\frac{1}{E_{\text{cycle}} \times A_{\text{chip}}}$** | **`3.048`** | **`7.532 / (nJ·mm²)`** | **🏆 GẤP `2,47×` (`+147%`)** |

---

## 4. Bảng Chứng Nhận Kết Quả Signoff Cuối Cùng

| STT | Chốt Signoff | Công cụ Cadence | Kết quả chứng nhận |
|---:|---|---|---|
| 1 | RTL Lint & CDC Formal | JasperGold 2025.03 + HAL 24.09 | ✅ **0 Error / 0 Warning / 0 Info** (260/260 FF reset sạch, 0 latch); **1 clock domain (`clk`), 0 vi phạm CDC** |
| 2 | Mô phỏng RTL & Độ phủ Code | Xcelium 24.09 + IMC 23.09 | ✅ `tb_spi2apb_uart`: **14/14 PASS (0 ERRORS)**; Block `92,16–100%`, FSM **`100%`** |
| 3 | Tổng hợp Logic (Non-DFT) | Genus 21.19 (`t_3.8`) | ✅ `1.119` cell (`16.284,7 µm²`), **`87,91%` Clock-Gated** (`23× TLATX1 + CLKAND2X2`), **0** cell lỗi PDK |
| 4 | Equivalence Checking (Mốc 1 & 3) | Conformal LEC 24.1 | ✅ **100% Equivalent** (`239/239`, Flatten + Hierarchical, **0 Aborted**, **0 Non-equivalent**) |
| 5 | PnR + Dummy Metal Fill + PG Vias | Innovus 21.19 `-stylus` | ✅ **0 DRC / 0 Connectivity / 0 Process Antenna / 0 Power Grid Via** (`met1–met4` fill datatype `99`) |
| 6 | Signoff RC Extraction | Integrated Quantus (IQuantus High) | ✅ 4-Corner Coupled SPEF (`346 KB`/góc, xét hiệu ứng floating metal fill) |
| 7 | SI-Aware MMMC STA & Crosstalk Noise | Tempus 23.14 (4 góc RC, OCV+CPPR) | ✅ **0 vi phạm** @ **`222,2 MHz`**: Setup **`+0,000 ns`** (`ss_rcworst`/`ss_cworst`), Hold/Removal/CG-Hold **`+0,513 ns`** (`ff_rcbest`/`ff_cbest`), **0 DRV**, **0 SI Glitch/Noise violators** |
| 8 | Post-Layout GLS | Xcelium 24.09 (IQuantus SDF) | ✅ SDF MAX (SS): **14/14 PASS (0 ERRORS)**; SDF MIN (FF): **14/14 PASS (0 ERRORS)** |
| 9 | Power & IR-Drop / RLRP | Standalone Voltus 23.14 | ✅ VCD Power `0,116 / 0,143 / 0,177 mW` (SS/TT/FF); Static VSS **`40,68 µV`** (`0,0025%`, ngưỡng 5% = 81 mV); Dynamic VSS **`2,484 mV`** (`0,153%`, ngưỡng 10% = 162 mV); RLRP `3,57–12,78 Ω` — **0 vi phạm** |
| 10 | GDSII Data Integrity | Pegasus 24.11 (`sky130_data_integrity.v002.pvl`) | ✅ **PASS (`0` lỗi off-grid / góc nhọn / polygon / layer bất hợp lệ)** |
| 11 | Full-Chip & Top-Level DRC | Pegasus 24.11 (`sky130_rev_0.0_2.8.drc.pvl`) | ✅ **0 `missing_reference`**, **0 lỗi `m1..m4.pd.1`**, **0 lỗi trên toàn bộ `met2–met5` và `via1–via4`** *(các cờ còn lại nằm hoàn toàn bên trong hình học stdcell gốc của `sky130_scl_9T.gds` bản `0.0.3`)* |
| 12 | Full-Chip LVS (sau Metal Fill) | Pegasus 24.11 (`sky130.lvs.pvl`) | ✅ **`MATCH` 100%** (`11.956 / 11.956` transistor, `6.220 / 6.220` net, `45 / 45` pin, **0 short**, **0 open**) |

### Bản Đồ Nhiệt Lưới Nguồn & Sụt Áp (Voltus 23.14)

| Lưới nguồn PDN (`VDD`) | Sụt áp tĩnh `VSS` (`max 40,68 µV`) | Sụt áp động `VSS` (`max 2,48 mV`) |
|:---:|:---:|:---:|
| ![PDN Grid VDD](physical_design/reports/heatmaps/pdn_grid_vdd.gif) | ![Static VSS IR Drop](physical_design/reports/heatmaps/static_vss_ir.gif) | ![Dynamic VSS IR Drop](physical_design/reports/heatmaps/dynamic_vss_ir.gif) |

---

## 5. Phát Hiện & Xử Lý Lỗi PDK SKY130 (`sky130_scl_9T_0.0.3`)

Trong quá trình kiểm toán toàn bộ **116 standard cells** của thư viện `sky130_scl_9T_0.0.3`, quy trình đã phát hiện và xử lý triệt để 5 cell lỗi gốc trong file GDSII của PDK:
1. **Thiếu hình học trong `sky130_scl_9T.gds` (`IMPOGDS-217`):** `ICGX1`, `XNOR2X1` → Cấm sử dụng trong Genus & Innovus; thay thế clock-gating bằng cặp cell sạch `TLATX1 + CLKAND2X2` (đã qua unit LVS `MATCH`).
2. **Lệch gốc tọa độ `Y = -0,195 µm` giữa `sky130_scl_9T.lef` và `sky130_scl_9T.gds`:** `DFFSX1`, `NOR4X2`, `TBUFX8` → Cấm sử dụng để triệt tiêu hoàn toàn lỗi open/short khi chạy Pegasus LVS.
3. **Ánh xạ `streamOut.map`:** Loại bỏ `LEFPIN` và `NAME metX/NET`, đồng thời ánh xạ `met1..4 FILL → datatype 99` để đồng thời pass **Pegasus LVS `MATCH` (`45:45` pin)** và **Pegasus DRC `0` lỗi mật độ `m1..m4.pd.1`**.

---

## 6. Cấu Trúc Thư Mục & Danh Mục Sản Phẩm Bàn Giao (Deliverables)

```text
uart2/
├── rtl/                                # 6 file RTL gốc (top_spi2apb_uart, spi2apb, apb_uart, uart_tx, uart_rx, baud_rate_gen)
├── tb/ & sim/                          # Testbench RTL & bộ kiểm thử chức năng (tb_spi2apb_uart.v, tb_testplan_full.v)
├── constraints/constraints_top.sdc     # Ràng buộc thời gian signoff 222.2 MHz (4.5 ns)
├── env_cadence.sh                      # Thiết lập môi trường & PATH cho toàn bộ bộ công cụ Cadence
├── lint_cdc/                           # Kịch bản & báo cáo JasperGold Superlint, CDC & HAL
├── synthesis/                          # Kịch bản Genus 21.19, netlist tổng hợp & báo cáo QoR/Clock Gating
├── equivalence_checking/               # Kịch bản & báo cáo Conformal LEC Mốc 1 & Mốc 3
├── gate_level_simulation/              # Testbench GLS (tb_gls.v), run_gls.sh & log SS MAX / FF MIN
├── sta/                                # Kịch bản & báo cáo Tempus 23.14 MMMC STA + SI Crosstalk Noise
├── physical_design/
│   ├── outputs/                        # BỘ SẢN PHẨM BÀN GIAO HARD IP MACRO:
│   │   ├── top_spi2apb_uart.gds        #   - Final Merged GDSII (2.2 MB, có Dummy Metal Fill datatype 99)
│   │   ├── top_spi2apb_uart.lef        #   - Hard IP Macro Physical Abstract (LEF)
│   │   ├── top_spi2apb_uart_{ss,ff}.lib#   - Extracted Timing Models (ETM Liberty)
│   │   ├── top_spi2apb_uart_layout.v   #   - Post-Layout Logic Netlist
│   │   ├── top_spi2apb_uart_layout_pg.v#   - Post-Layout Power/Ground Netlist
│   │   ├── top_spi2apb_uart_layout.def #   - Routed DEF (kèm metal fill)
│   │   ├── top_spi2apb_uart_layout.sdc #   - Post-Layout SDC
│   │   ├── top_spi2apb_uart_*.spef.gz  #   - 4-Corner IQuantus Coupled SPEF (rcworst/cworst/rcbest/cbest)
│   │   └── top_spi2apb_uart_layout_*.sdf#  - Signoff SDF (SS MAX & FF MIN)
│   └── reports/                        # Báo cáo Innovus DRC/Conn/Ant/PG-Via, Power 3 góc, Voltus IR-Drop & heatmaps/
├── signoff_pegasus/                    # Kịch bản & báo cáo Pegasus 24.11 LVS, DRC & Data Integrity
└── baseline_25mhz/                     # Dữ liệu đối chứng bản Baseline 25 MHz (trước tối ưu PPA)
```

---

## 7. Hướng Dẫn Tái Lập Quy Trình Trên Server Cadence

### Bước 0 — Khôi phục thư mục `pdk/` từ `/PDK/` trên server
Do `pdk/` (`45 MB`) được loại trừ khỏi Git theo chuẩn `.gitignore`, hãy chạy lệnh sau một lần sau khi clone về server Cadence:

```bash
source env_cadence.sh
mkdir -p pdk/{lib,lef,verilog,gds,cdl,pgv,qrc,map,pegasus}
cp /PDK/sky130_scl_9T_0.0.3/lib/*.lib                pdk/lib/
cp /PDK/sky130_scl_9T_0.0.3/lef/*.{tlef,lef}         pdk/lef/
cp /PDK/sky130_scl_9T_0.0.3/verilog/*.v              pdk/verilog/
cp /PDK/sky130_scl_9T_0.0.3/gds/*.gds                pdk/gds/
cp /PDK/sky130_scl_9T_0.0.3/cdl/*.cdl                pdk/cdl/
cp -a /PDK/sky130_scl_9T_0.0.3/pgv/*                 pdk/pgv/
cp /PDK/sky130_release_0.0.9/quantus/extraction/typical/qrcTechFile pdk/qrc/
cp -a /PDK/sky130_release_0.0.9/Sky130_DRC           pdk/pegasus/
cp -a /PDK/sky130_release_0.0.9/Sky130_LVS           pdk/pegasus/
```

### Các lệnh chạy kiểm tra Signoff chính

```bash
source env_cadence.sh

# 1. RTL Lint & CDC (JasperGold + HAL)
bash lint_cdc/run_lint_cdc.sh

# 2. Tempus 23.14 SI-Aware MMMC STA + Crosstalk Noise + ETM .lib
(cd sta && tempus -no_gui -batch -files tempus_sta.tcl)

# 3. Post-Layout GLS (SS MAX + FF MIN)
bash gate_level_simulation/run_gls.sh layout sdf_max
bash gate_level_simulation/run_gls.sh layout sdf_min

# 4. Standalone Voltus 23.14 Static & Dynamic IR-Drop / RLRP
(cd physical_design && /Cadence/SSV231/bin/voltus -stylus -no_gui -batch -files voltus_signoff.tcl)

# 5. Pegasus 24.11 GDSII Data Integrity, Full-Chip DRC & LVS
bash signoff_pegasus/run_pegasus_data_integrity.sh
bash signoff_pegasus/run_pegasus_drc.sh
bash signoff_pegasus/run_pegasus_lvs.sh
```
