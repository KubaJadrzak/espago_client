# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # @abstract
    class IdOrModel < Base
      class << self
        # @override
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(T.any(String, model)))

        # @override
        #: (untyped value) -> (String | Model::Base)?
        def cast(value)
          case value
          when nil, String, model then value
          else raise ArgumentError, "can't convert #{value.class} into a #{noun}"
          end
        end

        private

        # @abstract
        #: -> singleton(Model::Base)
        def model = super

        # @abstract
        #: -> String
        def noun = super

        # @override
        #: (untyped value) -> (String | Model::Base)?
        def parse(value)
          case value
          when nil, String then value
          when Hash then model.from_hash(value)
          else raise ParseError, "expected a #{noun}, got #{value.class}"
          end
        end

        # @override
        #: ((String | Model::Base)? value) -> (String | Hash[String, untyped])?
        def serialize(value) = value.is_a?(model) ? value.to_hash : value
      end
    end
  end
end
