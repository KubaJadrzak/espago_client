# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Response::Refund < Response
    include RefundPredicates

    Body = type_member { { fixed: Model::Refund } }

    #: (Connection::Result result) -> void
    def initialize(result) = super(result, ->(raw_body) { Model::Refund.parse(raw_body) })

    #: -> bool
    def refund_not_found? = not_found?

    private

    # @override
    #: -> Model::Refund?
    def refund = body
  end
end
