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
      attribute :authorized_cvv_cvc, Shale::Type::Boolean, doc: 'Result of the first authorization with the CVV, with double authorization.'
      attribute :issuer_response_code, Shale::Type::String, doc: 'Why the last authorization failed, when authorized is false.'
      attribute :card_type, Shale::Type::String, doc: 'C for credit, D for debit, U when unknown. Set by a card type check.'
      attribute :country, Shale::Type::String, doc: 'ISO 3166-1 alpha-3 code of the issuer country, U when unknown. Set by a card type check.'
      attribute :currency, Shale::Type::String, doc: 'ISO 4217 code of the card currency, U when unknown. Set by a card type check.'
      attribute :bank, Shale::Type::String, doc: 'Issuer bank name, Polish banks only, U when unknown. Set by a card type check.'
      attribute :description, Shale::Type::String
      attribute :card_identifier, Shale::Type::String
      attribute :created_at, Type::EpochTime
    end
  end
end
