# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    # DELETE /api/charges/:id, which reverses an unsettled charge in full.
    class ReverseCharge < Base
      RequestBody = type_member { { fixed: NilClass } }
      ResponseBody = type_member { { fixed: Model::Charge } }

      #: (env: Env, charge_id: String) -> void
      def initialize(env:, charge_id:)
        @charge_id = path_segment(:charge_id, charge_id) #: String
        super(env:, body: nil)
      end

      # @override
      #: -> Symbol
      def http_method = :delete

      # @override
      #: -> String
      def path = "api/charges/#{@charge_id}"

      # @override
      #: (String raw_body) -> Model::Charge
      def parse_body(raw_body) = Model::Charge.parse(raw_body)
    end
  end
end
