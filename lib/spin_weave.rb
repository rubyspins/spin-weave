require "herbst"
require_relative "spin_weave/version"

# Writes Haml and Slim templates as ERB, for `road views` to compile. It runs on CRuby when an
# app is built and is never part of a native binary. Herbst does the conversion.
module SpinWeave
  # A template that cannot be written as ERB. The message starts with its path, and its line if known.
  class Error < StandardError; end

  # Herbst writes `data: { a: value }` with a lambda that calls itself, assigned inside the
  # expression that calls it: `(expand = ->(…) { … }).call(…)`. Spinel runs that wrong and says
  # nothing, but runs `expand = ->(…) { … }; expand.call(…)` right.
  EXPAND_CALL = /\(_herbst_expand = (->\(name, value\) \{ .+? : (?:value \? \[\[name, value\]\] : \[\]|\[\[name, value\]\]) \})\)\.call\(/
  # The lambda in parentheses, not followed by a statement of its own that calls it.
  UNKNOWN_EXPAND = /\(_herbst_expand = ->(?!.+?\}; _herbst_expand\.call\()/

  # The ERB of a template. path names its language (.haml or .slim) and appears in errors.
  def self.to_erb(source, path)
    converter = converter_for(path)
    # format: true, Herbst's default, starts npx for every template.
    erb = Herbst::Printer.print(converter.convert(source), format: false)
    # A warning is something the ERB does differently, or only inside Rails.
    raise Error, "#{path}: not exact without Rails (#{converter.warnings.join("; ")})" if converter.warnings.any?

    in_two_statements(erb, path)
  rescue Herbst::Error => e
    raise Error, "#{path}: #{e.message}"
  end

  def self.converter_for(path)
    case File.extname(path)
    when ".haml" then Herbst::Haml::Converter.new
    when ".slim" then Herbst::Slim::Converter.new
    else raise Error, "#{path}: not a .haml or .slim file"
    end
  end

  def self.in_two_statements(erb, path)
    rewritten = erb.gsub(EXPAND_CALL) { "_herbst_expand = #{Regexp.last_match(1)}; _herbst_expand.call(" }
    raise Error, "#{path}: spin-weave does not know this Herbst version's code for a data or aria hash" if rewritten.match?(UNKNOWN_EXPAND)

    rewritten
  end
  private_class_method :converter_for, :in_two_statements
end
