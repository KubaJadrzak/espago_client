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

        class Response < EspagoClient::Response::Client
          Body = type_member { { fixed: Model::Client } }

          #: -> bool
          def client_created? = request_succeeded?
        end

        RequestBody = type_member { { fixed: Body } }
        ResponseType = type_member { { fixed: Response } }

        #: (env: Env) { (Body) -> void } -> void
        def initialize(env:, &)
          super(env:, body: Body.build(&))
        end

        # @override
        #: -> String
        def path = 'api/clients'

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
