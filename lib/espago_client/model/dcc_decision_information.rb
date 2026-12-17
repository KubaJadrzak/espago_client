# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class DccDecisionInformation < Shale::Mapper
      include Shale::Builder

      attribute :cardholder_currency_name, Shale::Type::String, doc: 'ISO 4217 code of the card currency.'
      attribute :cardholder_amount, Type::Amount, doc: 'Amount in the card currency.'
      attribute :conversion_rate, Shale::Type::String
      attribute :mark_up_percentage, Shale::Type::String
      attribute :redirect_url, Shale::Type::String, doc: "Espago's page where the customer chooses the currency."
    end
  end
end
