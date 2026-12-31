# Templates that read one local, v, and the values to try. The tests render them with Haml and
# Slim themselves; bin/native-check renders the same ones as a native binary.
module Samples
  VALUES = [nil, true, false, "", "x", "a<b & 'c' \"d\"", 3, ["a", nil, "b"], { "b" => 1, c_d: "<", e: { f: true, g: nil } }].freeze
  # A Hash or Array as text is Ruby's inspect, which is nobody's page.
  PLAIN = VALUES.grep_v(Hash).grep_v(Array).freeze
  HASHES = VALUES.grep(Hash).freeze

  ALL = [
    ["%p= v", :haml, PLAIN],
    ["!= v", :haml, PLAIN],
    ["%p a \#{v} b", :haml, PLAIN],
    ["%p{title: v}", :haml, PLAIN],
    ["%a{href: \"/x/\#{v}\"} go", :haml, PLAIN],
    ["%p{class: v}", :haml, VALUES - HASHES],
    [".a{class: v}", :haml, VALUES - HASHES],
    [".a{class: [v, \"z\"]}", :haml, VALUES - HASHES],
    ["%p{id: v}", :haml, VALUES - HASHES],
    ["%input{disabled: v, type: \"text\"}", :haml, PLAIN],
    ["%p{data: {a: v}}", :haml, VALUES],
    ["%p{data: v}", :haml, VALUES],
    ["%p{aria: {label: v}}", :haml, VALUES],
    ["%p{**v}", :haml, HASHES],
    [".a#b{v, title: \"t\"}", :haml, [{ class: %w[c a], id: "d", title: "<" }, { "data" => { x_y: true } }, {}]],
    ["%input{{type: \"radio\"}, v ? {checked: true} : {}}", :haml, PLAIN],
    ["%ul\n  - [1, 2].each do |i|\n    %li= i\n  - if v\n    %li yes\n  - else\n    %li no", :haml, PLAIN],
    ["- case v\n- when \"x\"\n  %b x\n- else\n  %i other", :haml, PLAIN],
    ["= \"yes\" if v", :haml, PLAIN],
    [":javascript\n  let a = \"\#{v}\";", :haml, PLAIN],
    ["%p>= v", :haml, PLAIN],
    ["-# a note\n%p shown", :haml, [nil]],
    ["!!! 5\n%html\n  %body text", :haml, [nil]],
    ["p = v", :slim, PLAIN],
    ["== v", :slim, PLAIN],
    ["p a \#{v} b", :slim, PLAIN],
    ["p title=v", :slim, PLAIN],
    ["a href=\"/x/\#{v}\" go", :slim, PLAIN],
    ["p class=v", :slim, VALUES - HASHES],
    [".a class=v", :slim, VALUES - HASHES],
    ["input disabled=v type=\"text\"", :slim, PLAIN],
    ["p data-a=v", :slim, PLAIN],
    ["p data=v", :slim, HASHES],
    ["p *v", :slim, HASHES],
    ["ul\n  - [1, 2].each do |i|\n    li = i\n  - if v\n    li yes\n  - else\n    li no", :slim, PLAIN],
    ["- case v\n- when \"x\"\n  b x\n- else\n  i other", :slim, PLAIN],
    ["= \"yes\" if v", :slim, PLAIN],
    ["/ a note\np shown", :slim, [nil]],
    ["doctype html\nhtml\n  body text", :slim, [nil]]
  ].freeze
end
