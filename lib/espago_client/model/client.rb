# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # A client profile: a stored card, Elavon EISOP token or network token to charge again.
    class Client < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :id, Shale::Type::String
      attribute :email, Shale::Type::String
      attribute :description, Shale::Type::String
      attribute :created_at, Type::EpochTime
      attribute :deleted, Shale::Type::Boolean
      attribute :card, Card
      attribute :sca_payment, ScaPayment, collection: true
      attribute :eisop_token, EisopToken
      attribute :network_token, NetworkToken
    end
  end
end
