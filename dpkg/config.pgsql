###
### source common for variables, functions, et c
###
. /usr/share/dbconfig-common/dpkg/common

dbtype=pgsql
. /usr/share/dbconfig-common/dpkg/config $@
