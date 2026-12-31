# typed: strict
# frozen_string_literal: true

module EspagoClient
  # What happened to a charge, for a response or a back request that carries one.
  # @abstract
  module ChargePredicates
    #: -> bool
    def charge_executed? = charge&.executed? || false

    #: -> bool
    def charge_new? = charge&.new? || false

    #: -> bool
    def charge_preauthorized? = charge&.preauthorized? || false

    #: -> bool
    def charge_authorized? = charge&.authorized? || false

    #: -> bool
    def charge_tds2_challenge? = charge&.tds2_challenge? || false

    #: -> bool
    def charge_tds_redirected? = charge&.tds_redirected? || false

    #: -> bool
    def charge_dcc_decision? = charge&.dcc_decision? || false

    #: -> bool
    def charge_blik_decision? = charge&.blik_decision? || false

    #: -> bool
    def charge_blik_redirected? = charge&.blik_redirected? || false

    #: -> bool
    def charge_transfer_redirected? = charge&.transfer_redirected? || false

    #: -> bool
    def charge_rejected? = charge&.rejected? || false

    #: -> bool
    def charge_failed? = charge&.failed? || false

    #: -> bool
    def charge_resigned? = charge&.resigned? || false

    #: -> bool
    def charge_discarded? = charge&.discarded? || false

    #: -> bool
    def charge_reversed? = charge&.reversed? || false

    #: -> bool
    def charge_refunded? = charge&.refunded? || false

    #: -> bool
    def charge_refund_executed? = charge&.refund_executed? || false

    #: -> bool
    def charge_refund_rejected? = charge&.refund_rejected? || false

    #: -> bool
    def charge_success? = charge&.success? || false

    #: -> bool
    def charge_pending? = charge&.pending? || false

    #: -> bool
    def charge_declined? = charge&.declined? || false

    private

    # @abstract
    #: -> Model::Charge?
    def charge = super
  end
end
