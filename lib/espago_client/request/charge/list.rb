# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      # Espago puts 25 charges on a page unless per says otherwise.
      class List < Base::Get
        class Response < EspagoClient::Response
          Body = type_member { { fixed: Model::ChargeList } }

          private

          # @override
          #: (String raw_body) -> Model::ChargeList
          def parse_body(raw_body) = Model::ChargeList.parse(raw_body)
        end

        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response } }

        #: (env: Env, ?page: Integer?, ?per: Integer?, ?client: String?) -> void
        def initialize(env:, page: nil, per: nil, client: nil)
          @page = page
          @per = per
          @client = client
          super(env:)
        end

        # @override
        #: -> String
        def path = 'api/charges'

        # @override
        #: -> Hash[Symbol, String | Integer]
        def query = { page: @page, per: @per, client: @client }.compact

        # @override
        #: (Connection::Result result) -> Response
        def build_response(result) = Response.new(result)
      end
    end
  end
end
