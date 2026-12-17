set -e

echo "Installing Xdebug extension..."
# Xdebug's configure needs the kernel headers (linux/rtnetlink.h)
apk add linux-headers
# Xdebug 3.5.x stops at PHP 8.5; the first release that supports 8.6 is the
# 3.6 alpha. Move to a stable 3.6 tag once one ships.
XDEBUG_VERSION="${XDEBUG_VERSION:-3.6.0alpha1}"
pie install -j"${PIE_MAKE_JOBS:-2}" "xdebug/xdebug:${XDEBUG_VERSION}"

echo "Configuring Xdebug 3..."
echo "xdebug.mode=debug" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini
echo "xdebug.start_with_request=trigger" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini
echo "xdebug.client_port=\${XDEBUG_REMOTE_PORT}" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini
echo "xdebug.client_host=host.docker.internal" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini
echo "xdebug.log=/var/www/html/storage/logs/xdebug-\${XDEBUG_REMOTE_PORT}.log" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini
echo "xdebug.idekey=VSCODE" >> /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini