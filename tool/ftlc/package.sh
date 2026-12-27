#!/bin/sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
name=ruby-ftlc-4.2.0dev-129813d698-native-linux-x86_64
mkdir "$name"
"$here/stage.sh" "$PWD/$name"
mkdir "$name/build"
cp "$here"/* "$name/build/"
cp "$here/README.md" "$name/"
git -C "$C" show 0250806de2e39095037439ed98780aa3c12d37e3:LICENSE >"$name/FTLC-LICENSE"
git -C "$C" show 0250806de2e39095037439ed98780aa3c12d37e3:docs/apache-2.0.txt >"$name/FTLC-APACHE-2.0"
cp "$Z/LICENSE" "$name/ZLIB-LICENSE"
cp "$Y/License" "$name/LIBYAML-LICENSE"
chmod -R a+rX "$name"
"$name/bin/ruby" "$name/build/smoke.rb"
"$name/bin/ruby" "$name/build/native-smoke.rb"
tar -czf "$name.tar.gz" "$name"
sha256sum "$name.tar.gz" >SHA256SUMS
