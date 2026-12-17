# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      # Espago discards only a charge in state new, dcc_decision or tds_redirected.
      class Discard < Base::Post
        RequestBody = type_member { { fixed: NilClass } }
        ResponseBody = type_member { { fixed: Model::Charge } }

        #: (env: Env, charge_id: String) -> void
        def initialize(env:, charge_id:)
          @charge_id = path_segment(:charge_id, charge_id) #: String
          super(env:, body: nil)
        end

        # @override
        #: -> String
        def path = "api/charges/#{@charge_id}/discard"

        # @override
        #: (String raw_body) -> Model::Charge
        def parse_body(raw_body) = Model::Charge.parse(raw_body)
      end
    end
  end
end
