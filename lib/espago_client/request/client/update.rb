# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # Espago replaces raw card data whole, so a new card needs all six CardData fields even if only one changed.
      class Update < Base::Put
        class Response < EspagoClient::Response::Client
          Body = type_member { { fixed: Model::Client } }

          #: -> bool
          def client_updated? = request_succeeded?
        end

        RequestBody = type_member { { fixed: Create::Body } }
        ResponseType = type_member { { fixed: Response } }

        #: (env: Env, client_id: String) { (Create::Body) -> void } -> void
        def initialize(env:, client_id:, &)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:, body: Create::Body.build(&))
        end

        # @override
        #: -> String
        def path = "api/clients/#{@client_id}"

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
