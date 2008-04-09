#!/bin/sh 

# get some common functions
. `dirname "$0"`/functions
. ${_dbc_root}/internal/mysql

test_mockup_retval(){
  local ret errone errtwo
  mockup -r 1 huh
  errone=$mockup_errorfile
  mockup -r 0 huh
  errtwo=$mockup_errorfile
  huh
  ret=$?
	assertFalse "mockup failed" $ret
  [ $ret -eq 0 ] || cat "$errone"
  huh
  ret=$?
	assertTrue "mockup failed" $ret
  [ $ret -eq 0 ] || cat "$errtwo"
}

. /usr/share/shunit2/shunit2
