# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Client
      class List < Base::List
        class Response < EspagoClient::Response
          Body = type_member { { fixed: Model::ClientList } }

          private

          # @override
          #: (String raw_body) -> Model::ClientList
          def parse_body(raw_body) = Model::ClientList.parse(raw_body)
        end

        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response } }

        # @override
        #: -> String
        def path = 'api/clients'

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
