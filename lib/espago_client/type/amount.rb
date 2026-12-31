# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    class Amount < Base
      class << self
        # @override
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(BigDecimal))

        # @override
        #: -> T::Types::Base
        def setter_type = T::Utils.coerce(T.nilable(T.any(BigDecimal, Integer, String)))

        # @override
        #: (untyped value) -> BigDecimal?
        def cast(value)
          case value
          when nil, BigDecimal then value
          when Integer, String then BigDecimal(value)
          when Float then BigDecimal(value.to_s)
          else raise ArgumentError, "can't convert #{value.class} into an amount"
          end
        end

        private

        # @override
        #: (untyped value) -> BigDecimal?
        def parse(value)
          case value
          when nil then nil
          when String, Integer then BigDecimal(value)
          when Float then BigDecimal(value.to_s)
          else raise ParseError, "expected an amount, got #{value.class}"
          end
        rescue ArgumentError
          raise ParseError, "expected an amount, got #{value.inspect}"
        end

        # Never rounds, so that Espago rejects an amount with more than two decimals instead of charging a different one.
        # @override
        #: (BigDecimal value) -> String
        def serialize(value)
          whole, fraction = value.to_s('F').split('.', 2)
          "#{whole}.#{fraction.to_s.ljust(2, '0')}"
        end
      end
    end
  end
end
