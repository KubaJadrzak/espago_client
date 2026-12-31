# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # The card image a card scheme publishes for a network token.
    class CardArt < Base
      attribute :url, Shale::Type::String
    end
  end
end
