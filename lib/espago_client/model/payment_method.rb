# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class PaymentMethod < Shale::Mapper
      include Shale::Builder

      attribute :channel, Shale::Type::String, doc: 'Payment channel for this method, such as elavon_cc or p24_blik.'
    end
  end
end
