# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Response::Refund < Response
    include RefundPredicates

    Body = type_member { { fixed: Model::Refund } }

    #: -> bool
    def refund_not_found? = not_found?

    private

    # @override
    #: (String raw_body) -> Model::Refund
    def parse_body(raw_body) = Model::Refund.parse(raw_body)

    # @override
    #: -> Model::Refund?
    def refund = body
  end
end
