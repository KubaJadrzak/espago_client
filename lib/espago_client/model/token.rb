# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class Token < Base
      attribute :id, Shale::Type::String, doc: 'One-time card token (cc_...).'
      attribute :created_at, Type::EpochTime
      attribute :used, Shale::Type::Boolean
      attribute :card, Card
    end
  end
end
