# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Response::Client < Response
    Body = type_member { { fixed: Model::Client } }

    #: (Connection::Result result) -> void
    def initialize(result) = super(result, ->(raw_body) { Model::Client.parse(raw_body) })

    #: -> bool
    def client_not_found? = not_found?

    #: -> bool
    def card_authorized? = body&.card&.authorized == true

    #: -> bool
    def card_authorization_failed? = body&.card&.authorized == false
  end
end
