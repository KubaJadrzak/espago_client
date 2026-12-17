# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # Espago replaces raw card data whole, so a new card needs all six CardData fields even if only one changed.
      class Update < Base::Put
        RequestBody = type_member { { fixed: Create::Body } }
        ResponseBody = type_member { { fixed: Model::Client } }

        #: (env: Env, client_id: String) { (Create::Body) -> void } -> void
        def initialize(env:, client_id:, &)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:, body: Create::Body.build(&))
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
