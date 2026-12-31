# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module DccRates
      # GET /api/dcc/rates
      class Get < Base::Get
        class Response < EspagoClient::Response
          Body = type_member { { fixed: Model::DccRates } }

          private

          # @override
          #: (String raw_body) -> Model::DccRates
          def parse_body(raw_body) = Model::DccRates.parse(raw_body)
        end

        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response } }

        # @override
        #: -> String
        def path = 'api/dcc/rates'

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
