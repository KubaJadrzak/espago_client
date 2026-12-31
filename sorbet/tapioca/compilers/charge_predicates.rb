# typed: strict
# frozen_string_literal: true

module Tapioca
  module Dsl
    module Compilers
      class ChargePredicates < Compiler
        ConstantType = type_member { { fixed: T::Module[EspagoClient::ChargePredicates] } }

        class << self
          # @override
          #: -> Enumerable[Module[top]]
          def gather_constants = [EspagoClient::ChargePredicates]
        end

        # @override
        #: -> void
        def decorate
          root.create_path(constant) do |mod|
            EspagoClient::Model::Charge::STATES.each do |state|
              mod.create_method("charge_#{state}?", return_type: 'T::Boolean')
            end
          end
        end
      end
    end
  end
end
