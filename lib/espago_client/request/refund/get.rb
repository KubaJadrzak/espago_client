# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Refund
      # GET /api/charges/:charge_id/refunds/:refund_id
      class Get < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response::Refund } }

        #: (env: Env, charge_id: String, refund_id: String) -> void
        def initialize(env:, charge_id:, refund_id:)
          @charge_id = path_segment(:charge_id, charge_id) #: String
          @refund_id = path_segment(:refund_id, refund_id) #: String
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/charges/#{@charge_id}/refunds/#{@refund_id}"

        # @override
        #: (Connection::Result result) -> Response::Refund
        def build_response(result) = Response::Refund.new(result)
      end
    end
  end
end
