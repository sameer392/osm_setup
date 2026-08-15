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
# Optional: copy osm.data from a working OSM 3.00 server into this directory
# (do not commit osm.data). The installer will install it if present.
sh install.sh
```

The installer does not overwrite an existing `/etc/osm/osm.config`.

`osm.data` is the per-server license cache from a licensed 3.00 install. Keep it off git; copy it privately onto each new server if that host should run OSM.
