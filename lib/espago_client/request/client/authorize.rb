# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # Espago reserves and releases a small amount to check the stored card. The result is in card.authorized.
      class Authorize < Base::Post
        RequestBody = type_member { { fixed: NilClass } }
        ResponseBody = type_member { { fixed: Model::Client } }

        #: (env: Env, client_id: String) -> void
        def initialize(env:, client_id:)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:, body: nil)
        end

        # @override
        #: -> String
        def path = "api/clients/#{@client_id}/authorize"

        # @override
        #: (String raw_body) -> Model::Client
        def parse_body(raw_body) = Model::Client.parse(raw_body)
      end
    end
  end
end
