# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      class Init < Base::Post
        # Espago takes only storing as cof here.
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
