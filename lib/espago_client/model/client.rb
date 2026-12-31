# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class Client < Base
      attribute :id, Shale::Type::String
      attribute :email, Shale::Type::String
      attribute :description, Shale::Type::String
      attribute :created_at, Type::EpochTime
      attribute :deleted, Shale::Type::Boolean
      attribute :card, Card
      attribute :sca_payment, ScaPayment, collection: true, doc: "Payments whose strong customer authentication covers the client's later charges."
      attribute :eisop_token, EisopToken, doc: 'Elavon EISOP token stored in place of a card.'
      attribute :network_token, NetworkToken, doc: 'Card scheme token stored in place of a card.'
    end
  end
end
