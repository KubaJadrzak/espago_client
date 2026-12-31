# typed: strict
# frozen_string_literal: true

module EspagoClient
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
