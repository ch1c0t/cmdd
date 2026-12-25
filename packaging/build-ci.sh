#!/bin/sh
set -eu
apk add --no-cache alpine-sdk crystal shards git binutils \
  pcre2-static yaml-static
addgroup -S abuild 2>/dev/null || true
adduser -D -G abuild builder
mkdir -p /home/builder/.abuild /work/artifacts /work/packages
chown -R builder:abuild /home/builder /work

cat > /tmp/build-apk.sh <<'SCRIPT'
#!/bin/sh
set -eu
export PACKAGER="Alpine APK CI <ci@example.invalid>"
export REPODEST=/work/packages
abuild-keygen -a -n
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
apk add --no-cache --allow-untrusted "$apk_file"
printf '%s\n' '- "true"' > /tmp/cmdd-check.yml
HOME=/tmp/cmdd-check-home cmdd /tmp/cmdd-check.yml
