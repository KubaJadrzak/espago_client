# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # GET /api/clients
      class List < Base::Get
        class Response < EspagoClient::Response
          Body = type_member { { fixed: Model::ClientList } }

          private

          # @override
          #: (String raw_body) -> Model::ClientList
          def parse_body(raw_body) = Model::ClientList.parse(raw_body)
        end

        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response } }

        #: (env: Env, ?page: Integer?, ?per: Integer?) -> void
        def initialize(env:, page: nil, per: nil)
          @page = page
          @per = per
          super(env:)
        end

        # @override
        #: -> String
        def path = 'api/clients'

        # @override
        #: -> Hash[Symbol, String | Integer]
        def query = { page: @page, per: @per }.compact

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
