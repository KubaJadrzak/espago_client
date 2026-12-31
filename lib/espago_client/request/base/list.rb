# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # @abstract
    class Base::List < Base::Get
      RequestBody = type_member { { fixed: NilClass } }
      ResponseType = type_member { { upper: Response[T.untyped] } }

      #: (env: Env, ?page: Integer?, ?per: Integer?) -> void
      def initialize(env:, page: nil, per: nil)
        @page = page #: Integer?
        @per = per #: Integer?
        super(env:)
      end

      # @override
      #: -> Hash[Symbol, String | Integer]
      def query = { page: @page, per: @per }.compact
    end
  end
end
