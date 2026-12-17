# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class DccRates < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :timestamp, Shale::Type::String, doc: 'When the rates were set, as ISO 8601. Espago updates them daily at 6:30 PM.'
      attribute :mark_up_percentage, Shale::Type::String
      attribute :currency_name, Shale::Type::String, doc: "ISO 4217 code of the service's currency."
      attribute :currency_code, Shale::Type::String, doc: "ISO 4217 number of the service's currency."
      attribute :rates, Type::Json, doc: 'Rate for each cardholder currency, keyed by ISO 4217 code, as strings.'
    end
  end
end
