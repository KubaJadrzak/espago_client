# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A wallet payload as Espago takes it: the encrypted token Base64-encoded, or the decrypted Hash only a PCI DSS certified merchant may send.
    class WalletPayload < Shale::Type::Value
      class << self
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(T.any(String, T::Hash[T.untyped, T.untyped])))

        #: -> T::Types::Base
        def setter_type = T::Utils.coerce(T.nilable(T.any(String, T::Hash[T.untyped, T.untyped])))

        #: (untyped value) -> (String | Hash[untyped, untyped])?
        def cast(value)
          case value
          when nil, String, Hash then value
          else raise ArgumentError, "can't convert #{value.class} into a wallet payload"
          end
        end

        #: (untyped value, **untyped) -> (String | Hash[untyped, untyped])?
        def of_json(value, **) = parse(value)

        #: (untyped value, **untyped) -> (String | Hash[untyped, untyped])?
        def of_hash(value, **) = parse(value)

        private

        #: (untyped value) -> (String | Hash[untyped, untyped])?
        def parse(value)
          case value
          when nil, String, Hash then value
          else raise ParseError, "expected a wallet payload, got #{value.class}"
          end
        end
      end
    end
  end
end
