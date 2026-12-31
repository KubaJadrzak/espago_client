# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    class ClientReference < IdOrModel
      class << self
        private

        # @override
        #: -> singleton(Model::ClientDetails)
        def model = Model::ClientDetails

        # @override
        #: -> String
        def noun = 'client'
      end
    end
  end
end
