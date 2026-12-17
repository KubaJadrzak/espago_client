# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A card as Espago takes it: a token id, or the raw card data only a PCI DSS certified merchant may send.
    class CardPayload < Shale::Type::Value
      class << self
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(T.any(String, Model::CardData)))

        #: -> T::Types::Base
        def setter_type = T::Utils.coerce(T.nilable(T.any(String, Model::CardData)))

        #: (untyped value) -> (String | Model::CardData)?
        def cast(value)
          case value
          when nil, String, Model::CardData then value
          else raise ArgumentError, "can't convert #{value.class} into a card"
          end
        end

        #: (untyped value, **untyped) -> (String | Model::CardData)?
        def of_json(value, **) = parse(value)

        #: (untyped value, **untyped) -> (String | Model::CardData)?
        def of_hash(value, **) = parse(value)

        #: (String | Model::CardData value, **untyped) -> untyped
        def as_json(value, **) = value.is_a?(Model::CardData) ? Model::CardData.as_json(value) : value

        #: (String | Model::CardData value, **untyped) -> untyped
        def as_hash(value, **) = value.is_a?(Model::CardData) ? Model::CardData.as_hash(value) : value

        private

        #: (untyped value) -> (String | Model::CardData)?
        def parse(value)
          case value
          when nil, String then value
          when Hash then Model::CardData.of_hash(value)
          else raise ParseError, "expected a card, got #{value.class}"
          end
        end
      end
    end
  end
end
