# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Response::Charge < Response
    include ChargePredicates

    Body = type_member { { fixed: Model::Charge } }

    #: -> bool
    def charge_not_found? = not_found?

    private

    # @override
    #: (String raw_body) -> Model::Charge
    def parse_body(raw_body) = Model::Charge.parse(raw_body)

    # @override
    #: -> Model::Charge?
    def charge = body
  end
end
