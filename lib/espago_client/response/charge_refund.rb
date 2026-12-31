# typed: strict
# frozen_string_literal: true

module EspagoClient
  # Espago answers a refund with the charge, and the refund itself in last_refund.
  class Response::ChargeRefund < Response
    include RefundPredicates

    Body = type_member { { fixed: Model::Charge } }

    #: -> bool
    def charge_not_found? = not_found?

    private

    # @override
    #: (String raw_body) -> Model::Charge
    def parse_body(raw_body) = Model::Charge.parse(raw_body)

    # @override
    #: -> Model::Refund?
    def refund = body&.last_refund
  end
end
