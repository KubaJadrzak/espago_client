# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A point in time: a Time in Ruby, integer Unix seconds in JSON.
    class EpochTime < Base
      class << self
        # @override
        #: -> T::Types::Base
        def return_type = T::Utils.coerce(T.nilable(Time))

        # @override
        #: -> T::Types::Base
        def setter_type = T::Utils.coerce(T.nilable(T.any(Time, Integer)))

        # @override
        #: (untyped value) -> Time?
        def cast(value)
          case value
          when nil, Time then value
          when Integer then Time.at(value)
          else raise ArgumentError, "can't convert #{value.class} into a time"
          end
        end

        private

        # @override
        #: (untyped value) -> Time?
        def parse(value)
          case value
          when nil then nil
          when Integer then Time.at(value)
          else raise ParseError, "expected Unix seconds, got #{value.inspect}"
          end
        end

        # @override
        #: (Time value) -> Integer
        def serialize(value) = value.to_i
      end
    end
  end
end
