# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # A one-time card token (cc_...).
    class Token < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :id, Shale::Type::String
      attribute :created_at, Type::EpochTime
      attribute :used, Shale::Type::Boolean
      attribute :card, Card
    end
  end
end
