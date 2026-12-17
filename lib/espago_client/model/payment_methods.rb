# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # The payment methods offered by iFrame 3.0 and Secure Web Page, each with its channel.
    class PaymentMethods < Shale::Mapper
      include Shale::Builder

      attribute :card, PaymentMethod
      attribute :apple_pay, PaymentMethod
      attribute :google_pay, PaymentMethod
      attribute :blik, PaymentMethod
    end
  end
end
