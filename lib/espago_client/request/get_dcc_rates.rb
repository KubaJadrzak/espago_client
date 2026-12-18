# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    class GetDccRates < Base::Get
      RequestBody = type_member { { fixed: NilClass } }
      ResponseType = type_member { { fixed: Response[Model::DccRates] } }

      # @override
      #: -> String
      def path = 'api/dcc/rates'

      # @override
      #: (Connection::Result result) -> Response[Model::DccRates]
      def build_response(result) = Response[Model::DccRates].new(result, ->(raw_body) { Model::DccRates.parse(raw_body) })
    end
  end
end
