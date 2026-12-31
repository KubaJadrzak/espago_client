# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class PaymentMethods < Base
      attribute :card, PaymentMethod
      attribute :apple_pay, PaymentMethod
      attribute :google_pay, PaymentMethod
      attribute :blik, PaymentMethod
    end
  end
end
