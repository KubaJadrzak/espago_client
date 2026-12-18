# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # GET /api/clients
      class List < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response[Model::ClientList] } }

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
        #: (Connection::Result result) -> Response[Model::ClientList]
        def build_response(result) = Response[Model::ClientList].new(result, ->(raw_body) { Model::ClientList.parse(raw_body) })
      end
    end
  end
end
