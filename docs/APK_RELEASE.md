# Releasing the cmdd APK

This repository publishes an Alpine APK through GitHub Releases.
The first package release is v0.1.0, matching pkgver=0.1.0 in
packaging/APKBUILD.

## Release procedure

1. Merge the package implementation PR after CI and APK checks pass.
2. Update the local checkout to the merged main branch.
3. Create and push the matching annotated tag:

~~~sh
git fetch origin
git switch main
git pull --ff-only origin main
git tag -a v0.1.0 -m "Release v0.1.0"
git push origin v0.1.0
~~~

Do not create the tag on the PR branch. It must point to the
reviewed commit on main. Do not force-push or move a published tag.
For a later package version, update pkgver, the consuming Agent
version, and the tag together.

## What the tag triggers

The APK workflow listens for tags matching v*. For v0.1.0, it
builds and installs the package in Alpine 3.25, then creates a
GitHub Release with two files:

- cmdd-x86_64.apk — the signed x86_64 APK.
- cmdd.rsa.pub — the public key matching that APK's signature.

The CI job generates a temporary signing key for the build. Its
private half stays in CI; only the public key is published. Both
files must come from the same run so that the key matches the APK.

After the tag workflow succeeds, open the
[v0.1.0 release](https://github.com/ch1c0t/cmdd/releases/tag/v0.1.0)
and confirm that both assets are present. A PR check or run-scoped
Actions artifact is not a substitute: the guest installer downloads
the files from the stable GitHub Release URL.

## Why publish the public key?

The alpine.agent host REPL installs packages from the GitHub
Release. It first downloads cmdd.rsa.pub and installs it under
/etc/apk/keys, then asks APK to install the remote cmdd-x86_64.apk.

APK uses that key to verify the package signature. This lets the
guest install the versioned package without compiling its source or
disabling signature verification. Never publish the private key.
