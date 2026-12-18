# typed: strict
# frozen_string_literal: true

module EspagoClient
  # Espago answers a refund with the charge, and the refund itself in last_refund.
  class Response::ChargeRefund < Response
    include RefundPredicates

    Body = type_member { { fixed: Model::Charge } }

    #: (Connection::Result result) -> void
    def initialize(result) = super(result, ->(raw_body) { Model::Charge.parse(raw_body) })

    #: -> bool
    def charge_not_found? = not_found?

    private

    # @override
    #: -> Model::Refund?
    def refund = body&.last_refund
  end
end
