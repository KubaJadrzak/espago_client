# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      # DELETE /api/charges/:id, which reverses an unsettled charge in full.
      class Reverse < Base::Delete
        RequestBody = type_member { { fixed: NilClass } }
        ResponseType = type_member { { fixed: Response::Charge } }

        #: (env: Env, charge_id: String) -> void
        def initialize(env:, charge_id:)
          @charge_id = path_segment(:charge_id, charge_id) #: String
          super(env:)
        end

        # @override
        #: -> String
        def path = "api/charges/#{@charge_id}"

        # @override
        #: (Connection::Result result) -> Response::Charge
        def build_response(result) = Response::Charge.new(result)
      end
    end
  end
end
