# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ApplePayApplication < Shale::Mapper
      include Shale::Builder

      attribute :company, Shale::Type::String
      attribute :pan_last4, Shale::Type::String
      attribute :exp_year, Shale::Type::Integer
      attribute :exp_month, Shale::Type::Integer
      attribute :created_at, Type::EpochTime
    end
  end
end
