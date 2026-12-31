source "https://rubygems.org"

gemspec

gem "minitest"
# The tests compile what spin-weave writes as an app does. SPIN_ROAD is a checkout to use instead.
gem "spin-road", **(ENV["SPIN_ROAD"] ? { path: ENV["SPIN_ROAD"] } : { git: "https://github.com/rubyspins/spin-road.git", branch: "main" })

# bin/lint
group :lint do
  gem "spin-lint", "~> 0.3", require: false
end
