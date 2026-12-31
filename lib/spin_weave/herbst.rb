# What spin-weave uses of Herbst 0.2.0 by Marco Roth (MIT, herbst/LICENSE.txt), copied from
# github.com/shogi-dojo/herbst, branch spin, at e3e101b: his open pull requests and
# marcoroth/herbst#31. Left out: its command line, round-trip check and formatter.
module SpinWeave
  module Herbst
    class Error < StandardError; end

    class UnsupportedError < Error
      attr_reader :line

      def initialize(message, line = nil)
        @line = line

        super(line ? "line #{line}: #{message}" : message)
      end
    end
  end
end

require_relative "herbst/builder"
require_relative "herbst/identity_printer"
require_relative "herbst/converter"
require_relative "herbst/haml"
require_relative "herbst/slim"
