# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # The payment whose strong customer authentication covers the client's later charges.
    class ScaPayment < Shale::Mapper
      include Shale::Builder

      attribute :payment_id, Shale::Type::String
      attribute :amount, Type::Amount
      attribute :channel, Shale::Type::String
      attribute :client_id, Shale::Type::String
      attribute :updated_at, Type::EpochTime
    end
  end
end
