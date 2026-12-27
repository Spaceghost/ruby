#!/bin/sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
name=ruby-ftlc-4.2.0dev-129813d698-linux-x86_64
mkdir "$name"
mkdir "$name/bin" "$name/libexec" "$name/build"
git -C "$S" archive 129813d6985e5c5658b1d1344072b26cbf4679dd lib COPYING COPYING.ja BSDL GPL LEGAL ':!lib/bundler*' ':!lib/rubygems*' | tar -x -C "$name"
cp "$here"/* "$name/build/"
cp "$here/README.md" "$name/"
git -C "$C" show 0250806de2e39095037439ed98780aa3c12d37e3:LICENSE >"$name/FTLC-LICENSE"
git -C "$C" show 0250806de2e39095037439ed98780aa3c12d37e3:docs/apache-2.0.txt >"$name/FTLC-APACHE-2.0"
cp ftlc-ruby "$name/libexec/ruby"
cp "$here/ruby" "$name/bin/ruby"
chmod -R a+rX "$name"
"$name/bin/ruby" "$name/build/smoke.rb"
tar -czf "$name.tar.gz" "$name"
sha256sum "$name.tar.gz" >SHA256SUMS
