# =============================================================================
# File: sta/tempus_mmmc.tcl — True Single-Corner-Per-View MMMC for Tempus 23.14
# =============================================================================

create_library_set -name lib_ss -timing {../pdk/lib/sky130_ss_1.62_125_nldm.lib}
create_library_set -name lib_ff -timing {../pdk/lib/sky130_ff_1.98_0_nldm.lib}

create_rc_corner -name rc_rcworst -T 125
create_rc_corner -name rc_cworst  -T 125
create_rc_corner -name rc_rcbest  -T 0
create_rc_corner -name rc_cbest   -T 0

create_delay_corner -name dc_ss_rcworst -library_set lib_ss -rc_corner rc_rcworst
create_delay_corner -name dc_ss_cworst  -library_set lib_ss -rc_corner rc_cworst
create_delay_corner -name dc_ff_rcbest  -library_set lib_ff -rc_corner rc_rcbest
create_delay_corner -name dc_ff_cbest   -library_set lib_ff -rc_corner rc_cbest

create_constraint_mode -name cm_func -sdc_files {../physical_design/outputs/top_spi2apb_uart_layout.sdc}

create_analysis_view -name view_ss_rcworst -constraint_mode cm_func -delay_corner dc_ss_rcworst
create_analysis_view -name view_ss_cworst  -constraint_mode cm_func -delay_corner dc_ss_cworst
create_analysis_view -name view_ff_rcbest  -constraint_mode cm_func -delay_corner dc_ff_rcbest
create_analysis_view -name view_ff_cbest   -constraint_mode cm_func -delay_corner dc_ff_cbest

set_analysis_view \
    -setup {view_ss_rcworst view_ss_cworst} \
    -hold  {view_ff_rcbest  view_ff_cbest}
