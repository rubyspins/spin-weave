source "https://rubygems.org"

gemspec

# Our fork: Marco Roth's open pull requests, and marcoroth/herbst#31.
gem "herbst", git: "https://github.com/shogi-dojo/herbst.git", branch: "spin"
gem "minitest"
# The tests compile what spin-weave writes as an app does. SPIN_ROAD is a checkout to use instead.
gem "spin-road", **(ENV["SPIN_ROAD"] ? { path: ENV["SPIN_ROAD"] } : { git: "https://github.com/rubyspins/spin-road.git", branch: "main" })

# bin/lint
group :lint do
  gem "spin-lint", "~> 0.3", require: false
end
