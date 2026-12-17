# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # DELETE /api/clients/:id. Espago answers 204, so the response body is always nil.
    class DeleteClient < Base
      RequestBody = type_member { { fixed: NilClass } }
      ResponseBody = type_member { { fixed: NilClass } }

      #: (env: Env, client_id: String) -> void
      def initialize(env:, client_id:)
        @client_id = path_segment(:client_id, client_id) #: String
        super(env:, body: nil)
      end

      # @override
      #: -> Symbol
      def http_method = :delete

      # @override
      #: -> String
      def path = "api/clients/#{@client_id}"

      # @override
      #: (String _raw_body) -> NilClass
      def parse_body(_raw_body) = nil
    end
  end
end
