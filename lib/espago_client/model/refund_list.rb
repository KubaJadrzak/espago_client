# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class RefundList < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :count, Shale::Type::Integer, doc: "Number of the charge's refunds on every page together."
      attribute :refunds, Refund, collection: true
    end
  end
end
