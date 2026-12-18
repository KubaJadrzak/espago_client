# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # Espago takes only POST here, and answers 200 even to wrong credentials, so check the body's passed?.
    class TestConnection < Base::Post
      class Response < EspagoClient::Response
        Body = type_member { { fixed: Model::ConnectionTest } }

        #: (Connection::Result result) -> void
        def initialize(result) = super(result, ->(raw_body) { Model::ConnectionTest.parse(raw_body) })

        #: -> bool
        def connection_test_passed? = body&.passed? || false

        #: -> bool
        def connection_test_failed? = body&.failed? || false
      end

      RequestBody = type_member { { fixed: NilClass } }
      ResponseType = type_member { { fixed: Response } }

      #: (env: Env) -> void
      def initialize(env:)
        super(env:, body: nil)
      end

      # @override
      #: -> String
      def path = 'api/test'

      # @override
      #: (Connection::Result result) -> Response
      def build_response(result) = Response.new(result)
    end
  end
end
