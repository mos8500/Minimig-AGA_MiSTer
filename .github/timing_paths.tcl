# Lists the worst failing setup/hold paths in every timing corner.
# Run after a compile: quartus_sta -t .github/timing_paths.tcl <project>
set project [lindex $quartus(args) 0]
project_open $project -revision $project
create_timing_netlist
read_sdc
update_timing_netlist

set out [open "output_files/failing_paths.txt" w]
foreach cond [get_available_operating_conditions] {
    set_operating_conditions $cond
    update_timing_netlist
    set cname [get_operating_conditions_info $cond -display_name]
    foreach kind {setup hold} {
        set paths [get_timing_paths -$kind -npaths 15 -nworst 1 -less_than_slack 0.0]
        foreach_in_collection p $paths {
            set slack [get_path_info $p -slack]
            set from  [get_node_info -name [get_path_info $p -from]]
            set to    [get_node_info -name [get_path_info $p -to]]
            set fclk  [get_clock_info -name [get_path_info $p -from_clock]]
            set tclk  [get_clock_info -name [get_path_info $p -to_clock]]
            puts $out [format "%s | %s | %7.3f | %s -> %s | %s -> %s" \
                $cname $kind $slack $fclk $tclk $from $to]
        }
    }
}
close $out
delete_timing_netlist
project_close
