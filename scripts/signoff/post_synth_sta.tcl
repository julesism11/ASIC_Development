
# =====================================================
# Project : ASIC_Development
# Design  : counter
# Stage   : Post-synthesis STA
# =====================================================

set result_dir /output/results/sky130hd/counter/base
set report_dir /output/reports/sky130hd/counter/base
set platform_dir /OpenROAD-flow-scripts/flow/platforms/sky130hd

file mkdir $report_dir

# 1. Read timing library
read_liberty $platform_dir/lib/sky130_fd_sc_hd__tt_025C_1v80.lib

# 2. Read synthesized database
read_db $result_dir/1_synth.odb

# 3. Read timing constraints
read_sdc /project/constraints/counter.sdc

# 4. Check timing constraints
check_setup -verbose > $report_dir/post_synth_check_setup.rpt

# 5. Generate setup timing report
report_checks \
    -path_delay max \
    -group_path_count 50 \
    -format full_clock_expanded \
    -fields {slew cap fanout net} \
    -digits 3 \
    > $report_dir/post_synth_setup.rpt

# 6. Generate hold timing report
report_checks \
    -path_delay min \
    -group_path_count 50 \
    -format full_clock_expanded \
    -fields {slew cap fanout net} \
    -digits 3 \
    > $report_dir/post_synth_hold.rpt

# 7. Generate timing summary
report_worst_slack -max -digits 3 \
    > $report_dir/post_synth_summary.rpt

report_tns -max -digits 3 \
    >> $report_dir/post_synth_summary.rpt

report_worst_slack -min -digits 3 \
    >> $report_dir/post_synth_summary.rpt

report_tns -min -digits 3 \
    >> $report_dir/post_synth_summary.rpt

# 8. Design rule violations
report_check_types \
    -max_slew \
    -max_capacitance \
    -max_fanout \
    -violators \
    > $report_dir/post_synth_drv.rpt

puts "Post-synthesis STA completed."

exit
