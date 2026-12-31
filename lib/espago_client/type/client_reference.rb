# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Type
    # A client as a card page takes it: an existing client's id, or the details of a client to create.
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
