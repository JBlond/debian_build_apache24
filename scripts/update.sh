#!/bin/bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_DIR"
git pull
"$SCRIPT_DIR/uninstall_daemon.sh"
"$SCRIPT_DIR/preparesystem.sh"
"$SCRIPT_DIR/build_apache.sh"
"$SCRIPT_DIR/install_as_daemon.sh"
sudo rm -rf /opt/apache2/conf/httpd.conf.bak
sudo rm -rf /opt/apache2/conf/original
sudo rm -rf /opt/apache2/conf/extra
sudo /opt/apache2/bin/httpd -k stop
sleep 5
sudo /opt/apache2/bin/httpd -k start
