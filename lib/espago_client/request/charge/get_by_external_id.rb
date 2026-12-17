# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      # Espago answers 404 with an empty body when no charge has the external_id.
      class GetByExternalId < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseBody = type_member { { fixed: Model::Charge } }

        #: (env: Env, external_id: String) -> void
        def initialize(env:, external_id:)
          @external_id = path_segment(:external_id, external_id) #: String
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/charges/external_id/#{@external_id}"

        # @override
        #: (String raw_body) -> Model::Charge
        def parse_body(raw_body) = Model::Charge.parse(raw_body)
      end
    end
  end
end
