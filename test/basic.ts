#!/bin/sh 

oneTimeSetUp(){
	local curdir basedir
	curdir="`pwd`"
	basedir="`dirname $0`"
	# make sure we're called from the test dir, even if we weren't
	if [ "$curdir" != "$basedir" ]; then
		cd "$basedir"
		exec "./`basename $0`"
	fi
	# override the logfile location
	_dbc_logfile="`pwd`/dbc.log"
	mkdir -p ./tmp
	. ../internal/common
}

assertEqualFiles(){
	local msg outfile errfile
	outfile=./tmp/assertEqualFiles.stdout
	errfile=./tmp/assertEqualFiles.stderr
	if [ "$#" -eq 3 ]; then
		msg="$1"
		shift
	else
		msg="Files not equal"
	fi
	diff -u "$1" "$2" > $outfile 2>$errfile
	assertTrue "$msg" "[ $? -eq 0 ]"
	if [ -s "$errfile" ]; then
		cat $errfile
	fi
	if [ -s "$outfile" ]; then
		cat $outfile
	fi
}

setUp(){
	find ./tmp -type f -print0 | xargs --no-run-if-empty -0 rm
	cat /dev/null > $_dbc_logfile
}

test_dbc_logline(){
	local output

	# test echoing one line to user and logfile
	output=`dbc_logline foo 2>&1 >/dev/null`
	assertEquals foo. "$output"
	assertEqualFiles $_dbc_logfile ./data/dbc_logline.simple.txt

	# test that a second line is logged appropriately
	dbc_logline bar >/dev/null 2>&1
	assertEqualFiles $_dbc_logfile ./data/dbc_logline.twolines.txt

	# test that multiple arguments are logged appropriately
	cat /dev/null > $_dbc_logfile
	output=`dbc_logline foo bar 2>&1 >/dev/null`
	assertEquals "foo bar." "$output"
	assertEqualFiles $_dbc_logfile ./data/dbc_logline.twowords.txt

	# assure that quoting and escaping are handled properly
	output=`dbc_logline "\"foobar's\ttab\"" 2>&1 >/dev/null`
	assertEquals "\"foobar's	tab\"." "$output"
}

test_dbc_logpart(){
	# make sure it properly logs partial lines
	dbc_logpart foo >/dev/null 2>&1
	assertEqualFiles $_dbc_logfile ./data/dbc_logpart.noeol.txt

	# ...and that it completes them with the next logline.
	dbc_logline bar >/dev/null 2>&1
	assertEqualFiles $_dbc_logfile ./data/dbc_logline.twowords.txt
}

test_dbc_debug(){
	local olddebug
	if [ "${dbc_debug:-}" ]; then olddebug=$dbc_debug; else olddebug=""; fi

	# make sure it doesn't do anything by default
	dbc_debug=""
	_dbc_debug foo bar >/dev/null 2>&1
	assertEqualFiles $_dbc_logfile /dev/null

	# ...and that it completes them with the next logline.
	dbc_debug=1
	_dbc_debug foo bar >/dev/null 2>&1
	assertEqualFiles $_dbc_logfile ./data/dbc_logline.twowords.txt

	dbc_debug=$olddebug
}

test_dbc_mktemp(){
	local t
	t=`dbc_mktemp`
	assertTrue "file $t nonexistant/nonempty" "[ -f '$t' ] && [ ! -s '$t' ]"
	rm -f "$t"
	t=`dbc_mktemp foo.XXXXXX`
	assertTrue "file $t nonexistant/nonempty" "[ -f '$t' ] && [ ! -s '$t' ]"
	rm -f "$t"
}

. /usr/share/shunit2/shunit2
