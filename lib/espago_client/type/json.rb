# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A JSON object passed through unchanged, such as the 3-D Secure redirect form.
    class Json < Base
      class << self
        # @override
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(T::Hash[T.untyped, T.untyped]))

        # @override
        #: (untyped value) -> Hash[untyped, untyped]?
        def cast(value)
          case value
          when nil, Hash then value
          else raise ArgumentError, "can't convert #{value.class} into a JSON object"
          end
        end

        private

        # @override
        #: (untyped value) -> Hash[untyped, untyped]?
        def parse(value)
          case value
          when nil, Hash then value
          else raise ParseError, "expected a JSON object, got #{value.class}"
          end
        end
      end
    end
  end
end
