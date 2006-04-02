#!/bin/sh

packages="db-test-mysql db-test-mysql-perl db-test-pgsql db-test-multidbtype"

echo -n "building packages:"
for f in $packages; do
	echo -n " ($f)"	
	( 
		cd $f-2.0; 
		fakeroot debian/rules binary >/dev/null;
		fakeroot debian/rules clean >/dev/null;
	) 
done
echo " done.  have fun :)"
