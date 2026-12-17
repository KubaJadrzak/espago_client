# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ChargeList < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :count, Shale::Type::Integer, doc: 'Number of charges on every page together.'
      attribute :charges, Charge, collection: true
    end
  end
end
