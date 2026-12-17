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
        @sent = false #: bool
        @response = nil #: Response[ResponseBody]?
      end

      #: -> self
      def call
        raise Error, 'the request was already sent' if @sent

        @sent = true
        result = @env.connection.call(http_method:, path:, body: @body&.to_json, query:)
        @response = Response.new(result, ->(raw_body) { parse_body(raw_body) })
        self
      end

      #: -> Response[ResponseBody]
      def response
        response = @response
        return response if response

        raise Error, @sent ? 'the request was sent but got no response' : 'the request has not been sent'
      end

      #: -> bool
      def sent? = @sent

      #: -> bool
      def response? = !@response.nil?

      # @abstract
      #: -> Symbol
      def http_method = super

      # @abstract
      #: -> String
      def path = super

      # @abstract
      #: (String raw_body) -> ResponseBody
      def parse_body(raw_body) = super

      #: -> Hash[Symbol, String | Integer]
      def query = {}

      private

      #: (Symbol name, String value) -> String
      def path_segment(name, value)
        raise Error, "#{name} must not be empty" if value.empty?

        URI.encode_uri_component(value)
      end
    end
  end
end
