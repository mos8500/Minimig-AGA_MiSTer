# Lists the worst failing setup paths in every timing corner.
# Run after a compile: quartus_sta -t .github/timing_paths.tcl <project>
set project [lindex $quartus(args) 0]
set file "output_files/failing_paths.txt"
set out [open $file w]
close $out

proc log {msg} {
    set f [open "output_files/failing_paths.txt" a]
    puts $f $msg
    close $f
}

if {[catch {
    project_open $project -revision $project
    create_timing_netlist
    read_sdc
    update_timing_netlist
    foreach cond [get_available_operating_conditions] {
        set_operating_conditions $cond
        update_timing_netlist
        log "== $cond"
        report_timing -setup -npaths 10 -less_than_slack 0.0 -detail summary \
            -file $file -append
    }
    delete_timing_netlist
    project_close
} err]} {
    log "ERROR: $err"
    log $::errorInfo
}
