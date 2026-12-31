# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Sandbox
    # @abstract
    class WalletToken < Token
      GENERATOR_URL = 'https://start.espago.com'

      CARD_NUMBER = '4012000000020006'
      REJECTED_CARD_NUMBER = '9010403153150003'
      CRYPTOGRAM = 'AAABBIIFmAAAAAAAAAAAAAAAAAA='
      REJECTED_CRYPTOGRAM = 'AAAAAAAAAAAAAAAAAAAAAAAAAAA='
      EXPIRATION_MONTH = 1
      REJECTED_EXPIRATION_MONTH = 10

      # @abstract
      class Body < Model::Base
        attribute :pan, Shale::Type::String, doc: 'Card number.'
        attribute :cryptogram, Shale::Type::Value, doc: 'False for a card sent without a cryptogram.'
        attribute :expiration_month, Shale::Type::Integer
        attribute :expiration_year, Shale::Type::Integer
      end

      class EncryptedToken < Model::Base
        attribute :json, Shale::Type::Value
      end

      Answer = type_member { { fixed: EncryptedToken } }

      private

      # @override
      #: -> Hash[String, String]
      def headers = { 'Accept' => 'application/json', 'Content-Type' => 'application/json' }

      # @override
      #: (String raw_body) -> EncryptedToken
      def parse_answer(raw_body) = EncryptedToken.parse(raw_body)

      # @override
      #: (EncryptedToken answer) -> String
      def token_from(answer) = answer.json.is_a?(String) ? [answer.json].pack('m0') : ''

      # @override
      #: (String message) -> WalletTokenError
      def error(message) = WalletTokenError.new("the wallet token generator #{message}")
    end
  end
end
