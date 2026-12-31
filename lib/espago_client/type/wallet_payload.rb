# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A wallet payload as Espago takes it: the encrypted token Base64-encoded, or the decrypted Hash only a PCI DSS certified merchant may send.
    class WalletPayload < Base
      class << self
        # @override
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(T.any(String, T::Hash[T.untyped, T.untyped])))

        # @override
        #: (untyped value) -> (String | Hash[untyped, untyped])?
        def cast(value)
          case value
          when nil, String, Hash then value
          else raise ArgumentError, "can't convert #{value.class} into a wallet payload"
          end
        end

        private

        # @override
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
