# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class Card < Shale::Mapper
      include Shale::Builder

      attribute :company, Shale::Type::String, doc: 'Card brand: VI, MC, MD, AX, DC, JC, SW, SO or LA.'
      attribute :last4, Shale::Type::String
      attribute :year, Shale::Type::Integer, doc: 'Expiry year.'
      attribute :month, Shale::Type::Integer, doc: 'Expiry month.'
      attribute :first_name, Shale::Type::String
      attribute :last_name, Shale::Type::String
      attribute :authorized, Shale::Type::Boolean, doc: 'Nil until the card has been authorized.'
      attribute :card_identifier, Shale::Type::String
      attribute :created_at, Type::EpochTime
    end
  end
end
