# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Response::Client < Response
    Body = type_member { { fixed: Model::Client } }

    #: -> bool
    def client_not_found? = not_found?

    #: -> bool
    def card_authorized? = body&.card&.authorized == true

    #: -> bool
    def card_authorization_failed? = body&.card&.authorized == false

    private

    # @override
    #: (String raw_body) -> Model::Client
    def parse_body(raw_body) = Model::Client.parse(raw_body)
  end
end
