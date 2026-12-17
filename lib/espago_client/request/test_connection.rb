# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # Espago takes only POST here, and answers 200 even to wrong credentials, so check the body's passed?.
    class TestConnection < Base::Post
      RequestBody = type_member { { fixed: NilClass } }
      ResponseBody = type_member { { fixed: Model::ConnectionTest } }

      #: (env: Env) -> void
      def initialize(env:)
        super(env:, body: nil)
      end

      # @override
      #: -> String
      def path = 'api/test'

      # @override
      #: (String raw_body) -> Model::ConnectionTest
      def parse_body(raw_body) = Model::ConnectionTest.parse(raw_body)
    end
  end
end
