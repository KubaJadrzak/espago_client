# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # POST /api/secure_web_page_register, which returns the redirect_url of a Secure Web Page payment.
    class RegisterSecureWebPage < Base
      # Takes the charge parameters and payment_methods, with cof limited to storing.
      class Body < InitCharge::Body
        attribute :kind, Shale::Type::String, doc: 'sale or preauth.'
        attribute :title, Shale::Type::String, doc: 'Title shown on the payment page, 5 to 100 characters.'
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
      def path = 'api/secure_web_page_register'

      # @override
      #: (String raw_body) -> Model::Charge
      def parse_body(raw_body) = Model::Charge.parse(raw_body)
    end
  end
end
