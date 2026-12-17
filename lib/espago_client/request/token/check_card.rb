# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Token
      # Fills card_type, country, currency and bank of the token's card. Espago enables it per merchant account and answers 403 otherwise.
      class CheckCard < Base::Post
        RequestBody = type_member { { fixed: NilClass } }
        ResponseBody = type_member { { fixed: Model::Token } }

        #: (env: Env, token_id: String) -> void
        def initialize(env:, token_id:)
          @token_id = path_segment(:token_id, token_id) #: String
          super(env:, body: nil)
        end

        # @override
        #: -> String
        def path = "api/tokens/#{@token_id}/check_type"

        # @override
        #: (String raw_body) -> Model::Token
        def parse_body(raw_body) = Model::Token.parse(raw_body)
      end
    end
  end
end
