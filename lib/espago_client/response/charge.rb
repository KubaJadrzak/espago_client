# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Response::Charge < Response
    include ChargePredicates

    Body = type_member { { fixed: Model::Charge } }

    #: (Connection::Result result) -> void
    def initialize(result) = super(result, ->(raw_body) { Model::Charge.parse(raw_body) })

    #: -> bool
    def charge_not_found? = not_found?

    private

    # @override
    #: -> Model::Charge?
    def charge = body
  end
end
