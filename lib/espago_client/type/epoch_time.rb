# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A point in time: a Time in Ruby, integer Unix seconds in JSON.
    class EpochTime < Shale::Type::Value
      class << self
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(Time))

        #: -> T::Types::Base
        def setter_type = T::Utils.coerce(T.nilable(T.any(Time, Integer)))

        #: (untyped value) -> Time?
        def cast(value)
          case value
          when nil, Time then value
          when Integer then Time.at(value)
          else raise ArgumentError, "can't convert #{value.class} into a time"
          end
        end

        #: (untyped value, **untyped) -> Time?
        def of_json(value, **) = parse(value)

        #: (untyped value, **untyped) -> Time?
        def of_hash(value, **) = parse(value)

        #: (Time value, **untyped) -> Integer
        def as_json(value, **) = value.to_i

        #: (Time value, **untyped) -> Integer
        def as_hash(value, **) = value.to_i

        private

        #: (untyped value) -> Time?
        def parse(value)
          case value
          when nil then nil
          when Integer then Time.at(value)
          else raise ParseError, "expected Unix seconds, got #{value.inspect}"
          end
        end
      end
    end
  end
end
