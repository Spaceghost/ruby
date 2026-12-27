#!/bin/sh
set -eu
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p native
"$BASERUBY" --disable-gems "$S/ext/etc/mkconstants.rb" -o native/constdefs.h
cat >native/init.c <<'C'
void ruby_init_ext(const char *, void (*)(void));
void Init_ext(void) {
C
objs=
inc=-Inative
compile() {
  flags=$1
  shift
  for src do
    obj=native/$(echo "${src#$S/ext/}" | tr / _).o
    ftlc -std=gnu17 -w -O0 -I. -I.ext/include/x86_64-linux-musl -I"$S/include" -I"$S" $inc \
      -include "$here/ftlc-linux.h" -DEXTSTATIC=1 -DHAVE_RB_LEN_T -DHAVE_RB_EXT_RACTOR_SAFE \
      -DHAVE_RB_CATEGORY_WARN -DHAVE_RB_IO_DESCRIPTOR -DHAVE_RB_DEPRECATE_CONSTANT \
      -DHAVE_CONST_RUBY_TYPED_EMBEDDABLE -DHAVE_RUBY_TYPED_EMBEDDABLE $flags -c "$src" -o "$obj"
    objs="$objs $obj"
  done
}
extension() {
  echo "extern void Init_$2(void); ruby_init_ext(\"$1.so\", Init_$2);" >>native/init.c
  shift 2
  compile "$@"
}
e=$S/ext
for x in coverage digest fcntl objspace; do extension "$x" "$x" "" "$e/$x/"*.c; done
for x in bubblebabble md5 sha1 sha2 rmd160 crc32; do extension digest/$x "$x" "-DHAVE_U_INT8_T" "$e/digest/$x/"*.c; done
extension etc etc "-DSYSCONFDIR=\"/etc\" -DHAVE_UNAME -DHAVE_SYS_UTSNAME_H" "$e/etc/etc.c"
extension date_core date_core "-DHAVE_RB_RACTOR_MAKE_SHAREABLE" "$e/date/"*.c
extension io/nonblock nonblock "" "$e/io/nonblock/nonblock.c"
extension stringio stringio "-DHAVE_TYPE_RB_IO_MODE_T" "$e/stringio/stringio.c"
extension strscan strscan "-DHAVE_RB_REG_ONIG_MATCH -DHAVE_ONIG_REGION_MEMSIZE -DHAVE_RB_INT_PARSE_CSTR -DHAVE_RB_GC_LOCATION" "$e/strscan/strscan.c"
extension cgi/escape escape "" "$e/cgi/escape/escape.c"
extension erb/escape erb_escape "-DInit_escape=Init_erb_escape" "$e/erb/escape/escape.c"
extension json/ext/parser parser "-DHAVE_RB_ENC_INTERNED_STR -DHAVE_RB_STR_TO_INTERNED_STR -DHAVE_RB_HASH_NEW_CAPA -DHAVE_RB_HASH_BULK_INSERT -DHAVE_RB_STR_SCRUB -DHAVE_RUBY_XFREE_SIZED -DHAVE_RUBY_SCAN_FLOAT" "$e/json/parser/parser.c"
extension json/ext/generator generator "-DJSON_GENERATOR -DHAVE_RUBY_XFREE_SIZED" "$e/json/generator/generator.c"
compile "-I$Y/include -DYAML_VERSION_MAJOR=0 -DYAML_VERSION_MINOR=2 -DYAML_VERSION_PATCH=5 -DYAML_VERSION_STRING=\"0.2.5\"" "$Y/src/"*.c
extension psych psych "-I$Y/include -I$e/psych" "$e/psych/"*.c
for x in adler32 compress crc32 deflate infback inffast inflate inftrees trees uncompr zutil; do compile "-I$Z" "$Z/$x.c"; done
extension zlib zlib "-I$Z -DHAVE_TYPE_Z_CRC_T -DHAVE_ZLIB_SIZE_T_FUNCS -DHAVE_ADLER32_COMBINE -DHAVE_CRC32_COMBINE" "$e/zlib/zlib.c"
mkdir -p native/ripper
"$BASERUBY" --disable-gems "$S/tool/generic_erb.rb" --output=native/sizes.c "$S/template/sizes.c.tmpl" "$S/configure.ac" "$e/rbconfig/sizeof/extconf.rb"
"$BASERUBY" --disable-gems "$S/tool/generic_erb.rb" --output=native/limits.c "$S/template/limits.c.tmpl"
extension rbconfig/sizeof sizeof "-DHAVE_TYPE_RB_LEN_T -DHAVE_TYPE__BOOL -DHAVE_TYPE_LONG_DOUBLE -DHAVE_TYPE___INT128" native/sizes.c native/limits.c
(cd native/ripper && make -f "$e/ripper/depend" VPATH="$e/ripper" srcdir="$e/ripper" top_srcdir="$S" RUBY="$BASERUBY --disable-gems" BASERUBY="$BASERUBY --disable-gems" ECHO=echo src)
extension ripper ripper "-DRIPPER -I$e/ripper -Inative/ripper" native/ripper/eventids1.c "$e/ripper/eventids2.c" native/ripper/ripper.c native/ripper/ripper_init.c
extension io/console console "-DHAVE_TERMIOS_H -DHAVE_RB_IO_CLOSED_P -DHAVE_RB_IO_WAIT -DHAVE_RB_IO_PATH -DHAVE_RB_INTERNED_STR_CSTR -DHAVE_CONST_RB_WARN_CATEGORY_DEPRECATED" "$e/io/console/console.c"
mkdir -p native/socket
inc="-Inative/socket -Inative"
cp "$here/socket.h" native/socket/features-ftlc.h
"$BASERUBY" --disable-gems "$e/socket/mkconstants.rb" -H native/socket/constdefs.h -o native/socket/constdefs.c
echo 'extern void Init_socket(void); ruby_init_ext("socket.so", Init_socket);' >>native/init.c
for x in ancdata basicsocket constants ifaddr init ipsocket option raddrinfo socket sockssocket tcpserver tcpsocket udpsocket unixserver unixsocket; do
  compile '-DRUBY_EXTCONF_H="features-ftlc.h"' "$e/socket/$x.c"
done
echo '}' >>native/init.c
compile "" native/init.c
echo "$objs" >native/objects
make -f "$here/native.mk" CC='ftlc -j 4 -std=gnu17' optflags=-O0 warnflags=-w "cppflags=-include $here/ftlc-linux.h" ENCSTATIC=static native-ruby
