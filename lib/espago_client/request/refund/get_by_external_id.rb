# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Refund
      # Espago answers 404 with an empty body when no refund of the charge has the external id.
      class GetByExternalId < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response::Refund } }

        #: (env: Env, charge_id: String, external_id: String) -> void
        def initialize(env:, charge_id:, external_id:)
          @charge_id = path_segment(:charge_id, charge_id) #: String
          @external_id = path_segment(:external_id, external_id) #: String
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/charges/#{@charge_id}/refunds/external_id/#{@external_id}"

        # @override
        #: (Connection::Result result) -> Response::Refund
        def build_response(result) = Response::Refund.new(result)
      end
    end
  end
end
