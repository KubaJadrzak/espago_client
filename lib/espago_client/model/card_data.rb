# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # Raw card data, which only a PCI DSS certified merchant may send.
    class CardData < Shale::Mapper
      include Shale::Builder

      attribute :first_name, Shale::Type::String
      attribute :last_name, Shale::Type::String
      attribute :number, Shale::Type::String
      attribute :verification_value, Shale::Type::String, doc: 'CVV or CVC.'
      attribute :year, Shale::Type::Integer, doc: 'Expiry year, four digits.'
      attribute :month, Shale::Type::Integer, doc: 'Expiry month, 1 to 12.'

      # Keeps the card number and CVV out of logs and console output.
      #: -> String
      def inspect
        "#<#{self.class.name} number=#{masked_number.inspect} year=#{year.inspect} month=#{month.inspect} " \
          "first_name=#{first_name.inspect} last_name=#{last_name.inspect}>"
      end

      #: (PP q) -> void
      def pretty_print(q) = q.text(inspect)

      private

      #: -> String?
      def masked_number
        digits = number
        digits && "#{'*' * [digits.length - 4, 0].max}#{digits[-4..] || digits}"
      end
    end
  end
end
