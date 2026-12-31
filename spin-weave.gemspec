require_relative "lib/spin_weave/version"

Gem::Specification.new do |spec|
  spec.name = "spin-weave"
  spec.version = SpinWeave::VERSION
  spec.authors = ["Ruby Spins contributors"]
  spec.homepage = "https://github.com/rubyspins/spin-weave"
  spec.summary = "Haml and Slim views, beside ERB, in Spin Road apps."
  spec.description = "Writes Haml and Slim templates as ERB when an app is built, so `road views` compiles all three " \
                     "into plain Ruby. Development only: a native binary contains none of it."
  spec.license = "MIT"
  spec.metadata = {
    "changelog_uri" => "#{spec.homepage}/blob/main/CHANGELOG.md",
    "source_code_uri" => spec.homepage,
    "rubygems_mfa_required" => "true"
  }
  spec.required_ruby_version = ">= 3.4"
  spec.files = Dir.glob("lib/**/*.rb", base: __dir__).sort + %w[CHANGELOG.md LICENSE LICENSE-herbst README.md]
  spec.require_paths = ["lib"]

  # Haml 7.5.1 reads nested hashes wrong with Prism 2. Herbst builds Herb's syntax tree, which changes between versions.
  spec.add_dependency "haml", "~> 7.5", ">= 7.5.2"
  spec.add_dependency "herb", "~> 0.12.0"
  spec.add_dependency "slim", "~> 5.2"
end
