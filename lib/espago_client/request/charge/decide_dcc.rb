# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      class DecideDcc < Base::Post
        class Body < Shale::Mapper
          include Shale::Builder

          attribute :decision, Shale::Type::String, doc: "Y or N, the customer's currency conversion decision."
        end

        RequestBody = type_member { { fixed: Body } }
        ResponseBody = type_member { { fixed: Model::Charge } }

        #: (env: Env, charge_id: String) { (Body) -> void } -> void
        def initialize(env:, charge_id:, &)
          @charge_id = path_segment(:charge_id, charge_id) #: String
          super(env:, body: Body.build(&))
        end

        # @override
        #: -> String
        def path = "api/charges/#{@charge_id}/dcc_decision"

        # @override
        #: (String raw_body) -> Model::Charge
        def parse_body(raw_body) = Model::Charge.parse(raw_body)
      end
    end
  end
end
