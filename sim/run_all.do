# vsim -c -do run_all.do
do spec_common.do
file mkdir work/spec
set report_file [open work/spec/results.txt w]
set failures 0
if {[catch {spec_compile} problem]} {
    puts "Compilation failed: $problem"
    foreach name $spec_cases {
        puts $report_file "NOT RUN  $name"
        puts "NOT RUN  $name"
    }
    close $report_file
    quit -code 1
}
foreach name $spec_cases {
    lassign [spec_run_case $name] status detail
    set line [format "%-7s  %s" $status $name]
    if {$detail ne ""} {
        append line "  ($detail)"
    }
    puts $line
    puts $report_file $line
    flush $report_file
    if {$status ne "PASS"} {
        incr failures
    }
    catch {quit -sim}
}
close $report_file
quit -code [expr {$failures != 0}]
