# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # The charge object that Espago returns from every charge operation and posts in back requests.
    class Charge < Shale::Mapper
      include Shale::Builder
      extend Parsing

      STATES = %w[
        executed
        new
        preauthorized
        authorized
        tds2_challenge
        tds_redirected
        dcc_decision
        blik_decision
        blik_redirected
        transfer_redirected
        rejected
        failed
        resigned
        discarded
        reversed
        refunded
        refund_executed
        refund_rejected
      ].freeze #: Array[String]

      PENDING_STATES = %w[
        new
        tds2_challenge
        tds_redirected
        dcc_decision
        blik_decision
        blik_redirected
        transfer_redirected
      ].freeze #: Array[String]

      SUCCESS_STATES = %w[executed preauthorized authorized refunded reversed refund_executed].freeze #: Array[String]

      DECLINED_STATES = %w[rejected failed resigned discarded refund_rejected].freeze #: Array[String]

      attribute :id, Shale::Type::String
      attribute :description, Shale::Type::String
      attribute :channel, Shale::Type::String
      attribute :amount, Type::Amount
      attribute :refunded_amount, Type::Amount, doc: 'Sum of all refunds so far.'
      attribute :currency, Shale::Type::String
      attribute :state, Shale::Type::String, doc: 'One of STATES, or a state Espago added after this gem was released.'
      attribute :client, Shale::Type::String
      attribute :created_at, Type::EpochTime
      attribute :card, Card
      attribute :apple_pay_application, ApplePayApplication
      attribute :issuer_response_code, Shale::Type::String
      attribute :reject_reason, Shale::Type::String
      attribute :behaviour, Shale::Type::String
      attribute :tds_status_reason, Shale::Type::String
      attribute :liability_shift, Shale::Type::Boolean
      attribute :transaction_id, Shale::Type::String, doc: 'After a refund, the id of the refund transaction.'
      attribute :redirect_url, Shale::Type::String
      attribute :tds_redirect_form, Type::Json
      attribute :payment_token, Shale::Type::String, doc: 'Returned by Request::Charge::Init for iFrame 3.0.'
      attribute :reversable, Shale::Type::Boolean, doc: 'True until the charge is settled.'
      attribute :completed, Shale::Type::Boolean
      attribute :tokenization_used, Shale::Type::Boolean
      attribute :trace_id, Shale::Type::String
      attribute :reference_number, Shale::Type::String
      attribute :external_id, Shale::Type::String
      attribute :multicurrency_indicator, Shale::Type::String
      attribute :dcc_decision_information, DccDecisionInformation
      attribute :eisop_token, EisopToken
      attribute :last_refund, Refund, doc: 'The latest refund, in the answer to Request::Charge::Refund or Request::Refund::CreateWithoutCharge.'

      # Espago names the field refunded_amount in a refund's reply, but refund_amount in Charge::Get and Charge::List.
      hash_mapping.map('refund_amount', to: :refunded_amount)

      #: -> bool
      def executed? = state == 'executed'

      #: -> bool
      def new? = state == 'new'

      #: -> bool
      def preauthorized? = state == 'preauthorized'

      #: -> bool
      def authorized? = state == 'authorized'

      #: -> bool
      def tds2_challenge? = state == 'tds2_challenge'

      #: -> bool
      def tds_redirected? = state == 'tds_redirected'

      #: -> bool
      def dcc_decision? = state == 'dcc_decision'

      #: -> bool
      def blik_decision? = state == 'blik_decision'

      #: -> bool
      def blik_redirected? = state == 'blik_redirected'

      #: -> bool
      def transfer_redirected? = state == 'transfer_redirected'

      #: -> bool
      def rejected? = state == 'rejected'

      #: -> bool
      def failed? = state == 'failed'

      #: -> bool
      def resigned? = state == 'resigned'

      #: -> bool
      def discarded? = state == 'discarded'

      #: -> bool
      def reversed? = state == 'reversed'

      #: -> bool
      def refunded? = state == 'refunded'

      #: -> bool
      def refund_executed? = state == 'refund_executed'

      #: -> bool
      def refund_rejected? = state == 'refund_rejected'

      # The last operation on the charge went through, so it is also true for a preauthorized, refunded or reversed charge.
      #: -> bool
      def success? = SUCCESS_STATES.include?(state)

      # Espago hasn't finished with the charge yet.
      #: -> bool
      def pending? = PENDING_STATES.include?(state)

      # The charge ended without taking the money, or the standalone refund without returning it.
      #: -> bool
      def declined? = DECLINED_STATES.include?(state)
    end
  end
end
