# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # @abstract
    class Base < Shale::Type::Value
      class << self
        # @abstract
        #: -> T::Types::Base
        def return_type = super

        #: -> T::Types::Base
        def setter_type = return_type

        # @override
        #: (untyped value, **untyped) -> untyped
        def of_json(value, **) = parse(value)

        # @override
        #: (untyped value, **untyped) -> untyped
        def of_hash(value, **) = parse(value)

        # @override
        #: (untyped value, **untyped) -> untyped
        def as_json(value, **) = serialize(value)

        # @override
        #: (untyped value, **untyped) -> untyped
        def as_hash(value, **) = serialize(value)

        private

        # @abstract
        #: (untyped value) -> untyped
        def parse(value) = super

        #: (untyped value) -> untyped
        def serialize(value) = value
      end
    end
  end
end
