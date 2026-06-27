#!/usr/bin/perl
#WHMADDON:addonupdates:ConfigServer Outgoing Spam Monitor
#ACLS:configserver
###############################################################################
# Copyright 2009-2019, Way to the Web Limited
# URL: http://www.configserver.com
# Email: sales@waytotheweb.com
###############################################################################
# start main
use strict;
use File::Find;
use Fcntl qw(:DEFAULT :flock);
use Sys::Hostname qw(hostname);
use IPC::Open3;
use File::Copy;
use Digest::MD5;
use lib '/etc/osm/Modules';
use ConfigServer::osmUI;
use lib '/usr/local/cpanel';
require Cpanel::Form;
require Cpanel::Config;
require Whostmgr::ACLS;
require Cpanel::Rlimit;
require Cpanel::Template;
require Cpanel::Version::Tiny;
###############################################################################
# start main
our ($script, $script_da, $images, %FORM, $myv, %daconfig, %ajaxsubs, %fullsubs);
Whostmgr::ACLS::init_acls();
if (!Whostmgr::ACLS::hasroot()) {
	print "Content-type: text/html\r\n\r\n";
    print "You do not have access to this option.\n";
	exit();
}
Cpanel::Rlimit::set_rlimit_to_infinity();
%FORM = Cpanel::Form::parseform();
$script = "osm.cgi";
$images = "osm";
my $thisapp = "osm";
my $bootstrapcss = "<link rel='stylesheet' href='$images/bootstrap/css/bootstrap.min.css'>";
my $jqueryjs = "<script src='$images/jquery.min.js'></script>";
my $bootstrapjs = "<script src='$images/bootstrap/js/bootstrap.min.js'></script>";
my $fontawesome = "<link rel='stylesheet' href='https://use.fontawesome.com/releases/v5.0.10/css/all.css'>";
my $versionfile = "/etc/osm/osmversion.txt";
open (my $IN, "<", $versionfile) or die $!;
flock ($IN, LOCK_SH);
$myv = <$IN>;
close ($IN);
chomp $myv;
if ($FORM{format} ne "") {
	print "Content-type: text/plain\r\n\r\n";
} else {
	print "Content-type: text/html\r\n\r\n";
}
my $templatehtml;
my $SCRIPTOUT;
unless ($FORM{action} eq "tailcmd" or $FORM{action} eq "tracking_detail" or $FORM{format} ne "" or $FORM{action} eq "help") {
	open ($SCRIPTOUT, '>', \$templatehtml);
	select $SCRIPTOUT;
	print "<!-- $bootstrapcss -->\n";
	print "	<link href='$images/configserver.css' rel='stylesheet' type='text/css'>\n";
	print "	$jqueryjs\n";
	print "	$bootstrapjs\n";
	print "	<div id='loader'></div><br />\n";
	print "	<div class='panel panel-default'>\n";
	print "	<h4><img src='$images/osm.png' style='padding-left: 10px'> ConfigServer Outgoing Spam Monitor - osm v$myv</h4></div>\n";
}
if ($FORM{action} eq "help") {
	print "<html>\n";
	print "<head>\n";
	print " $bootstrapcss\n";
	print "	<link href='$images/configserver.css' rel='stylesheet' type='text/css'>\n";
	print "	$jqueryjs\n";
	print "	$bootstrapjs\n";
	print "</head>\n";
	print "<body>\n";
}
ConfigServer::osmUI::displayUI(\%FORM,$script,$script_da,$images,$myv);
unless ($FORM{action} eq "tailcmd" or $FORM{action} eq "tracking_detail" or $FORM{format} ne "" or $FORM{action} eq "help") {
	print <<EOF;
<script>
	\$("#loader").hide();
	window.parent.parent.scrollTo(0,0);
	parent.resizeIframe(parent.document.getElementById("myiframe"));
</script>
</body>
</html>
EOF
	close $SCRIPTOUT;
	select STDOUT;
	Cpanel::Template::process_template('whostmgr',
		{"template_file" => "$thisapp\.tmpl",
		 "$thisapp\_output" => $templatehtml,
		 "print"         => 1,
		}
	);
}
1;
