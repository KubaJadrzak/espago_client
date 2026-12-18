# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      # POST /api/charges/init, which starts an iFrame 3.0 payment and returns its payment_token.
      class Init < Base::Post
        # Takes the charge parameters, with cof limited to storing.
        class Body < Create::Body
          attribute :payment_methods, Model::PaymentMethods, doc: 'Methods to offer, each with its channel. Replaces channel.'
        end

        RequestBody = type_member { { fixed: Body } }
        ResponseType = type_member { { fixed: Response::Charge } }

        #: (env: Env) { (Body) -> void } -> void
        def initialize(env:, &)
          super(env:, body: Body.build(&))
        end

        # @override
        #: -> String
        def path = 'api/charges/init'

        # @override
        #: (Connection::Result result) -> Response::Charge
        def build_response(result) = Response::Charge.new(result)
      end
    end
  end
end
