# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # A network token as a merchant that provisions its own tokens sends it.
    class NetworkTokenData < Shale::Mapper
      include Shale::Builder

      attribute :number, Shale::Type::String, doc: 'Token number.'
      attribute :year, Shale::Type::Integer, doc: 'Token expiry year, four digits.'
      attribute :month, Shale::Type::Integer, doc: 'Token expiry month, 1 to 12.'
      attribute :type, Shale::Type::String, doc: 'Card brand: VI or MC.'
      attribute :enrollment_id, Shale::Type::String
      attribute :provisioned_token_id, Shale::Type::String
    end
  end
end
