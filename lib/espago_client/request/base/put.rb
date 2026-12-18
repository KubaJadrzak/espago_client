# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # @abstract
    class Base::Put < Base
      RequestBody = type_member { { upper: T.nilable(Shale::Mapper) } }
      ResponseType = type_member { { upper: Response[T.untyped] } }

      # @override
      #: -> Symbol
      def http_method = :put
    end
  end
end
