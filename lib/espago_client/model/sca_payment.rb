# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ScaPayment < Base
      attribute :payment_id, Shale::Type::String
      attribute :amount, Type::Amount
      attribute :channel, Shale::Type::String
      attribute :client_id, Shale::Type::String
      attribute :updated_at, Type::EpochTime
    end
  end
end
