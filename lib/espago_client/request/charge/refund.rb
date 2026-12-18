# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      # POST /api/charges/:id/refund. Without a block it refunds the whole amount and sends no body.
      class Refund < Base::Post
        class Body < Shale::Mapper
          include Shale::Builder

          attribute :amount, Type::Amount, doc: 'Amount of a partial refund, at most what is left to refund.'
          attribute :external_id, Shale::Type::String, doc: 'Merchant id of the refund, to fetch it with Request::Refund::GetByExternalId.'
        end

        RequestBody = type_member { { fixed: T.nilable(Body) } }
        ResponseType = type_member { { fixed: Response::ChargeRefund } }

        #: (env: Env, charge_id: String) ?{ (Body) -> void } -> void
        def initialize(env:, charge_id:, &)
          @charge_id = path_segment(:charge_id, charge_id) #: String
          super(env:, body: block_given? ? Body.build(&) : nil)
        end

        # @override
        #: -> String
        def path = "api/charges/#{@charge_id}/refund"

        # @override
        #: (Connection::Result result) -> Response::ChargeRefund
        def build_response(result) = Response::ChargeRefund.new(result)
      end
    end
  end
end
