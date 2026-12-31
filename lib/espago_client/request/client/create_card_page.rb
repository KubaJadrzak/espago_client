# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # POST /api/clients/card_page
      class CreateCardPage < Base::Post
        class Body < Shale::Mapper
          include Shale::Builder

          attribute :client, Type::ClientReference, doc: 'Id of the client to store the card on, or details of a new client.'
          attribute :email, Shale::Type::String, doc: 'Where Espago emails the page link.'
          attribute :skip_email, Shale::Type::Boolean
          attribute :store, Shale::Type::String, doc: 'all (default) stores any card, recurring only a card fit for recurring payments.'
          attribute :check, Shale::Type::String, doc: 'nothing, or recurring to test the card for recurring payments. Defaults to recurring with automatic client authorization.'
          attribute :title, Shale::Type::String
          attribute :positive_url, Shale::Type::String
          attribute :negative_url, Shale::Type::String
        end

        class Response < EspagoClient::Response
          Body = type_member { { fixed: Model::ClientCardPage } }

          #: -> bool
          def card_page_created? = request_succeeded?

          private

          # @override
          #: (String raw_body) -> Model::ClientCardPage
          def parse_body(raw_body) = Model::ClientCardPage.parse(raw_body)
        end

        RequestBody = type_member { { fixed: Body } }
        ResponseType = type_member { { fixed: Response } }

        #: (env: Env) { (Body) -> void } -> void
        def initialize(env:, &)
          super(env:, body: Body.build(&))
        end

        # @override
        #: -> String
        def path = 'api/clients/card_page'

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
