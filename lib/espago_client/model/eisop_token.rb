# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # A card token from Elavon's EISOP protocol.
    class EisopToken < Shale::Mapper
      include Shale::Builder

      attribute :token, Shale::Type::String
      attribute :token_type, Shale::Type::String, doc: 'Such as VA.'
      attribute :company, Shale::Type::String, doc: 'Card brand: VI or MC.'
      attribute :last4, Shale::Type::String
      attribute :year, Shale::Type::Integer, doc: 'Token expiry year, four digits.'
      attribute :month, Shale::Type::Integer, doc: 'Token expiry month, 1 to 12.'
      attribute :card_scheme_data, Shale::Type::String, doc: 'Trace ID, for merchant-initiated transactions.'
      attribute :transaction_link_id, Shale::Type::String, doc: 'Mastercard Transaction Link ID, for merchant-initiated transactions.'
    end
  end
end
