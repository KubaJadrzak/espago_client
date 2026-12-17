# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A JSON object passed through unchanged, such as a Google Pay or Apple Pay payload.
    class Json < Shale::Type::Value
      class << self
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(T::Hash[T.untyped, T.untyped]))

        #: -> T::Types::Base
        def setter_type = T::Utils.coerce(T.nilable(T::Hash[T.untyped, T.untyped]))

        #: (untyped value) -> Hash[untyped, untyped]?
        def cast(value)
          return value if value.nil? || value.is_a?(Hash)

          raise ArgumentError, "can't convert #{value.class} into a JSON object"
        end

        #: (untyped value, **untyped) -> Hash[untyped, untyped]?
        def of_json(value, **) = parse(value)

        #: (untyped value, **untyped) -> Hash[untyped, untyped]?
        def of_hash(value, **) = parse(value)

        private

        #: (untyped value) -> Hash[untyped, untyped]?
        def parse(value)
          return value if value.nil? || value.is_a?(Hash)

          raise ParseError, "expected a JSON object, got #{value.class}"
        end
      end
    end
  end
end
