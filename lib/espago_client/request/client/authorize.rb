# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # Espago reserves and releases a small amount to check the stored card. The result is in card.authorized.
      class Authorize < Base::Post
        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response::Client } }

        #: (env: Env, client_id: String) -> void
        def initialize(env:, client_id:)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:, body: nil)
        end

        # @override
        #: -> String
        def path = "api/clients/#{@client_id}/authorize"

        # @override
        #: (Connection::Result result) -> Response::Client
        def build_response(result) = Response::Client.new(result)
      end
    end
  end
end
