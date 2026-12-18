# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # Fills card_type, country, currency and bank of the client's card. Espago enables it per merchant account and answers 403 otherwise.
      class CheckCard < Base::Post
        class Response < EspagoClient::Response::Client
          Body = type_member { { fixed: Model::Client } }

          #: -> bool
          def card_checked? = request_succeeded?
        end

        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response } }

        #: (env: Env, client_id: String) -> void
        def initialize(env:, client_id:)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:, body: nil)
        end

        # @override
        #: -> String
        def path = "api/clients/#{@client_id}/check_type"

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
