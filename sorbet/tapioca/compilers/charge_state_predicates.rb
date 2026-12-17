# typed: strict
# frozen_string_literal: true

module Tapioca
  module Dsl
    module Compilers
      class ChargeStatePredicates < Compiler
        ConstantType = type_member { { fixed: T.class_of(EspagoClient::Model::Charge) } }

        class << self
          # @override
          #: -> Enumerable[Module[top]]
          def gather_constants = [EspagoClient::Model::Charge]
        end

        # @override
        #: -> void
        def decorate
          root.create_path(constant) do |klass|
            EspagoClient::Model::Charge::STATES.each do |state|
              klass.create_method("#{state}?", return_type: 'T::Boolean')
            end
          end
        end
      end
    end
  end
end
