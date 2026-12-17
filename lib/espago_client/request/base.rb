# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # @abstract
    class Base
      extend T::Generic

      RequestBody = type_member { { upper: T.nilable(Shale::Mapper) } }
      ResponseBody = type_member

      #: Env
      attr_reader :env

      #: RequestBody
      attr_reader :body

      #: (env: Env, body: RequestBody) -> void
      def initialize(env:, body:)
        @env = env
        @body = body
      end

      #: -> Response[ResponseBody]
      def call
        result = @env.connection.call(http_method:, path:, body: @body&.to_json)
        Response.new(result, ->(raw_body) { parse_body(raw_body) })
      end

      # @abstract
      #: -> Symbol
      def http_method = super

      # @abstract
      #: -> String
      def path = super

      # @abstract
      #: (String raw_body) -> ResponseBody
      def parse_body(raw_body) = super

      private

      #: (Symbol name, String value) -> String
      def path_segment(name, value)
        raise Error, "#{name} must not be empty" if value.empty?

        URI.encode_uri_component(value)
      end
    end
  end
end
