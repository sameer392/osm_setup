#!/bin/bash
###############################################################################
# Copyright 2017-2019, Way to the Web Limited
# URL: http://www.configserver.com
# Email: sales@waytotheweb.com
###############################################################################
echo "Installing osm"

if [ ! -e "/etc/osm" ]; then
    mkdir -v /etc/osm
fi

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

cp -avf Modules /etc/osm/
cp -avf osmd.pl /etc/osm/
cp -avf osmversion.txt /etc/osm/
cp -avf servers /etc/osm/
cp -avf csfajaxtail.js /etc/osm/
cp -avf osm.html /etc/osm/
cp -avf install.txt /etc/osm/
cp -avf changelog.txt /etc/osm/
cp -avf license.txt /etc/osm/
cp -avf downloadservers /etc/osm/
cp -avf uninstall.directadmin.sh /etc/osm/uninstall.sh
cp -avf osmpcap.directadmin.sh /etc/osm/osmpcap.sh
cp -avf exim.acl_script.pre.osm.conf /etc/
cp -avf exim.acl_check_recipient.pre.osm.conf /etc/

if [ ! -e "/etc/osm/osm.config" ]; then
    cp -avf osm.config /etc/osm/
fi
if [ ! -e "/etc/osm/osm.data" ] && [ -e "osm.data" ]; then
    cp -avf osm.data /etc/osm/
    chmod 644 /etc/osm/osm.data
fi
if [ ! -e "/etc/logrotate.d/osmd" ]; then
	cp -avf osmd.logrotate /etc/logrotate.d/osmd
fi
if [ ! -e "/etc/osm/osm.ignore" ]; then
    cp -avf osm.ignore /etc/osm/
fi

chmod 600 /etc/osm
chmod 700 /etc/osm/osmd.pl
chmod 700 /etc/osm/uninstall.sh
chmod 700 /etc/osm/osmpcap.sh
chmod 600 /etc/osm/osm.config
chmod 600 /etc/osm/servers
chmod 600 /etc/osm/csfajaxtail.js
chmod 600 /etc/osm/osm.ignore
chmod 600 /etc/osm/osm.html
chmod 600 /etc/osm/install.txt
chmod 600 /etc/osm/changelog.txt
chmod 600 /etc/osm/license.txt
chmod 600 /etc/osm/downloadservers

cp -avf csget.pl /etc/cron.daily/csget
chmod 700 /etc/cron.daily/csget
/etc/cron.daily/csget --nosleep

# Required rpms:
# libpcap libpcap-devel

mkdir -p /etc/osm/Modules/Net/
mkdir -p /etc/osm/Modules/auto/Net/Pcap
mkdir -p /etc/osm/Modules/sources/

if [ -f /etc/redhat-release ]; then
    version=$( cat /etc/redhat-release | grep -oP "[0-9]+" | head -1 )
    if [ $version -lt 8 ]; then
        cp -avf Net-Pcap-0.18.tar.gz /etc/osm/Modules/sources/Net-Pcap-0.18.tar.gz
    else
        cp -avf Net-Pcap-0.18.c8.tar.gz /etc/osm/Modules/sources/Net-Pcap-0.18.tar.gz
    fi
else
        cp -avf Net-Pcap-0.20.tar.gz /etc/osm/Modules/sources/Net-Pcap-0.18.tar.gz
fi

mkdir -p /usr/local/directadmin/plugins/osm/
chmod 711 /usr/local/directadmin/plugins
chown diradmin:diradmin /usr/local/directadmin/plugins
cp -avf da/* /usr/local/directadmin/plugins/osm/
cp -avf osm/* /usr/local/directadmin/plugins/osm/images/

export PATH=$PATH;
gcc -o /usr/local/directadmin/plugins/osm/exec/osm osm.c
find /usr/local/directadmin/plugins/osm/ -type d -exec chmod -v 755 {} \;
find /usr/local/directadmin/plugins/osm/ -type f -exec chmod -v 644 {} \;
chown -Rv diradmin:diradmin /usr/local/directadmin/plugins/osm
chmod -v 755 /usr/local/directadmin/plugins/osm/admin/index.html
chmod -v 755 /usr/local/directadmin/plugins/osm/admin/index.raw
chmod -v 755 /usr/local/directadmin/plugins/osm/exec/da_osm.cgi
chmod -v 755 /usr/local/directadmin/plugins/osm/scripts/*
chown -v root:root /usr/local/directadmin/plugins/osm/exec/osm
chmod -v 4755 /usr/local/directadmin/plugins/osm/exec/osm

touch /etc/exim.acl_script.pre.conf
touch /etc/exim.acl_check_recipient.pre.conf
touch /etc/virtual/osm_disable
touch /etc/virtual/osm_hold
chmod -v 644 /etc/exim.acl_script.pre.conf
chmod -v 644 /etc/exim.acl_check_recipient.pre.conf
chmod -v 644 /etc/virtual/osm_disable
chmod -v 644 /etc/virtual/osm_hold

chmod +x auto.directadmin.pl
./auto.directadmin.pl

bash /etc/osm/osmpcap.sh

if [ ! -e "/etc/osm/Modules/auto/Net/Pcap/Pcap.so" ]; then
    echo
    echo "*ERROR* Net::Pcap failed to install, see /etc/osm/osmpcap.log. Packet inspection feature has been disabled in osm."
    sed -i "s/options:packet=1/options:packet=0/" /etc/osm/osm.config
    echo
fi

if test `cat /proc/1/comm` = "systemd"
then
    mkdir -p /etc/systemd/system/
    mkdir -p /usr/lib/systemd/system/
    cp -avf osmd.service  /usr/lib/systemd/system/
    systemctl daemon-reload
    systemctl enable osmd.service
    systemctl restart osmd.service
    systemctl restart exim
else
    cp -avf osmd.init /etc/init.d/osmd
    chmod 700 /etc/init.d/osmd
    chmod 700 /etc/init.d/osmd
    /sbin/chkconfig osmd on
    /etc/init.d/osmd restart
    /etc/init.d/exim restart
fi

echo "ConfigServer Outgoing Spam Monitor has been installed."
exit
