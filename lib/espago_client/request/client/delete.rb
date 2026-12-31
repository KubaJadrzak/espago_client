# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      # DELETE /api/clients/:id. Espago answers 204, so the response body is always nil.
      class Delete < Base::Delete
        class Response < EspagoClient::Response
          Body = type_member { { fixed: NilClass } }

          #: -> bool
          def client_deleted? = request_succeeded?

          #: -> bool
          def client_not_found? = not_found?

          private

          # @override
          #: (String _raw_body) -> nil
          def parse_body(_raw_body) = nil
        end

        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response } }

        #: (env: Env, client_id: String) -> void
        def initialize(env:, client_id:)
          @client_id = path_segment(:client_id, client_id) #: String
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/clients/#{@client_id}"

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
