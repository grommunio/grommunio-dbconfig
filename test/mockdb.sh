#!/bin/sh 

dbc_dbname="testdbname"
dbc_dbuser="testdbuser"
dbc_dbadmin="testadmin"
dbc_dbpass="testdbpass"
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
	_dbc_mysql_check_connect </dev/null
	assertTrue "mysql_check_connect failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/mysql_check_connect.txt "$mockup_cmdline"
	assertFileEmpty "unexpected input to mysql_check_connect" "$mockup_inlog"
}

test_dbc_mysql_exec_file(){
	local _dbc_nodb sql

	sql=`mktemp -t`

	log_tc "expected behaviour for existing file"
	dbc_mysql_exec_file "$sql" >/dev/null
	assertTrue "dbc_mysql_exec_file (withdb) failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/dbc_mysql_exec_file.withdb.txt "$mockup_cmdline"

	log_tc "expected behaviour for missing file"
	dbc_mysql_exec_file "does not exist.sql" >/dev/null
	assertFalse "dbc_mysql_exec_file (withdb) should have failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/dbc_mysql_exec_file.withdb.txt "$mockup_cmdline"

	# same as before, but with _dbc_nodb set
	_dbc_nodb=yes
	log_tc "expected behaviour for existing file, no database"
	dbc_mysql_exec_file "$sql" >/dev/null 
	assertTrue "dbc_mysql_exec_file (nodb) failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/dbc_mysql_exec_file.nodb.txt "$mockup_cmdline"

	log_tc "expected behaviour for missing file, no database"
	dbc_mysql_exec_file "does not exist.sql" >/dev/null
	assertFalse "dbc_mysql_exec_file (nodb) should have failed" $?
	subst_tmpfile dbconfig-common_my.cnf.XXXXXX "$mockup_cmdline"
	assertFilesEqual ./data/dbc_mysql_exec_file.nodb.txt "$mockup_cmdline"

	rm -f "$sql"
}

test_mysql_exec_command(){
	local mockup_stdin
	export mockup_stdin=/dev/stdin
	dbc_mysql_exec_command "select * from foo where bar = 1"
	assertTrue "dbc_mysql_exec_command failed" $?
	assertFilesEqual ./data/mysql_exec_command.sql.txt "$mockup_inlog"
}

test_dbc_mysql_check_database(){
	local mockup_stdout
	export mockup_stdout=./data/dbc_mysql_check_database.exists.stdout.txt

	log_tc "database exists"
	_dbc_mysql_check_database "$dbc_dbname"
	assertTrue "_dbc_mysql_check_database failed to find db" $?

	log_tc "database does not exist"
	mockup_stdout=./data/dbc_mysql_check_database.missing.stdout.txt
	_dbc_mysql_check_database "$dbc_dbname"
	assertFalse "_dbc_mysql_check_database shouldn't have found db" $?
}

test_dbc_mysql_check_user(){
	local mockup_stdout dbc_dballow
	export mockup_stdout

	# check the standard case, existing user, with grant, localhost
	mockup_stdout=./data/dbc_mysql_check_user.localhost.exists.stdout.txt
	dbc_mysql_check_user
	assertTrue "dbc_mysql_check_user failed to find user" $?

	# case 2: user does not exist at all
	mockup_stdout=/dev/null
	dbc_mysql_check_user
	assertFalse "dbc_mysql_check_user shouldn't have found user" $?

	# case 3: user exists, does not have grant
	mockup_stdout=./data/dbc_mysql_check_user.localhost.nogrant.stdout.txt
	dbc_mysql_check_user
	assertFalse "dbc_mysql_check_user shouldn't have found grant" $?

	# case 4: same as case 2 but at remote host
	dbc_dballow="host2"
	mockup_stdout=./data/dbc_mysql_check_user.remote.exists.stdout.txt
	dbc_mysql_check_user
	assertTrue "dbc_mysql_check_user failed to find user on remote" $?
}

