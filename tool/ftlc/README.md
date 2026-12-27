# Experimental CRuby 4.2.0dev with static native extensions

Extract the entire archive on Linux x86-64 (Haswell or newer, AVX2 and BMI2).
Put its bin directory on PATH. The shell launchers locate the bundled libraries
and rbconfig.rb relative to themselves. Keep the directory together.

```sh
bin/ruby -v
bin/ruby build/smoke.rb
bin/ruby build/native-smoke.rb
bin/gem --version
bin/bundle --version
TMPDIR="$PWD" build/offline.sh "$PWD"
```

The offline check builds a small pure Ruby gem, installs it in a fresh
temporary directory and runs it through Bundler. It leaves the test directory
for inspection. Use trusted local files only.

## Scope

The executable includes static encodings and transcoders, socket, JSON,
Psych with libyaml, zlib, Date, StringIO, StringScanner, Digest, console,
coverage, object space, Ripper and rbconfig/sizeof. See native.sh for the
complete list. Linux socket compatibility is partial. The reverse service
lookup covers FTLC's built-in service names.

FTLC cannot load shared objects or link external Rust archives. This build
cannot install arbitrary native gems and has no YJIT or ZJIT. OpenSSL is
absent, so HTTPS gem downloads, certificate verification and gem signing are
unavailable. Use local pure Ruby gems. The continuation extension is omitted
because callcc crashed during testing. This fixed-address development build
has known test failures and is unsuitable for production.

## Source and compatibility

The interpreter uses [CRuby master at 129813d698](https://github.com/ruby/ruby/commit/129813d6985e5c5658b1d1344072b26cbf4679dd).
The build uses an injected Linux header, C17 mode, configure overrides,
pthread coroutines, explicit extension feature definitions and a static link.
No CRuby interpreter source or generated config.h edits are needed.
The launcher enables RubyGems. During packaging, gem-digest.patch changes
the bundled RubyGems checksum factory to use standard Digest SHA-2 classes
when OpenSSL is missing. Unsupported checksum names raise an error.

[Patched FTLC](https://github.com/Spaceghost/ftlc/commit/0250806de2e39095037439ed98780aa3c12d37e3)
honors caller-provided pthread stacks and supports deferred cancellation
at pthread_testcancel and private condition waits, including timed waits.
See [stack handling](https://github.com/rysana-os/ftlc/issues/689) and
[cancellation](https://github.com/rysana-os/ftlc/issues/690).

## Rebuild

Use a clean out-of-tree build directory on Linux x86-64 with GNU make,
ar, Git, autoconf, bison and a host Ruby with ERB and YAML (tested with
4.0.10). Build stage1 following docs/build.md at the FTLC commit above
and put it on PATH as ftlc. Use absolute paths without spaces.

Set S to the original Ruby checkout at 129813d698, C to the patched FTLC
checkout, Z to madler/zlib v1.3.2 (da607da7), Y to yaml/libyaml 0.2.5
(2c891fc7) and RECIPE to tool/ftlc or the archive's build directory.

```sh
export S C Z Y RECIPE
export BASERUBY="$(command -v ruby)"
(cd "$S" && ./autogen.sh)
"$RECIPE/build.sh"
"$RECIPE/native.sh"
"$RECIPE/package.sh"
```

Use a fresh build tree after changing headers, compiler options or sources.
The intermediate ftlc-ruby has only the core and encodings. The archive
contains native-ruby and its matching libraries.
