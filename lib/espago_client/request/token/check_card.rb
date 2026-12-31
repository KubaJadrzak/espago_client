# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Token
      # Fills card_type, country, currency and bank of the token's card. Espago enables it per merchant account and answers 403 otherwise.
      class CheckCard < Base::Post
        class Response < EspagoClient::Response
          Body = type_member { { fixed: Model::Token } }

          #: -> bool
          def card_checked? = request_succeeded?

          private

          # @override
          #: (String raw_body) -> Model::Token
          def parse_body(raw_body) = Model::Token.parse(raw_body)
        end

        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response } }

        #: (env: Env, token_id: String) -> void
        def initialize(env:, token_id:)
          @token_id = path_segment(:token_id, token_id) #: String
          super(env:, body: nil)
        end

        # @override
        #: -> String
        def path = "api/tokens/#{@token_id}/check_type"

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
