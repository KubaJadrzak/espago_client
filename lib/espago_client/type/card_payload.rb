# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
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
