# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class NetworkToken < Base
      attribute :status, Shale::Type::String
      attribute :type, Shale::Type::String, doc: 'Card brand: VI or MC.'
      attribute :network_token_id, Shale::Type::String
      attribute :year, Shale::Type::Integer, doc: 'Token expiry year, four digits.'
      attribute :month, Shale::Type::Integer, doc: 'Token expiry month, 1 to 12.'
      attribute :card_art, CardArt, doc: 'Card image that the card scheme publishes for the token.'
    end
  end
end
