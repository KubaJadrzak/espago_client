# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      class RegisterSecureWebPage < Base::Post
        class Body < Init::Body
          attribute :kind, Shale::Type::String, doc: 'sale or preauth.'
          attribute :title, Shale::Type::String, doc: 'Title shown on the payment page, 5 to 100 characters.'
        end

        RequestBody = type_member { { fixed: Body } }
        ResponseType = type_member { { fixed: Response::Charge } }

        #: (env: Env) { (Body) -> void } -> void
        def initialize(env:, &)
          super(env:, body: Body.build(&))
        end

        # @override
        #: -> String
        def path = 'api/secure_web_page_register'

        # @override
        #: (Connection::Result result) -> Response::Charge
        def build_response(result) = Response::Charge.new(result)
      end
    end
  end
end
