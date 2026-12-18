# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Refund
      # GET /api/charges/:charge_id/refunds
      class List < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response[Model::RefundList] } }

        #: (env: Env, charge_id: String, ?page: Integer?, ?per: Integer?) -> void
        def initialize(env:, charge_id:, page: nil, per: nil)
          @charge_id = path_segment(:charge_id, charge_id) #: String
          @page = page
          @per = per
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/charges/#{@charge_id}/refunds"

        # @override
        #: -> Hash[Symbol, String | Integer]
        def query = { page: @page, per: @per }.compact

        # @override
        #: (Connection::Result result) -> Response[Model::RefundList]
        def build_response(result) = Response[Model::RefundList].new(result, ->(raw_body) { Model::RefundList.parse(raw_body) })
      end
    end
  end
end
