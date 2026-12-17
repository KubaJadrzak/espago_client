# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # GET /api/clients/:id
      class Get < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseBody = type_member { { fixed: Model::Client } }

        #: (env: Env, client_id: String) -> void
        def initialize(env:, client_id:)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/clients/#{@client_id}"

        # @override
        #: (String raw_body) -> Model::Client
        def parse_body(raw_body) = Model::Client.parse(raw_body)
      end
    end
  end
end
