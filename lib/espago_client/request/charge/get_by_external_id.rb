# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      class GetByExternalId < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response::Charge } }

        #: (env: Env, external_id: String) -> void
        def initialize(env:, external_id:)
          @external_id = path_segment(:external_id, external_id) #: String
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/charges/external_id/#{@external_id}"

        # @override
        #: (Connection::Result result) -> Response::Charge
        def build_response(result) = Response::Charge.new(result)
      end
    end
  end
end
