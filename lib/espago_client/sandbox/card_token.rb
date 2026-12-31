# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Sandbox
    class CardToken < Token
      SANDBOX_URL = 'https://sandbox.espago.com'
      ACCEPT = 'application/vnd.espago.v3+json'

      CARD_NUMBER = '4012000000020006'

      # The sandbox accepts cards that expire in months 1 to 5 and rejects those that expire in months 7 to 12.
      SCENARIOS = { accepted: 1, rejected: 10 }.freeze #: Hash[Symbol, Integer]

      Answer = type_member { { fixed: Model::Token } }

      #: (public_key: String, ?scenario: Symbol) -> void
      def initialize(public_key:, scenario: :accepted)
        @public_key = public_key #: String
        card = Model::CardData.new(
          first_name:         'John',
          last_name:          'Doe',
          number:             CARD_NUMBER,
          verification_value: '123',
          year:               expiration_year,
          month:              preset(SCENARIOS, scenario),
        )
        super(URI.encode_www_form(card.to_hash.transform_keys { |name| "card[#{name}]" }))
      end

      #: -> Model::Token
      def token = @answer

      private

      # @override
      #: -> String
      def url = "#{SANDBOX_URL}/api/tokens"

      # @override
      #: -> Hash[String, String]
      def headers
        {
          'Authorization' => "Basic #{["#{@public_key}:"].pack('m0')}",
          'Accept'        => ACCEPT,
          'Content-Type'  => 'application/x-www-form-urlencoded',
        }
      end

      # @override
      #: (String raw_body) -> Model::Token
      def parse_answer(raw_body) = Model::Token.parse(raw_body)

      # @override
      #: (Model::Token answer) -> String
      def token_from(answer) = answer.id.to_s

      # @override
      #: (String message) -> CardTokenError
      def error(message) = CardTokenError.new("the sandbox #{message}")
    end
  end
end
