#!/bin/sh
# Run against an extracted package, using only an isolated local gem.
set -eu
root=$(cd "$1" && pwd)
home=$(mktemp -d "${TMPDIR:?}/ftlc-gem.XXXXXX")
export HOME="$home" GEM_HOME="$home/gems" GEM_PATH="$home/gems" PATH="$root/bin:$PATH"
cd "$home"
mkdir lib
echo 'module FtlcDemo; ANSWER = 42; end' >lib/ftlc_demo.rb
cat >ftlc_demo.gemspec <<'RB'
Gem::Specification.new do |s|
  s.name = "ftlc_demo"
  s.version = "0.1.0"
  s.authors = ["Demo"]
  s.required_ruby_version = ">= 3.0"
  s.summary = "Local installation test"
  s.license = "MIT"
  s.homepage = "https://example.org"
  s.files = ["lib/ftlc_demo.rb"]
end
RB
gem build ftlc_demo.gemspec
gem install --local --no-document ./ftlc_demo-0.1.0.gem
mkdir app
cd app
echo 'gem "ftlc_demo", "0.1.0"' >Gemfile
bundle install --local
bundle exec ruby -rftlc_demo -e 'raise unless FtlcDemo::ANSWER == 42; puts "bundle exec passed"'
