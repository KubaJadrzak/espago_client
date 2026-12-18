# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # @abstract
    class Base
      extend T::Generic

      RequestBody = type_member { { upper: T.nilable(Shale::Mapper) } }
      ResponseType = type_member { { upper: Response[T.untyped] } }

      #: Env
      attr_reader :env

      #: RequestBody
      attr_reader :body

      #: (env: Env, body: RequestBody) -> void
      def initialize(env:, body:)
        @env = env
        @body = body
        @sent = false #: bool
        @response = nil #: ResponseType?
      end

      #: -> self
      def call
        raise Error, 'the request was already sent' if @sent

        @sent = true
        result = @env.connection.call(http_method:, path:, body: @body&.to_json, query:)
        @response = build_response(result)
        self
      end

      #: -> ResponseType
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
      #: (Connection::Result result) -> ResponseType
      def build_response(result) = super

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
