# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A card as Espago takes it: a token id, or the raw card data only a PCI DSS certified merchant may send.
    class CardPayload < IdOrModel
      class << self
        private

        # @override
        #: -> singleton(Model::CardData)
        def model = Model::CardData

        # @override
        #: -> String
        def noun = 'card'
      end
    end
  end
end
