# The one rule for a check decided by a time (FR-COMP-047 point 11): what most of three runs say. For a case with one bound that is
# whether the middle time is within it; the least of the three would pass what fails two times in three, and one run says ok by
# chance. Three, for that is the fewest whose middle was within the bound at each place of thirty runs where one run was not
# (`||map` against `map` on all the processors of a machine at work). To be read by a script, which has run the program once.
#   most_of_three HELD RUN ARGS...     HELD says whether the last run held; RUN ARGS makes another.
# A run that is stopped or ends with another status than the first is no matter of time: nothing after it is asked.
most_of_three() {
  most_held=$1; shift
  most_yes=0; most_no=0; most_st=$st
  while :; do
    if "$most_held"; then most_yes=$((most_yes + 1)); else most_no=$((most_no + 1)); fi
    [ "$most_yes" -lt 2 ] || return 0
    [ "$most_no" -lt 2 ] || return 1
    "$@"
    [ "$st" -eq "$most_st" ] || return 1
  done
}
