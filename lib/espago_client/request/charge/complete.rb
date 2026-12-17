# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      # Without a block Espago captures the whole preauthorized amount.
      class Complete < Base::Post
        class Body < Shale::Mapper
          include Shale::Builder

          attribute :amount, Type::Amount, doc: 'Amount to capture, from 1% to 115% of the preauthorized amount.'
        end

        RequestBody = type_member { { fixed: T.nilable(Body) } }
        ResponseBody = type_member { { fixed: Model::Charge } }

        #: (env: Env, charge_id: String) ?{ (Body) -> void } -> void
        def initialize(env:, charge_id:, &)
          @charge_id = path_segment(:charge_id, charge_id) #: String
          super(env:, body: block_given? ? Body.build(&) : nil)
        end

        # @override
        #: -> String
        def path = "api/charges/#{@charge_id}/complete"

        # @override
        #: (String raw_body) -> Model::Charge
        def parse_body(raw_body) = Model::Charge.parse(raw_body)
      end
    end
  end
end
