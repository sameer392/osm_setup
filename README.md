# osm_setup

Extracted source tree for **ConfigServer Outgoing Spam Monitor (OSM) v3.00** (Way to the Web / ConfigServer).

This is the official **end-of-life** build (`3.00  - Product End of Life: Required for Way to the Web closure`). Use this tree for new cPanel installs after ConfigServer shutdown. v2.06 will not stay running because the live license servers are gone.

For internal review and server setup. See `license.txt` for product terms.

**Do not redistribute publicly** unless permitted by your license.

## Install (cPanel)

```bash
cd /root
git clone git@github.com:sameer392/osm_setup.git
cd osm_setup
# Required: copy osm.data privately (not in git) into this directory
cp -a /root/osm-reinstall/osm.data ./osm.data
sh install.sh
```

`osm.config` in this repo is the production template (triggers, ports, email). The installer copies it only when `/etc/osm/osm.config` does not already exist.

`osm.data` is the license cache. Do not commit it. Keep a private copy (for example `/root/osm-reinstall/osm.data`) and place it next to `install.sh` before installing.
