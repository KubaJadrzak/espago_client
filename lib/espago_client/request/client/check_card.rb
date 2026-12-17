# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # Fills card_type, country, currency and bank of the client's card. Espago enables it per merchant account and answers 403 otherwise.
      class CheckCard < Base::Post
        RequestBody = type_member { { fixed: NilClass } }
        ResponseBody = type_member { { fixed: Model::Client } }

        #: (env: Env, client_id: String) -> void
        def initialize(env:, client_id:)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:, body: nil)
        end

        # @override
        #: -> String
        def path = "api/clients/#{@client_id}/check_type"

        # @override
        #: (String raw_body) -> Model::Client
        def parse_body(raw_body) = Model::Client.parse(raw_body)
      end
    end
  end
end
