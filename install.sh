#!/bin/sh
###############################################################################
# Copyright 2009-2019, Way to the Web Limited
# URL: http://www.configserver.com
# Email: sales@waytotheweb.com
###############################################################################
PATH=$PATH:/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin

echo
echo "Configuring for OS"
echo

if [ "$1" = "debug" ]; then
    rm -fv enc.pl enc2.pl enc3.pl
else
    if [ -e "enc.pl" ]; then
	    perl enc.pl
    	perl enc2.pl
    	perl enc3.pl
    	rm -fv enc.pl enc2.pl enc3.pl
    fi
fi

if [ -e "/usr/local/cpanel/version" ]; then
	echo "Running osm cPanel installer"
	echo
	sh install.cpanel.sh
elif [ -e "/usr/local/directadmin/directadmin" ]; then
	echo "Running osm DirectAdmin installer"
	echo
	sh install.directadmin.sh
elif [ -e "/usr/local/interworx" ]; then
	echo "Running osm InterWorx installer"
	echo
	sh install.interworx.sh
fi
