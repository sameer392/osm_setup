#!/usr/bin/perl
###############################################################################
# Copyright 2009-2018, Way to the Web Limited
# URL: http://www.configserver.com
# Email: sales@waytotheweb.com
###############################################################################
use strict;
use Fcntl qw(:DEFAULT :flock);
use IPC::Open3;

sysopen (my $CONFIG, "/etc/osm/osm.config", O_RDWR | O_CREAT);
flock ($CONFIG, LOCK_EX);
my @config = <$CONFIG>;
chomp @config;
if (not grep {$_ =~ /^options:ports=/} @config) {
	seek ($CONFIG, 0, 0);
	truncate ($CONFIG, 0);
	foreach my $line (@config) {print $CONFIG "$line\n"}
	print $CONFIG "options:ports=25,465,587\n";
}
close ($CONFIG);

open (my $EXIMPRECONF, "<", "/etc/exim.acl_script.pre.conf");
my @eximpreconf = <$EXIMPRECONF>;
close ($EXIMPRECONF);
chomp @eximpreconf;

unless (grep {$_ =~ /^\.include_if_exists \/etc\/exim\.acl_script\.pre\.osm\.conf/} @eximpreconf) {
	open (my $OUT, ">>", "/etc/exim.acl_script.pre.conf");
	print $OUT ".include_if_exists /etc/exim.acl_script.pre.osm.conf\n";
	close ($OUT);
}

$EXIMPRECONF = undef;
@eximpreconf = undef;
open ($EXIMPRECONF, "<", "/etc/exim.acl_check_recipient.pre.conf");
@eximpreconf = <$EXIMPRECONF>;
close ($EXIMPRECONF);
chomp @eximpreconf;

unless (grep {$_ =~ /^\.include_if_exists \/etc\/exim\.acl_check_recipient\.pre\.osm\.conf/} @eximpreconf) {
	open (my $OUT, ">>", "/etc/exim.acl_check_recipient.pre.conf");
	print $OUT ".include_if_exists /etc/exim.acl_check_recipient.pre.osm.conf\n";
	close ($OUT);
}
