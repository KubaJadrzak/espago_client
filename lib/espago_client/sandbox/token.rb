# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Sandbox
    # @abstract
    class Token
      extend T::Generic

      Answer = type_member { { upper: Model::Base } }

      OPEN_TIMEOUT = 5
      READ_TIMEOUT = 10

      #: (String body) -> void
      def initialize(body)
        @answer = generate(body) #: Answer
      end

      #: -> String
      def to_s = token_from(@answer)

      private

      # @abstract
      #: -> String
      def url = super

      # @abstract
      #: -> Hash[String, String]
      def headers = super

      # @abstract
      #: (String raw_body) -> Answer
      def parse_answer(raw_body) = super

      # @abstract
      #: (Answer answer) -> String
      def token_from(answer) = super

      # @abstract
      #: (String message) -> Error
      def error(message) = super

      #: [Preset] (Hash[Symbol, Preset] scenarios, Symbol scenario) -> Preset
      def preset(scenarios, scenario)
        scenarios.fetch(scenario) do
          raise ArgumentError, "unknown #{self.class.name} scenario #{scenario.inspect}, expected one of: #{scenarios.keys.join(', ')}"
        end
      end

      #: -> Integer
      def expiration_year = Time.now.year + 5

      #: (String body) -> Answer
      def generate(body)
        response = connection.post(url, body)
        raise error("answered #{response.status}") unless response.status == 201

        answer = parse_answer(response.body.to_s)
        raise error('answered without a token') if token_from(answer).empty?

        answer
      rescue Faraday::Error => e
        raise error("could not be reached: #{e.message}")
      rescue ParseError => e
        raise error("answered with malformed JSON: #{e.message}")
      end

      #: -> Faraday::Connection
      def connection
        Faraday.new(
          headers: { **headers, 'User-Agent' => "espago_client/#{VERSION}" },
          request: { open_timeout: OPEN_TIMEOUT, read_timeout: READ_TIMEOUT },
        ) do |builder|
          builder.adapter :net_http
        end
      end
    end
  end
end
