# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Sandbox
    # Creates a sandbox card token the way Espago.js does in the customer's browser.
    class CardToken
      SANDBOX_URL = 'https://sandbox.espago.com'
      ACCEPT = 'application/vnd.espago.v3+json'
      OPEN_TIMEOUT = 5
      READ_TIMEOUT = 10

      CARD_NUMBER = '4012000000020006'

      # The sandbox accepts cards that expire in months 1 to 5 and rejects those that expire in months 7 to 12.
      SCENARIOS = { accepted: 1, rejected: 10 }.freeze #: Hash[Symbol, Integer]

      #: Model::Token
      attr_reader :token

      #: (public_key: String, ?scenario: Symbol) -> void
      def initialize(public_key:, scenario: :accepted)
        @token = generate(public_key, card(scenario)) #: Model::Token
      end

      #: -> String
      def to_s = @token.id.to_s

      private

      #: (Symbol scenario) -> Hash[Symbol, String | Integer]
      def card(scenario)
        month = SCENARIOS.fetch(scenario) do
          raise ArgumentError, "unknown #{self.class.name} scenario #{scenario.inspect}, expected one of: #{SCENARIOS.keys.join(', ')}"
        end
        {
          first_name:         'John',
          last_name:          'Doe',
          number:             CARD_NUMBER,
          verification_value: '123',
          year:               Time.now.year + 5,
          month:,
        }
      end

      #: (String public_key, Hash[Symbol, String | Integer] card) -> Model::Token
      def generate(public_key, card)
        response = connection(public_key).post('api/tokens', URI.encode_www_form(card.to_h { |key, value| ["card[#{key}]", value] }))
        raise CardTokenError, "the sandbox answered #{response.status} to the card token request" unless response.status == 201

        token = Model::Token.parse(response.body.to_s)
        raise CardTokenError, 'the sandbox answered without a card token' if token.id.to_s.empty?

        token
      rescue Faraday::Error => e
        raise CardTokenError, "the sandbox could not be reached: #{e.message}"
      rescue ParseError => e
        raise CardTokenError, "the sandbox answered with malformed JSON: #{e.message}"
      end

      #: (String public_key) -> Faraday::Connection
      def connection(public_key)
        Faraday.new(
          url:     SANDBOX_URL,
          headers: {
            'Authorization' => "Basic #{["#{public_key}:"].pack('m0')}",
            'Accept'        => ACCEPT,
            'Content-Type'  => 'application/x-www-form-urlencoded',
            'User-Agent'    => "espago_client/#{VERSION}",
          },
          request: { open_timeout: OPEN_TIMEOUT, read_timeout: READ_TIMEOUT },
        ) do |builder|
          builder.adapter :net_http
        end
      end
    end
  end
end
