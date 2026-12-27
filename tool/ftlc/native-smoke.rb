require "rubygems"
require "bundler"
require "socket"
require "io/console"
require "json"
require "yaml"
require "zlib"
require "date"
require "stringio"
require "strscan"
require "digest/sha2"
raise unless Date.iso8601("2024-02-29").leap?
raise unless StringScanner.new("42").scan(/\d+/) == "42"
raise unless Digest::SHA256.hexdigest("abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
data = {"answer" => 42}
raise unless JSON.parse(JSON.generate(data)) == data
raise unless YAML.safe_load(YAML.dump(data)) == data
buf = StringIO.new
gzip = Zlib::GzipWriter.new(buf)
gzip.write("ruby")
gzip.finish
buf.rewind
raise unless Zlib::GzipReader.new(buf).read == "ruby"
a, b = Socket.pair(:UNIX, :STREAM, 0)
a.write("abc")
raise unless b.read(3) == "abc"
a.close
b.close
require "rbconfig/sizeof"
require "ripper"
require "ruby/prism"
raise unless RbConfig::SIZEOF.fetch("void*") == 8
raise unless Ripper.sexp("6*7").first == :program
raise unless Ruby::Prism.parse("6*7").success?
require "rubygems/security"
%w[SHA256 SHA384 SHA512].each do |name|
  digest = Gem::Security.create_digest(name)
  raise unless digest.hexdigest("abc") == Digest.const_get(name).hexdigest("abc")
end
puts "native smoke passed, RubyGems #{Gem::VERSION}, Bundler #{Bundler::VERSION}"
