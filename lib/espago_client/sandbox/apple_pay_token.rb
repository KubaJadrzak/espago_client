# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Sandbox
    class ApplePayToken < WalletToken
      SUCCESS = { pan: CARD_NUMBER, cryptogram: CRYPTOGRAM, expiration_month: EXPIRATION_MONTH }.freeze #: Hash[Symbol, untyped]

      SCENARIOS = {
        elavon_success:        SUCCESS,
        elavon_rejected:       { pan: CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: REJECTED_EXPIRATION_MONTH }.freeze,
        elavon_eisop_success:  SUCCESS,
        elavon_eisop_rejected: { pan: REJECTED_CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: EXPIRATION_MONTH }.freeze,
        six_success:           SUCCESS,
        six_rejected:          { pan: REJECTED_CARD_NUMBER, cryptogram: REJECTED_CRYPTOGRAM, expiration_month: EXPIRATION_MONTH }.freeze,
      }.freeze #: Hash[Symbol, Hash[Symbol, untyped]]

      class Body < WalletToken::Body
        attribute :amount, Shale::Type::Integer, doc: 'In minor units.'
      end

      Answer = type_member { { fixed: EncryptedToken } }

      #: (amount: BigDecimal | Integer, scenario: Symbol) -> void
      def initialize(amount:, scenario:)
        super(Body.new(**preset(SCENARIOS, scenario), expiration_year:, amount: (amount * 100).to_i).to_json)
      end

      private

      # @override
      #: -> String
      def url = "#{GENERATOR_URL}/api/apple_pay_token"
    end
  end
end
