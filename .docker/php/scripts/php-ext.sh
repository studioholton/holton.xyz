set -e

# cap parallel compile jobs so low-memory builders don't OOM-kill cc1
PIE_MAKE_JOBS="${PIE_MAKE_JOBS:-2}"

# Relay (https://relay.so), the PhpRedis maintainers' next-generation Redis
# client - the app's only Redis extension (Laravel drives it through
# cachewerk/relay, see config/database.php). Run as a client only (free
# Community tier, CacheWerk's own EULA ships in the tarball):
# - relay.maxmemory=0 turns its in-process cache off
# - relay.default_pconnect=0 keeps one connection per request, like
#   phpredis - a persistent connection per php-fpm worker would sit idle
#   between requests
# Pinned build with checksums rather than builds.r2.relay.so/meta/latest,
# so a base rebuild never silently changes it. Relay publishes one musl
# build for Alpine 3.17+; it needs msgpack loaded first
# (docker-php-ext-*.ini files load alphabetically, so it is). igbinary is
# optional for Relay and has no PHP 8.6 release on PIE yet.
RELAY_VERSION="v0.63.0"
echo "Installing relay ${RELAY_VERSION}..."
apk add lz4-libs zstd-libs
# msgpack 3.0.1 (the latest release) doesn't build on PHP 8.6; the fix is
# merged upstream but not yet released (msgpack/msgpack-php#195), so pin the
# merge commit. Switch back to a release tag once 3.0.2 is out.
MSGPACK_REF="dev-master#4a6890850a"
pie install -j"${PIE_MAKE_JOBS}" "msgpack/msgpack-php:${MSGPACK_REF}"
case "$(uname -m)" in
    aarch64|arm64) RELAY_ARCH=aarch64; RELAY_SHA256=30594ce6be59a64028c297d59561ac8a3a6e305f3080f4da84e6c5a217318363 ;;
    *) RELAY_ARCH=x86-64; RELAY_SHA256=17c3546b76e100c33b0cb3269c0690851cde2132a6a5ec02fde07649a201c348 ;;
esac
RELAY_PHP="$(php -r 'echo PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;')"
RELAY_BUILD="relay-${RELAY_VERSION}-php${RELAY_PHP}-alpine3.17-${RELAY_ARCH}"
curl -fsSL "https://builds.r2.relay.so/${RELAY_VERSION}/${RELAY_BUILD}.tar.gz" -o /tmp/relay.tar.gz
echo "${RELAY_SHA256}  /tmp/relay.tar.gz" | sha256sum -c -
tar -xzf /tmp/relay.tar.gz -C /tmp
RELAY_EXT_DIR="$(php-config --extension-dir)"
# The official PHP 8.6 fpm images are thread-safe (ZTS); the tarball carries
# relay-zts.so for those next to the NTS relay-pkg.so.
# relay-pkg.so is statically linked, but relay-zts.so links hiredis and
# ck (Concurrency Kit) dynamically, built against Alpine 3.17's hiredis
# (soname 1.1.0). Alpine now ships hiredis 1.3.0, which keeps the same
# API/ABI but a different soname, so alias the old name to it.
if php -r 'exit(PHP_ZTS ? 0 : 1);'; then
    RELAY_SO=relay-zts.so
    apk add hiredis hiredis-ssl ck
    for lib in libhiredis libhiredis_ssl; do
        [ -e "/usr/lib/${lib}.so.1.1.0" ] || ln -s "$(readlink -f /usr/lib/${lib}.so.1)" "/usr/lib/${lib}.so.1.1.0"
    done
else
    RELAY_SO=relay-pkg.so
fi
cp "/tmp/${RELAY_BUILD}/${RELAY_SO}" "${RELAY_EXT_DIR}/relay.so"
# Each install gets its own instance id (what install-php-extensions does too).
sed -i "s/00000000-0000-0000-0000-000000000000/$(cat /proc/sys/kernel/random/uuid)/" "${RELAY_EXT_DIR}/relay.so"
cat > /usr/local/etc/php/conf.d/docker-php-ext-relay.ini <<'RELAY_INI'
extension=relay.so
relay.maxmemory=0
relay.default_pconnect=0
relay.environment=production
RELAY_INI
rm -rf /tmp/relay.tar.gz "/tmp/${RELAY_BUILD}"
php -r 'exit(extension_loaded("relay") ? 0 : 1);' || { echo "ERROR: relay did not load"; exit 1; }

# Install the php extensions needed by the app - pcntl lets queue workers
# honor job timeouts and stop cleanly on SIGTERM when a pod is replaced.
echo "Installing core PHP extensions..."
# mbstring is no longer bundled in the official PHP 8.6 images (needs oniguruma).
docker-php-ext-install mbstring \
                       zip \
                       pdo_mysql \
                       pdo_pgsql \
                       ldap \
                       gd \
                       pcntl

echo "All PHP extensions installed successfully!"
