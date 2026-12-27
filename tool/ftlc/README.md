# Experimental FTLC build of CRuby 4.2.0dev

Extract the Linux x86-64 archive and keep the directory together. Use
`bin/ruby -v` and `bin/ruby build/smoke.rb` from the extracted directory.
The launcher locates the bundled Ruby library relative to itself. The static
ELF in `libexec/ruby` targets Haswell (AVX2 and BMI2). The launcher needs
a POSIX shell and dirname.

This is a development interpreter for testing. It includes static encodings,
transcoders and a selection of pure Ruby library files. It omits the ext/
modules (including socket, OpenSSL and zlib), RubyGems, Bundler and both JITs.
Libraries that depend on those components can fail to load. There is no
extension development kit. FTLC links at a fixed address. Use trusted inputs.

## What changed

The interpreter and generated config.h are unchanged from the build of
[ruby/ruby master at 129813d698](https://github.com/ruby/ruby/commit/129813d6985e5c5658b1d1344072b26cbf4679dd)
with the configure options in build.sh. No Ruby source patches are required
for this target. The build uses a forced include for C17 booleans, forward
declarations, Linux definitions and a frame-address fallback for Prism.
Three header checks are overridden. The final link passes encoding objects
directly and uses Ruby's static transcoder names.

[Patched FTLC](https://github.com/Spaceghost/ftlc/commit/0250806de2e39095037439ed98780aa3c12d37e3)
honors caller-provided pthread stacks and implements deferred cancellation at
pthread_testcancel and private condition waits, including timed waits.
It does not implement every POSIX cancellation point or asynchronous cancellation.
See [stack handling](https://github.com/rysana-os/ftlc/issues/689) and
[cancellation](https://github.com/rysana-os/ftlc/issues/690).

## Rebuild

Use Linux x86-64 (tested on Alpine), GNU make, ar, autoconf, bison, git,
a host Ruby (tested with 4.0.10), and a clean build directory. Build stage1
following docs/build.md at the FTLC commit above and put it on PATH as ftlc.
Use absolute paths without spaces. Set S to the original Ruby checkout at
129813d698, C to the FTLC checkout and RECIPE to the directory containing
this file in the repository (or build/ in the archive).

```sh
export S C RECIPE
export BASERUBY="$(command -v ruby)"
(cd "$S" && ./autogen.sh)
"$RECIPE/build.sh"
./ftlc-ruby --disable-gems -I"$S/lib" "$RECIPE/smoke.rb"
"$BASERUBY" --disable-gems "$S/bootstraptest/runner.rb" \
  --ruby="$PWD/ftlc-ruby --disable-gems -I$S/lib -I$PWD -r$PWD/x86_64-linux-musl-fake" -q
"$RECIPE/package.sh"
```

The bootstrap runner uses Ruby's generated build-tree configuration. The
archive smoke test runs independently of that configuration. Neither test
covers the full Ruby test suite.
