# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Json
    class << self
      #: (String raw) -> Hash[String, untyped]
      def parse_object(raw)
        parsed = JSON.parse(raw)
        raise ParseError, "expected a JSON object, got #{parsed.class}" unless parsed.is_a?(Hash)

        parsed
      rescue JSON::ParserError => e
        raise ParseError, e.message
      end
    end
  end
end
