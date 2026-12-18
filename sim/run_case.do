# From the ModelSim GUI: do run_case.do forwarding
do spec_common.do
set name all_instructions
if {[info exists 1]} {
    set name $1
}
if {$name ni $spec_cases} {
    error "Unknown test $name. Available tests: $spec_cases"
}
catch {quit -sim}
spec_compile
lassign [spec_run_case $name] status detail
puts "$status  $name  $detail"
if {$status ne "PASS"} {
    error "$status $name"
}
