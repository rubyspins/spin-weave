Encoding.default_external = Encoding::UTF_8

require "minitest/autorun"
require "haml"
require "road"
require "road/template"
require "slim"
require_relative "../lib/spin-weave"
require_relative "samples"

class SpinWeaveTest < Minitest::Test
  Scope = Struct.new(:v)

  Samples::ALL.each do |source, language, values|
    values.each do |value|
      define_method("test_#{language}_#{source.inspect}_with_#{value.inspect}") do
        engine = language == :haml ? Haml::Template : Slim::Template
        expected = engine.new { source }.render(Scope.new(value))

        assert_equal page(expected), page(view(source, language).show(v: value))
      end
    end
  end

  def test_locals
    assert_equal "<%# locals: (title:, n: 1) %>\n<p><%= title %></p>\n", SpinWeave.to_erb("-# locals: (title:, n: 1)\n%p= title\n", "a.haml")
    assert_equal "<%# locals: (title:, n: 1) %>\n<p><%= title %></p>", SpinWeave.to_erb("/ locals: (title:, n: 1)\np = title\n", "a.slim")
  end

  def test_a_block_passed_to_another_view
    card = "<%== Views.card(title: t) do %>\n  <p>in</p>\n<% end %>"

    assert_equal card, SpinWeave.to_erb("!= Views.card(title: t) do\n  %p in", "a.haml").chomp
    assert_equal card, SpinWeave.to_erb("== Views.card(title: t) do\n  p in", "a.slim")
  end

  def test_utf8
    assert_includes SpinWeave.to_erb("%p 将棋", "a.haml"), "<p>将棋</p>"
    assert_includes SpinWeave.to_erb("p 将棋", "a.slim"), "<p>将棋</p>"
  end

  # Spinel runs a lambda assigned inside the expression that calls it wrong, without an error.
  def test_a_data_hash_assigns_its_lambda_first
    ["%p{data: {a: v}}", "%p{data: v}", "%p{aria: {a: v}}"].each { |source| assert_two_statements SpinWeave.to_erb(source, "a.haml") }
    ["p data=v", "p aria=v", "p data==v"].each { |source| assert_two_statements SpinWeave.to_erb(source, "a.slim") }
  end

  # Herbst may come to write the two statements itself, in parentheses or not.
  def test_knows_the_lambda_it_can_leave_alone
    lambda = "_herbst_expand = ->(name) { name }"
    assert_match SpinWeave::UNKNOWN_EXPAND, "<%== (#{lambda}).call(v) %>"
    refute_match SpinWeave::UNKNOWN_EXPAND, "<%== (#{lambda}; _herbst_expand.call(v)) %>"
  end

  def test_refuses_what_is_not_exact
    assert_refused("a/b.haml: not exact without Rails (line 2: ", "%b\n%p{**h}", "a/b.haml")
    assert_refused("a.haml: not exact without Rails (line 1: object references", "%p[post]", "a.haml")
    assert_refused("a.haml: line 1: the `:markdown` filter is not supported", ":markdown\n  # Hi", "a.haml")
  end

  def test_refuses_broken_templates
    assert_refused("a.haml: line 3: Inconsistent indentation", "%p\n    a\n  %b", "a.haml")
    assert_refused("a.slim: Expected closing delimiter", "p\n  a href=(", "a.slim")
    assert_refused("a.erb: not a .haml or .slim file", "x", "a.erb")
  end

  # `road views` finds this gem by itself.
  def test_road_compiles_all_three_together
    sources = { "layout.haml" => "-# locals: (title:)\n%title= title\n%main= yield", "list.erb" => "<%# locals: (names:) %>\n<% names.each do |n| %><%== Views.row(n: n) %><% end %>",
                "_row.slim" => "/ locals: (n:)\np = n" }
    views = Module.new
    views.module_eval(Road::Template.compile_sources(sources, "views", "Views"))
    html = views::Views.layout(title: "A & B") { views::Views.list(names: ["<x>", "y"]) }

    assert_equal "<title>A &amp; B</title><main><p>&lt;x&gt;</p><p>y</p></main>", page(html)
    error = assert_raises(ArgumentError) { Road::Template.compile_sources({ "a.haml" => ":markdown\n  x" }) }
    assert_equal "a.haml: line 1: the `:markdown` filter is not supported", error.message
  end

  def test_readme_example
    readme = File.read(File.expand_path("../README.md", __dir__))
    names = { "haml" => "layout.haml", "slim" => "_row.slim", "erb" => "index.erb" }
    sources = names.to_h { |language, name| [name, readme[/^```#{language}\n(.*?)^```/m, 1]] }
    views = Module.new
    views.module_eval(Road::Template.compile_sources(sources, "views", "Views"))
    posts = [Struct.new(:id, :title).new(7, "Tea & cake")]
    html = views::Views.layout(title: "Posts") { views::Views.index(posts:) }

    assert_equal '<!DOCTYPE html><html><head><title>Posts</title></head><body><ul><li><a href="/posts/7">Tea &amp; cake</a></li></ul></body></html>', page(html)
  end

  private

  def view(source, language)
    erb = "<%# locals: (v:) %>\n#{SpinWeave.to_erb(source, "a.#{language}")}"
    Module.new { module_eval(Road::Template.method_source("show", erb)) }
  end

  def assert_two_statements(erb)
    assert_includes erb, "; _herbst_expand.call("
    refute_match SpinWeave::UNKNOWN_EXPAND, erb
  end

  def assert_refused(message, source, path)
    error = assert_raises(SpinWeave::Error) { SpinWeave.to_erb(source, path) }

    assert_operator error.message, :start_with?, message
  end

  # Without what a browser reads as nothing: space between tags, and how an empty attribute
  # (title="") and a void element (<input />) are spelled.
  def page(html) = html.gsub(/\s+/, " ").gsub(/>\s+/, ">").gsub(/\s+</, "<").gsub('=""', "").gsub(%r{ ?/>}, ">").strip
end
