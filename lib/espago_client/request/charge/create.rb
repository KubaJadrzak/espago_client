# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Request
    module Charge
      class Create < Base::Post
        class Body < Model::Base
          attribute :amount, Type::Amount
          attribute :currency, Shale::Type::String, doc: 'Three-letter currency code allowed for the merchant account.'
          attribute :description, Shale::Type::String
          attribute :channel, Shale::Type::String, doc: 'Payment channel, elavon_cc by default.'
          attribute :card, Type::CardPayload, doc: 'Card token (cc_...), or raw card data from a PCI DSS certified merchant.'
          attribute :client, Shale::Type::String, doc: 'Client id (cli_...) to charge a stored card.'
          attribute :cvv, Shale::Type::String, doc: 'CVV token (cv_...) for a stored card.'
          attribute :google_pay, Type::WalletPayload, doc: 'Google Pay token, Base64-encoded, or its decrypted payload from a PCI DSS certified merchant.'
          attribute :apple_pay, Type::WalletPayload, doc: 'Apple Pay token, Base64-encoded, or its decrypted payload from a PCI DSS certified merchant.'
          attribute :positive_url, Shale::Type::String
          attribute :negative_url, Shale::Type::String
          attribute :email, Shale::Type::String, doc: "Customer's email, needed for 3-D Secure."
          attribute :skip_email, Shale::Type::Boolean
          attribute :locale, Shale::Type::String, doc: 'ISO 639-1 language code.'
          attribute :external_id, Shale::Type::String, doc: 'Merchant id of the payment, unique per payment.'
          attribute :reference_number, Shale::Type::String
          attribute :complete, Shale::Type::Boolean, doc: 'False makes a preauthorization.'
          attribute :moto, Shale::Type::Boolean
          attribute :cof, Shale::Type::String, doc: <<~DOC
            Card on file: storing, recurring, unscheduled, delayed_charge, no-show, reauthorisation or resubmission.
          DOC
          attribute :storing_for, Shale::Type::String, doc: 'With cof=storing: unscheduled (default) or recurring.'
          attribute :recurring_expiry, Shale::Type::String, doc: 'With cof=storing: YYYYMMDD.'
          attribute :recurring_freq, Shale::Type::Integer, doc: 'With cof=storing: minimum days between charges.'
          attribute :payment_referenced, Shale::Type::String
          attribute :authentication_ind, Shale::Type::String, doc: '3-D Secure authentication indicator, two digits.'
          attribute :challenge_ind, Shale::Type::String, doc: '3-D Secure challenge indicator, two digits.'
        end

        RequestBody = type_member { { fixed: Body } }
        ResponseType = type_member { { fixed: Response::Charge } }

        #: (env: Env) { (Body) -> void } -> void
        def initialize(env:, &)
          super(env:, body: Body.build(&))
        end

        # @override
        #: -> String
        def path = 'api/charges'

        # @override
        #: (Connection::Result result) -> Response::Charge
        def build_response(result) = Response::Charge.new(result)
      end
    end
  end
end
