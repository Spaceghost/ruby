#!/bin/sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$1
arch=lib/ruby/4.2.0+0/x86_64-linux-musl
mkdir -p "$root/$arch" "$root/bin" "$root/libexec"
git -C "$S" archive 129813d698 lib bin/gem libexec/bundle libexec/bundler COPYING COPYING.ja BSDL GPL LEGAL | tar -x -C "$root"
(cd "$root" && git apply "$here/gem-digest.patch")
for template in "$S"/prism/templates/lib/prism/*.rb.erb; do
  file=$(basename "$template" .erb)
  "$BASERUBY" --disable-gems -e "module Ruby; end unless defined?(Ruby); load ARGV.shift; Ruby::Prism::Template.render(ARGV[0], write_to: ARGV[1])" "$S/prism/templates/template.rb" "lib/prism/$file" "$root/lib/ruby/prism/$file"
done
for x in coverage date digest json objspace psych strscan io/console socket ripper; do
  cp -R "$S/ext/$x/lib/." "$root/lib/"
done
sed "s|--with-baseruby=[^']*|--with-baseruby=ruby|g" rbconfig.rb >"$root/$arch/rbconfig.rb"
cp native-ruby "$root/libexec/ruby"
cp "$here/ruby" "$root/bin/ruby"
for x in gem bundle bundler; do
  [ "$x" = gem ] && cp "$S/bin/gem" "$root/libexec/gem"
  cat >"$root/bin/$x" <<'SH'
#!/bin/sh
set -eu
root=$(CDPATH= cd -P "$(dirname "$0")/.." && pwd)
exec "$root/bin/ruby" "$root/libexec/${0##*/}" "$@"
SH
done
chmod -R a+rX "$root"
chmod 755 "$root/bin/"*
"$root/bin/ruby" --disable-did_you_mean --disable-error_highlight "$here/defaults.rb"
