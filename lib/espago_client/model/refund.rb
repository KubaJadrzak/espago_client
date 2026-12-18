# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class Refund < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :id, Shale::Type::String
      attribute :amount, Type::Amount
      attribute :state, Shale::Type::String, doc: 'executed or rejected.'
      attribute :issuer_response_code, Shale::Type::String
      attribute :reject_reason, Shale::Type::String
      attribute :external_id, Shale::Type::String
      attribute :created_at, Type::EpochTime

      #: -> bool
      def executed? = state == 'executed'

      #: -> bool
      def rejected? = state == 'rejected'
    end
  end
end
