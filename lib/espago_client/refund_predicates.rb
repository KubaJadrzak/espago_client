# typed: strict
# frozen_string_literal: true

module EspagoClient
  # What happened to a refund, for a response that carries one.
  # @abstract
  module RefundPredicates
    #: -> bool
    def refund_executed? = refund&.executed? || false

    #: -> bool
    def refund_rejected? = refund&.rejected? || false

    private

    # @abstract
    #: -> Model::Refund?
    def refund = super
  end
end
