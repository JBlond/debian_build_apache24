#!/bin/bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
sudo patch /opt/apache2/bin/apachectl < "$SCRIPT_DIR/../patch/apachectl.diff"
sudo ln -s /opt/apache2/bin/apachectl /etc/init.d/apachectl
sudo update-rc.d apachectl defaults
