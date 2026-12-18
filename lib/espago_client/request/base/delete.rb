# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # @abstract
    class Base::Delete < Base
      RequestBody = type_member { { fixed: NilClass } }
      ResponseType = type_member { { upper: Response[T.untyped] } }

      #: (env: Env) -> void
      def initialize(env:)
        super(env:, body: nil)
      end

      # @override
      #: -> Symbol
      def http_method = :delete
    end
  end
end