test_dbc_mysql_createdb(){
	local mockup_stdout_1 mockup_stdout_3 mockup_returncode_2 mockup_parallel 
	local output
	export mockup_parallel=1
	export mockup_stdout_1 mockup_stdout_3 mockup_returncode_2

	log_tc "database already exists"
	mockup_stdout_1=./data/dbc_mysql_check_database.exists.stdout.txt
	output=`dbc_mysql_createdb 2>&1`
	assertTrue "dbc_mysql_createdb failed" $?
	assertEquals "creating database testdbname: already exists." "$output"

	log_tc "database does not exist, creation successful"
	purge_tmp
	mockup_stdout_1=./data/dbc_mysql_check_database.missing.stdout.txt
	mockup_stdout_3=./data/dbc_mysql_check_database.exists.stdout.txt
	output=`dbc_mysql_createdb 2>&1`
	assertTrue "dbc_mysql_createdb failed" $?
	assertFilesEqual "./data/dbc_mysql_createdb.verifyok.txt" "$_dbc_logfile"

	log_tc "database does not exist, creation failed"
	purge_tmp
	mockup_stdout_1=./data/dbc_mysql_check_database.missing.stdout.txt
	mockup_returncode_2=1
	output=`dbc_mysql_createdb 2>&1`
	assertFalse "dbc_mysql_createdb should have failed" $?
	assertEquals "creating database testdbname: failed." "$output"

	log_tc "database does not exist, creation ok, verify failed"
	purge_tmp
	mockup_returncode_2=0
	mockup_stdout_1=./data/dbc_mysql_check_database.missing.stdout.txt
	mockup_stdout_3=./data/dbc_mysql_check_database.missing.stdout.txt
	output=`dbc_mysql_createdb 2>&1`
	assertFalse "dbc_mysql_createdb should have failed" $?
	assertFilesEqual "./data/dbc_mysql_createdb.verifyfail.txt" "$_dbc_logfile"
}

test_dbc_mysql_dropdb(){
	local mockup_stdout_1 mockup_stdout_3 mockup_returncode_2 mockup_parallel 
	local output
	export mockup_parallel=1
	export mockup_stdout_1 mockup_stdout_3 mockup_returncode_2

	log_tc "database does not exist"
	mockup_stdout_1=./data/dbc_mysql_check_database.missing.stdout.txt
	output=`dbc_mysql_dropdb 2>&1`
	assertTrue "dbc_mysql_dropdb failed" $?
	assertEquals "dropping database testdbname: database does not exist." "$output"

	log_tc "database exists, drop successful"
	purge_tmp
	mockup_stdout_1=./data/dbc_mysql_check_database.exists.stdout.txt
	mockup_stdout_3=./data/dbc_mysql_check_database.missing.stdout.txt
	output=`dbc_mysql_dropdb 2>&1`
	assertTrue "dbc_mysql_dropdb failed" $?
	assertFilesEqual "./data/dbc_mysql_dropdb.verifyok.txt" "$_dbc_logfile"

	log_tc "database exists, drop failed"
	purge_tmp
	mockup_stdout_1=./data/dbc_mysql_check_database.exists.stdout.txt
	mockup_stdout_3=./data/dbc_mysql_check_database.missing.stdout.txt
	mockup_returncode_2=1
	output=`dbc_mysql_dropdb 2>&1`
	assertFalse "dbc_mysql_dropdb should have failed" $?
	assertEquals "dropping database testdbname: failed." "$output"
	mockup_returncode_2=0

	log_tc "database exists, drop ok, verify failed"
	purge_tmp
	mockup_stdout_1=./data/dbc_mysql_check_database.exists.stdout.txt
	mockup_stdout_3=./data/dbc_mysql_check_database.exists.stdout.txt
	rm -f "$_dbc_logfile"
	output=`dbc_mysql_dropdb 2>&1`
	assertFalse "dbc_mysql_dropdb should have failed" $?
	assertFilesEqual "./data/dbc_mysql_dropdb.verifyfailed.txt" "$_dbc_logfile"
}

