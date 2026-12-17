# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # POST /api/clients
      class Create < Base::Post
        class Body < Shale::Mapper
          include Shale::Builder

          attribute :description, Shale::Type::String
          attribute :email, Shale::Type::String
          attribute :card, Type::CardPayload, doc: 'Card token (cc_...), or raw card data from a PCI DSS certified merchant.'
          attribute :eisop_token, Model::EisopToken, doc: 'Elavon EISOP token to store in place of a card.'
          attribute :network_token, Model::NetworkTokenData, doc: 'Network token to store in place of a card.'
        end

        RequestBody = type_member { { fixed: Body } }
        ResponseBody = type_member { { fixed: Model::Client } }

        #: (env: Env) { (Body) -> void } -> void
        def initialize(env:, &)
          super(env:, body: Body.build(&))
        end

        # @override
        #: -> String
        def path = 'api/clients'

        # @override
        #: (String raw_body) -> Model::Client
        def parse_body(raw_body) = Model::Client.parse(raw_body)
      end
    end
  end
end
