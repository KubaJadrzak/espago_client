# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # POST /api/charges/init, which starts an iFrame 3.0 payment and returns its payment_token.
    class InitCharge < Base
      # Takes the charge parameters, with cof limited to storing.
      class Body < CreateCharge::Body
        attribute :payment_methods, Model::PaymentMethods, doc: 'Methods to offer, each with its channel. Replaces channel.'
      end

      RequestBody = type_member { { fixed: Body } }
      ResponseBody = type_member { { fixed: Model::Charge } }

      #: (env: Env) { (Body) -> void } -> void
      def initialize(env:, &)
        super(env:, body: Body.build(&))
      end

      # @override
      #: -> Symbol
      def http_method = :post

      # @override
      #: -> String
      def path = 'api/charges/init'

      # @override
      #: (String raw_body) -> Model::Charge
      def parse_body(raw_body) = Model::Charge.parse(raw_body)
    end
  end
end
