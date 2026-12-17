# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Sandbox
    class WalletToken
      GENERATOR_URL = 'https://start.espago.com'
      OPEN_TIMEOUT = 5
      READ_TIMEOUT = 10

      CARD_NUMBER = '4012000000020006'
      REJECTED_CARD_NUMBER = '9010403153150003'
      CRYPTOGRAM = 'AAABBIIFmAAAAAAAAAAAAAAAAAA='
      REJECTED_CRYPTOGRAM = 'AAAAAAAAAAAAAAAAAAAAAAAAAAA='
      EXPIRATION_MONTH = 1
      REJECTED_EXPIRATION_MONTH = 10

      #: (String path, Hash[Symbol, untyped] details) -> void
      def initialize(path, details)
        @encoded = [generate(path, details)].pack('m0') #: String
      end

      #: -> String
      def to_s = @encoded

      private

      #: (Hash[Symbol, Hash[Symbol, untyped]] scenarios, Symbol scenario) -> Hash[Symbol, untyped]
      def preset(scenarios, scenario)
        fields = scenarios.fetch(scenario) do
          raise ArgumentError, "unknown #{self.class.name} scenario #{scenario.inspect}, expected one of: #{scenarios.keys.join(', ')}"
        end
        { **fields, expiration_year: Time.now.year + 5 }
      end

      #: (String path, Hash[Symbol, untyped] details) -> String
      def generate(path, details)
        response = connection.post(path, JSON.generate(details))
        raise WalletTokenError, "the wallet token generator answered #{response.status}" unless response.status == 201

        token = Json.parse_object(response.body.to_s)['json']
        raise WalletTokenError, 'the wallet token generator answered without a token' unless token.is_a?(String) && !token.empty?

        token
      rescue Faraday::Error => e
        raise WalletTokenError, "the wallet token generator could not be reached: #{e.message}"
      rescue ParseError => e
        raise WalletTokenError, "the wallet token generator answered with malformed JSON: #{e.message}"
      end

      #: -> Faraday::Connection
      def connection
        Faraday.new(
          url:     GENERATOR_URL,
          headers: {
            'Accept'       => 'application/json',
            'Content-Type' => 'application/json',
            'User-Agent'   => "espago_client/#{VERSION}",
          },
          request: { open_timeout: OPEN_TIMEOUT, read_timeout: READ_TIMEOUT },
        ) do |builder|
          builder.adapter :net_http
        end
      end
    end
  end
end
