# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # A card scheme token stored on a client in place of the card.
    class NetworkToken < Shale::Mapper
      include Shale::Builder

      attribute :status, Shale::Type::String
      attribute :type, Shale::Type::String, doc: 'Card brand: VI or MC.'
      attribute :network_token_id, Shale::Type::String
      attribute :year, Shale::Type::Integer, doc: 'Token expiry year, four digits.'
      attribute :month, Shale::Type::Integer, doc: 'Token expiry month, 1 to 12.'
      attribute :card_art, CardArt
    end
  end
end
