#!/bin/sh 

dbc_dbname="testdbname"
dbc_dbadmin="testadmin"
dbc_dbadmpass="testadmpass"
dbc_dbserver="testserver"
dbc_dbport="testport"

# get some common functions
. `dirname "$0"`/functions
. ${_dbc_root}/internal/mysql

test_generate_mycnf(){
	local cnf DIFF

	DIFF='diff -b -u -I "^# generated on"'

	cnf=`_dbc_generate_mycnf`
	assertTrue "_dbc_generate_mycnf returned error" $?
	assertFilesEqual ./data/generate_mycnf.txt "$cnf"
	rm -f "$cnf"
}

test_mysql_check_connect(){
	_dbc_mysql_check_connect
	assertTrue "mysql_check_connect failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/mysql_check_connect.txt "$mockup_cmdline"
	assertFileEmpty "unexpected input to mysql_check_connect" "$mockup_inlog"
}

test_dbc_mysql_exec_file(){
	local _dbc_nodb sql

	sql=`mktemp -t`

	# basic test
	dbc_mysql_exec_file "$sql" >/dev/null
	assertTrue "dbc_mysql_exec_file (withdb) failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/dbc_mysql_exec_file.withdb.txt "$mockup_cmdline"

	# test with non-existing sqlfile
	dbc_mysql_exec_file "does not exist.sql" >/dev/null
	assertFalse "dbc_mysql_exec_file (withdb) should have failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/dbc_mysql_exec_file.withdb.txt "$mockup_cmdline"

	# same as before, but with _dbc_nodb set
	_dbc_nodb=yes
	dbc_mysql_exec_file "$sql" >/dev/null 
	assertTrue "dbc_mysql_exec_file (nodb) failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/dbc_mysql_exec_file.nodb.txt "$mockup_cmdline"

	dbc_mysql_exec_file "does not exist.sql" >/dev/null
	assertFalse "dbc_mysql_exec_file (nodb) should have failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/dbc_mysql_exec_file.nodb.txt "$mockup_cmdline"

	rm -f "$sql"
}

test_mysql_exec_command(){
	dbc_mysql_exec_command "select * from foo where bar = 1"
	assertTrue "dbc_mysql_exec_command failed" $?
	assertFilesEqual ./data/mysql_exec_command.sql.txt "$mockup_inlog"
}

test_dbc_mysql_check_database(){
	local mockup_stdout
	export mockup_stdout=./data/dbc_mysql_check_database.exists.stdout.txt

	_dbc_mysql_check_database "$dbc_dbname"
	assertTrue "_dbc_mysql_check_database failed to find db" $?

	mockup_stdout=./data/dbc_mysql_check_database.missing.stdout.txt
	_dbc_mysql_check_database "$dbc_dbname"
	assertFalse "_dbc_mysql_check_database shouldn't have found db" $?
}

. /usr/share/shunit2/shunit2
