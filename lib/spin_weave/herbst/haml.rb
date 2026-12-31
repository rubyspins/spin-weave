require "haml"

module SpinWeave
  module Herbst
    module Haml
      NESTED_HASHES = "{a: {b: 1}, c: d {}}" #: String

      #: () -> void
      def self.check_parser!
        tag = ::Haml::Parser.new({}).call("%p#{NESTED_HASHES}").children.first
        return if tag && tag.value[:dynamic_attributes].old == NESTED_HASHES

        raise Herbst::Error, "Haml #{::Haml::VERSION} can't parse nested attribute hashes with Prism #{Prism::VERSION}. Update the haml gem to 7.5.2 or later."
      end
    end
  end
end

require_relative "haml/attributes"
require_relative "haml/filters"
require_relative "haml/converter"
