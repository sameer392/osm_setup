#!/bin/bash
###############################################################################
# Copyright 2017-2018, Way to the Web Limited
# URL: http://www.configserver.com
# Email: sales@waytotheweb.com
###############################################################################

(   cd /etc/osm/Modules/sources/
    tar -xzf Net-Pcap-0.18.tar.gz
    if [ -d "Net-Pcap-0.20" ]; then
        mv -f /etc/osm/Modules/sources/Net-Pcap-0.20 /etc/osm/Modules/sources/Net-Pcap-0.18
    fi
    cd Net-Pcap-0.18
    /usr/local/cpanel/3rdparty/bin/perl Makefile.PL
    make
    /bin/cp -avf blib/lib/Net/Pcap.pm /etc/osm/Modules/Net/
    /bin/cp -avf blib/arch/auto/Net/Pcap/Pcap.so /etc/osm/Modules/auto/Net/Pcap/Pcap.so
    cd ..
    rm -Rfv Net-Pcap-0.18
    /usr/local/cpanel/3rdparty/bin/perl -e "print $^V" > /etc/osm/osm.perlver
) &> /etc/osm/osmpcap.log
