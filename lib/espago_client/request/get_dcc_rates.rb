# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    class GetDccRates < Base::Get
      RequestBody = type_member { { fixed: NilClass } }
      ResponseBody = type_member { { fixed: Model::DccRates } }

      # @override
      #: -> String
      def path = 'api/dcc/rates'

      # @override
      #: (String raw_body) -> Model::DccRates
      def parse_body(raw_body) = Model::DccRates.parse(raw_body)
    end
  end
end
