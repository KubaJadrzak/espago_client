# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # GET /api/clients
      class List < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseBody = type_member { { fixed: Model::ClientList } }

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
        #: (String raw_body) -> Model::ClientList
        def parse_body(raw_body) = Model::ClientList.parse(raw_body)
      end
    end
  end
end