test_dbc_mysql_createuser(){
	local mockup_stdout_1 mockup_stdout_3 mockup_stdin_2 mockup_parallel output
	local dbc_dballow dbc_dbserver mockup_returncode_2
	export mockup_parallel=1
	export mockup_stdout_1 mockup_stdout_3 mockup_stdin_2 mockup_returncode_2

	# what's being checked, roughly:
	# connecting with no hostname
	# 	user exists
	#   user does not exist
	#	  grant input
	#     creation succeeds
	#       verify succeeds
	#         log message
	#       verify fails
	#         log message
	#     creation fails
	# 	    log message
	# connecting with hostname
	# 	user exists
	#   user does not exist
	#	  grant input
	#     creation succeeds
	#       verify succeeds
	#         log message
	#       verify fails
	#         log message
	#     creation fails
	# 	    log message


	log_tc "local host, user exists"
	mockup_stdout_1="./data/dbc_mysql_check_user.localhost.exists.stdout.txt"
	output=`dbc_mysql_createuser 2>&1`
	assertTrue "dbc_mysql_createuser failed" $?
	assertEquals "granting access to database testdbname for testdbuser@localhost: already exists." "$output"

	log_tc "local host, user does not exist, creation success, verify ok"
	purge_tmp
	mockup_stdout_1="./data/dbc_mysql_check_user.localhost.missing.stdout.txt"
	mockup_stdin_2="/dev/stdin"
	mockup_stdout_3="./data/dbc_mysql_check_user.localhost.exists.stdout.txt"
	output=`dbc_mysql_createuser 2>&1`
	assertTrue "dbc_mysql_createuser failed" $?
	assertFilesEqual "./data/dbc_mysql_createuser.nohost.sql.txt" "${mockup_inlog}.2"
	assertFilesEqual "data/dbc_mysql_createuser.nohost.log.verifyok.txt" "$_dbc_logfile"
	mockup_stdin_2=

	log_tc "local host, user does not exist, creation success, verify fails"
	purge_tmp
	mockup_stdout_1="./data/dbc_mysql_checkuser.localhost.nogrant.stdout.txt"
	mockup_stdout_3="./data/dbc_mysql_checkuser.localhost.nogrant.stdout.txt"
	output=`dbc_mysql_createuser 2>&1`
	assertFalse "dbc_mysql_createuser should have failed" $?
	assertFilesEqual "data/dbc_mysql_createuser.nohost.log.verifyfail.txt" "$_dbc_logfile"

	log_tc "local host, user does not exist, creation fails"
	purge_tmp
	mockup_stdout_1="./data/dbc_mysql_check_user.localhost.nogrant.stdout.txt"
	mockup_returncode_2=1
	output=`dbc_mysql_createuser 2>&1`
	assertFalse "dbc_mysql_createuser should have failed" $?
	assertEquals "granting access to database testdbname for testdbuser@localhost: failed." "$output"
	mockup_returncode_2=

	log_tc "remote host, user exists"
 	export dbc_dballow="host2"
	purge_tmp
	mockup_stdout_1="./data/dbc_mysql_check_user.remote.exists.stdout.txt"
	output=`dbc_mysql_createuser 2>&1`
	assertTrue "dbc_mysql_createuser failed" $?
	assertEquals "granting access to database testdbname for testdbuser@host2: already exists." "$output"

	log_tc "remote host, user does not exist, creation success, verify ok"
	purge_tmp
	mockup_stdout_1="./data/dbc_mysql_check_user.remote.nogrant.stdout.txt"
	mockup_stdin_2="/dev/stdin"
	mockup_stdout_3="./data/dbc_mysql_check_user.remote.exists.stdout.txt"
	output=`dbc_mysql_createuser 2>&1`
	assertTrue "dbc_mysql_createuser failed" $?
	assertFilesEqual "./data/dbc_mysql_createuser.remote.sql.txt" "${mockup_inlog}.2"
	assertFilesEqual "./data/dbc_mysql_createuser.remote.log.verifyok.txt" "$_dbc_logfile"
	mockup_stdin_2=

	log_tc "remote host, user does not exist, creation success, verify fails"
	purge_tmp
	mockup_stdout_1="./data/dbc_mysql_check_user.remote.nogrant.stdout.txt"
	mockup_stdout_3="./data/dbc_mysql_check_user.remote.nogrant.stdout.txt"
	output=`dbc_mysql_createuser 2>&1`
	assertFalse "dbc_mysql_createuser should have failed" $?
	assertFilesEqual "data/dbc_mysql_createuser.remote.log.verifyfail.txt" "$_dbc_logfile"

	log_tc "remote host, user does not exist, creation fails"
	purge_tmp
	mockup_stdout_1="./data/dbc_mysql_check_user.remote.nogrant.stdout.txt"
	mockup_returncode_2=1
	output=`dbc_mysql_createuser 2>&1`
	assertFalse "dbc_mysql_createuser should have failed" $?
	assertEquals "granting access to database testdbname for testdbuser@host2: failed." "$output"
	mockup_returncode_2=
	cat ./tmp/dbconfig-common.sql*
}

test_dbc_mysql_dropuser(){
	log_tc TODO
	# to check:
	# connecting with no hostname
	#   user doesn't exist
	#   user exists
	#     revoke input
	#     revoke succeeds
	#       log msg
	#     revoke fails
	#       verifying revoke succeeds
	#         log msg
	#       verifying revoke fails
	#         log msg
	# connecting with hostname
	#   user doesn't exist
	#   user exists
	#     revoke input
	#     revoke succeeds
	#       log msg
	#     revoke fails
	#       verifying revoke succeeds
	#         log msg
	#       verifying revoke fails
	#         log msg
}

test_dbc_mysql_dump(){
	log_tc TODO
	# to check:
	# mysqldump cmdline
	# mysqldump succeeds
	#   log msg
	# mysqldump fails
	#   log msg
}

test_dbc_mysql_db_installed(){
	log_tc TODO
	# mysqld in path
	# mysqld not in path
}

test_dbc_mysql_escape_str(){
	log_tc TODO
	# normal string
	# string with \
	# string with '
}

. /usr/share/shunit2/shunit2
