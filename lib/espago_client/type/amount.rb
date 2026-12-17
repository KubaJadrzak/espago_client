# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A money amount: a BigDecimal in Ruby, a string with at least two decimals in JSON, such as `"10.50"`.
    # It never rounds, so an amount with more than two decimals goes out as given and Espago rejects it.
    class Amount < Shale::Type::Value
      class << self
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(BigDecimal))

        #: -> T::Types::Base
        def setter_type = T::Utils.coerce(T.nilable(T.any(BigDecimal, Integer, String)))

        #: (untyped value) -> BigDecimal?
        def cast(value)
          case value
          when nil, BigDecimal then value
          when Integer, String then BigDecimal(value)
          when Float then BigDecimal(value.to_s)
          else raise ArgumentError, "can't convert #{value.class} into an amount"
          end
        end

        #: (untyped value, **untyped) -> BigDecimal?
        def of_json(value, **) = parse(value)

        #: (untyped value, **untyped) -> BigDecimal?
        def of_hash(value, **) = parse(value)

        #: (BigDecimal value, **untyped) -> String
        def as_json(value, **) = format_amount(value)

        #: (BigDecimal value, **untyped) -> String
        def as_hash(value, **) = format_amount(value)

        private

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

        #: (BigDecimal value) -> String
        def format_amount(value)
          whole, fraction = value.to_s('F').split('.', 2)
          "#{whole}.#{fraction.to_s.ljust(2, '0')}"
        end
      end
    end
  end
end
