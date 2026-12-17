# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      # Espago puts 25 charges on a page unless per says otherwise.
      class List < Base::Get
        RequestBody = type_member { { fixed: NilClass } }
        ResponseBody = type_member { { fixed: Model::ChargeList } }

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
        #: (String raw_body) -> Model::ChargeList
        def parse_body(raw_body) = Model::ChargeList.parse(raw_body)
      end
    end
  end
end
