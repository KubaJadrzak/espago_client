# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A client as a card page takes it: an existing client's id, or the details of a client to create.
    class ClientReference < Shale::Type::Value
      class << self
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(T.any(String, Model::ClientDetails)))

        #: -> T::Types::Base
        def setter_type = T::Utils.coerce(T.nilable(T.any(String, Model::ClientDetails)))

        #: (untyped value) -> (String | Model::ClientDetails)?
        def cast(value)
          case value
          when nil, String, Model::ClientDetails then value
          else raise ArgumentError, "can't convert #{value.class} into a client"
          end
        end

        #: (untyped value, **untyped) -> (String | Model::ClientDetails)?
        def of_json(value, **) = parse(value)

        #: (untyped value, **untyped) -> (String | Model::ClientDetails)?
        def of_hash(value, **) = parse(value)

        #: (String | Model::ClientDetails value, **untyped) -> untyped
        def as_json(value, **) = value.is_a?(Model::ClientDetails) ? Model::ClientDetails.as_json(value) : value

        #: (String | Model::ClientDetails value, **untyped) -> untyped
        def as_hash(value, **) = value.is_a?(Model::ClientDetails) ? Model::ClientDetails.as_hash(value) : value

        private

        #: (untyped value) -> (String | Model::ClientDetails)?
        def parse(value)
          case value
          when nil, String then value
          when Hash then Model::ClientDetails.of_hash(value)
          else raise ParseError, "expected a client, got #{value.class}"
          end
        end
      end
    end
  end
end
