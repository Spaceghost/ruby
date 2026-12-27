require "fileutils"
dir = Gem.default_specifications_dir
FileUtils.mkdir_p(dir)
Dir.chdir(ENV.fetch("S")) do
  paths = Dir["lib/*.gemspec", "lib/*/*.gemspec",
              "ext/{date,digest,etc,fcntl,json,psych,stringio,strscan,zlib,io/console,io/nonblock,io/wait}/*.gemspec"]
  paths.each do |path|
    spec = Gem::Specification.load(File.expand_path(path)) or abort path
    # The standalone gemspecs can pick up unrelated files via git ls-files.
    base = File.basename(path, ".gemspec").tr("-", "/")
    lib = path.start_with?("ext/") ? File.join(File.dirname(path), "lib") : "lib"
    spec.files = Dir.glob("{#{base}.rb,#{base}/**/*.rb}", base: lib).map { |f| "lib/#{f}" }
    spec.files << "lib/#{base}.so" if path.start_with?("ext/") && !%w[io/wait json date].include?(base)
    spec.files << "lib/date_core.so" if base == "date"
    spec.files.concat(%w[lib/json/ext/parser.so lib/json/ext/generator.so]) if base == "json"
    File.write(File.join(dir, "#{spec.full_name}.gemspec"), spec.to_ruby)
  end
end
