require_relative "spin_weave/herbst"
require_relative "spin_weave/version"

# Writes Haml and Slim templates as ERB, for `road views` to compile. It runs on CRuby when an
# app is built and is never part of a native binary. Herbst does the conversion.
module SpinWeave
  # A template that cannot be written as ERB. The message starts with its path, and its line if known.
  class Error < StandardError; end

  # The ERB of a template. path names its language (.haml or .slim) and appears in errors.
  def self.to_erb(source, path)
    converter = converter_for(path)
    erb = Herbst::IdentityPrinter.print(converter.convert(source))
    # A warning is something the ERB does differently, or only inside Rails.
    raise Error, "#{path}: not exact without Rails (#{converter.warnings.join("; ")})" if converter.warnings.any?

    erb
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
  private_class_method :converter_for
end
