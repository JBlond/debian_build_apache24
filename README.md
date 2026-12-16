# Build last apache2.4.x + mod fcgid + OpenSSL LTS

Build Apache 2.4 on Debian from scratch with a semi-automatic setup. Since OpenSSL 3.0.x this works only on x86_64 Systems. 32 bit is no longer supported.

```bash
#clone
git clone https://github.com/JBlond/debian_build_apache24.git
cd debian_build_apache24
```

## Inastall && Update && manage existing Installation

Use the make script

```ini
 make prepare       prepares the system for building
 make build         build from sources, but no daemon installation
 make clean         clear build artifacts
 make purge         Removes everything from this on the system.
 make install       install as daemon
 make uninstall     uninstall daemon
 make update        update from the sources and installs as a daemon
 make graceful      graceful apache restart
 make stop          stops Apache
 make start         starts Apache
 make checksyntax   Apache config syntax check
```

The new Apache will be installed in `/opt/apache2`

### Raspberry PI note or 32bit / x86 builds

<details><summery>Changes needed</summery>

In order to get this build working on a raspberry pi your need to delete two parameters in scripts/build_apache.sh

In the openssl config options delete `enable-ec_nistp_64_gcc_128`

In the httpd configure option delete `--enable-nonportable-atomics=yes`

look for several /opt/openssl/lib64 in the ldflags and remove the 64

Patches are more than welcome to have that in a single script. Fork this repo and open a PR.
</details>

## Manage the Service

```BASH
# To start Apache
sudo /opt/apache2/bin/httpd -k start

# To stop Apache
sudo /opt/apache2/bin/httpd -k stop

# To restart Apache
sudo /opt/apache2/bin/httpd -k graceful
```

## troubleshooting Apache config

```BASH
sudo /opt/apache2/bin/httpd -S
```

### systemctl

```BASH
systemctl status apachectl
```

## Bulltetproof SSL Configuration

- [SSL config](https://raw.githubusercontent.com/JBlond/debian_build_apache24/refs/heads/master/config/ssl.conf)
- [SSL TR-03116-4 Apache config from Bundesamt für Sicherheit in der Informationstechnik (BSI)](https://raw.githubusercontent.com/JBlond/debian_build_apache24/master/config/ssl-bsi-tr-03116-4.conf)

## httpd apache MPMs

This builds all available MPMs. You can load them in httpd.conf. event MPM is loaded set in httpd.conf by this script. There can be only one MPM a time. It is not advised to change the MPM during a restart. For that stop, and start Apache.

<details><summery>Local the MPM's</summery><br>

```ini
LoadModule mpm_event_module modues/mod_mpm_event.so

LoadModule mpm_worker_module modues/mod_mpm_worker.so

LoadModule mpm_prefork_module modues/mod_mpm_prefork.so
```

</details>

### Event MPM

Event MPM depends on APR's atomic compare-and-swap operations for thread synchronization (`--enable-nonportable-atomics=yes`). This will cause APR to implement atomic operations using efficient opcodes not available in older CPUs.

## Third-party modules

- mod_fcgid [code](https://github.com/apache/httpd-mod_fcgid)
- mod_xsendfiles [code](https://github.com/JBlond/mod_xsendfile)
- mod_zstd [code](https://github.com/nono303/mod_zstd)

## mod_h[ttp]2

```ini
LoadModule http2_module modules/mod_http2.so
```

By default, the HTTP/2 protocol is not enabled anywhere on your server.
You can add this for the server in general or for specific vhosts.

```ini
ProtocolsHonorOrder On
Protocols h2 h2c http/1.1
H2Direct On
```

For more information see <https://icing.github.io/mod_h2/howto.html>

## mod_brotli

> NOTE: AddOutputFilterByType BROTLI has changed to AddOutputFilterByType BROTLI_COMPRESS

brotli compression with deflate as fallback

```ini
LoadModule brotli_module modules/mod_brotli.so
AddOutputFilterByType BROTLI_COMPRESS;DEFLATE text/html text/plain text/xml text/php text/css text/js text/javascript text/javascript-x application/x-javascript font/truetype
AddOutputFilterByType BROTLI_COMPRESS;DEFLATE application/javascript application/rss+xml
DeflateCompressionLevel 9
```

## mod_zstd

Zstd compression with brotli as fallback, Suggest you to Br zstd choose one, more information, see <https://github.com/facebook/zstd/blob/dev/README.md>
Only our project Is the first support zstd!

```xml
LoadModule zstd_module modules/mod_zstd.so
<Ifmodule mod_zstd.c>
    ZstdCompressionLevel 18
    AddOutputFilterByType ZSTD_COMPRESS text/plan text/html text/css application/wasm application/x-javascript application/json application/x-font-ttf application/vnd.ms-fontobject
    AddOutputFilter ZSTD_COMPRESS js css wasm hdr cr3
    ZstdAlterETag AddSuffix
</Ifmodule>
```

### all combined

```apache
AddType font/ttf .ttf
AddType image/x-icon .ico

<IfModule zstd_module>
    ZstdCompressionLevel 18
    ZstdAlterETag AddSuffix
</IfModule>

<IfModule brotli_module>
    BrotliCompressionQuality 5
    BrotliAlterETag AddSuffix
</IfModule>

<IfModule deflate_module>
    DeflateCompressionLevel 6
</IfModule>

<IfModule filter_module>
    AddOutputFilterByType ZSTD_COMPRESS;BROTLI_COMPRESS;DEFLATE text/html text/plain text/xml text/css text/javascript
    AddOutputFilterByType ZSTD_COMPRESS;BROTLI_COMPRESS;DEFLATE application/javascript application/x-javascript application/json application/xml application/rss+xml
    AddOutputFilterByType ZSTD_COMPRESS;BROTLI_COMPRESS;DEFLATE application/vnd.mozilla.xul+xml font/ttf
</IfModule>
```

[compression.conf](compression.conf)

## PHP setup

[PHP setup](config/php.md)
