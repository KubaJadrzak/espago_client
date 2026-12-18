# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Refund
      # Refunds money with no charge behind it. Espago answers a charge in state refund_executed or refund_rejected.
      class CreateWithoutCharge < Base::Post
        class Body < Shale::Mapper
          include Shale::Builder

          attribute :amount, Type::Amount
          attribute :currency, Shale::Type::String
          attribute :description, Shale::Type::String
          attribute :channel, Shale::Type::String, doc: 'elavon_cc (default) or elavon_eisop_cc.'
          attribute :custom_order_id, Shale::Type::String
          attribute :card, Type::CardPayload, doc: 'Card token (cc_...), or raw card data from a PCI DSS certified merchant.'
          attribute :client, Shale::Type::String, doc: 'Client id (cli_...) whose card gets the money.'
          attribute :eisop_token, Model::EisopToken, doc: 'With channel elavon_eisop_cc.'
        end

        RequestBody = type_member { { fixed: Body } }
        ResponseType = type_member { { fixed: Response::ChargeRefund } }

        #: (env: Env) { (Body) -> void } -> void
        def initialize(env:, &)
          super(env:, body: Body.build(&))
        end

        # @override
        #: -> String
        def path = 'api/refunds'

        # @override
        #: (Connection::Result result) -> Response::ChargeRefund
        def build_response(result) = Response::ChargeRefund.new(result)
      end
    end
  end
end
