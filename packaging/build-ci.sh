#!/bin/sh
set -eu
apk add --no-cache alpine-sdk crystal shards git binutils \
  pcre2-static yaml-static gc-static
addgroup -S abuild 2>/dev/null || true
adduser -D -G abuild builder
mkdir -p /home/builder/.abuild /work/artifacts
mkdir -p /work/packages /work/packaging/src
mkdir -p /work/packaging/pkg /work/packaging/tmp
chown -R builder:abuild /home/builder
chown builder:abuild /work/packaging
chown -R builder:abuild /work/packaging/src
chown -R builder:abuild /work/packaging/pkg
chown -R builder:abuild /work/packaging/tmp
chown -R builder:abuild /work/packages /work/artifacts

cat > /tmp/keygen.sh <<'SCRIPT'
#!/bin/sh
set -eu
export PACKAGER="Alpine APK CI <ci@example.invalid>"
abuild-keygen -a -n
SCRIPT
chmod 755 /tmp/keygen.sh
chown builder:abuild /tmp/keygen.sh
su builder -s /bin/sh -c /tmp/keygen.sh
pubkey=$(find /home/builder/.abuild -name '*.rsa.pub' | head -n 1)
test -n "$pubkey"
cp "$pubkey" "/etc/apk/keys/$(basename "$pubkey")"

cat > /tmp/build-apk.sh <<'SCRIPT'
#!/bin/sh
set -eu
export PACKAGER="Alpine APK CI <ci@example.invalid>"
export REPODEST=/work/packages
key=$(find "$HOME/.abuild" -name '*.rsa' -type f | head -n 1)
test -n "$key"
export PACKAGER_PRIVKEY="$key"
cd /work/packaging
abuild -r
SCRIPT
chmod 755 /tmp/build-apk.sh
chown builder:abuild /tmp/build-apk.sh
su builder -s /bin/sh -c /tmp/build-apk.sh

apk_file=$(find /work/packages -type f -name 'cmdd-*.apk' | head -n 1)
test -n "$apk_file"
cp "$apk_file" /work/artifacts/cmdd-x86_64.apk
cp "$pubkey" "/work/artifacts/cmdd.rsa.pub"
apk add --no-cache "$apk_file"
test "$(command -v cmdd)" = /usr/bin/cmdd
if cmdd /tmp/cmdd-missing.yml > /tmp/cmdd-check.log 2>&1; then
  echo "cmdd unexpectedly accepted a missing YAML file" >&2
  exit 1
fi
grep -F "unable to load command list" /tmp/cmdd-check.log
