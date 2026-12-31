# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Sandbox
    class GooglePayToken < WalletToken
      CRYPTOGRAM_SUCCESS = { pan: CARD_NUMBER, cryptogram: CRYPTOGRAM, expiration_month: EXPIRATION_MONTH }.freeze #: Hash[Symbol, untyped]
      PAN_ONLY = { pan: CARD_NUMBER, cryptogram: false, expiration_month: EXPIRATION_MONTH }.freeze #: Hash[Symbol, untyped]

      SCENARIOS = {
        elavon_cryptogram_success:        CRYPTOGRAM_SUCCESS,
        elavon_cryptogram_rejected:       { pan: CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: REJECTED_EXPIRATION_MONTH }.freeze,
        elavon_pan_only:                  PAN_ONLY,
        elavon_eisop_cryptogram_success:  CRYPTOGRAM_SUCCESS,
        elavon_eisop_cryptogram_rejected: { pan: REJECTED_CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: EXPIRATION_MONTH }.freeze,
        elavon_eisop_pan_only:            PAN_ONLY,
        six_cryptogram_success:           CRYPTOGRAM_SUCCESS,
        six_cryptogram_rejected:          { pan: REJECTED_CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: EXPIRATION_MONTH }.freeze,
        six_pan_only:                     PAN_ONLY,
      }.freeze #: Hash[Symbol, Hash[Symbol, untyped]]

      class Body < WalletToken::Body
        attribute :gateway_merchant_id, Shale::Type::String, doc: 'App id of the merchant account.'
      end

      Answer = type_member { { fixed: EncryptedToken } }

      #: (env: Env, scenario: Symbol) -> void
      def initialize(env:, scenario:)
        super(Body.new(**preset(SCENARIOS, scenario), expiration_year:, gateway_merchant_id: env.app_id).to_json)
      end

      private

      # @override
      #: -> String
      def url = "#{GENERATOR_URL}/api/google_pay_token"
    end
  end
end
