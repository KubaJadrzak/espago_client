# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # GET /api/clients/:id
      class Get < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response::Client } }

        #: (env: Env, client_id: String) -> void
        def initialize(env:, client_id:)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/clients/#{@client_id}"

        # @override
        #: (Connection::Result result) -> Response::Client
        def build_response(result) = Response::Client.new(result)
      end
    end
  end
end
