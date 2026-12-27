#!/bin/sh
set -eu
: "${S:?absolute path to CRuby source required}"
: "${BASERUBY:?absolute path to host Ruby required}"
here=$(cd "$(dirname "$0")" && pwd)
ac_cv_header_sys_event_h=no ac_cv_header_elf_h=no ac_cv_header_elf_abi_h=no CC='ftlc -j 4' RUSTC=no \
  "$S/configure" --disable-install-doc --disable-yjit --disable-zjit --disable-shared \
  --disable-rubygems --without-gmp --with-coroutine=pthread --with-baseruby="$BASERUBY"
make -j4 CC='ftlc -j 4 -std=gnu17' optflags=-O0 warnflags=-w "cppflags=-include $here/ftlc-linux.h" ruby
build_enc() {
  make -j4 CC="ftlc -j 4 -std=gnu17 $extra" optflags=-O0 warnflags=-w \
    "cppflags=-include $here/ftlc-linux.h" ENCSTATIC=static "$@"
}
extra=
build_enc yes-fake encdb.h
build_enc libencs enc/encinit.o
# Select Ruby's static Init_trans_* names for the transcoder objects.
extra=-DEXTSTATIC=1
build_enc -f enc.mk -W "$S/transcode_data.h" libtrans
extra=
build_enc -f "$here/link.mk" ftlc-ruby
