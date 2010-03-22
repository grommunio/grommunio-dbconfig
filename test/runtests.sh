#! /bin/sh

cd "`dirname $0`"
for t in basic.sh mockup.sh mockdb.sh mock-pgsql-tests.sh; do
	printf "# # #\n# # # Test: $t\n# # #\n"
	printf "# #\n# # Shell: bash\n# #\n"
	bash $t
	printf "\n# #\n# # Shell: dash\n# #\n"
	dash $t
	printf "\n# #\n# # Shell: zsh\n# #\n"
	env SHUNIT_PARENT=$t zsh -y +o function_argzero $t
done
