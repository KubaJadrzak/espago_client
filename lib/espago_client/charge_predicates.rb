# typed: strict
# frozen_string_literal: true

module EspagoClient
  # What happened to a charge, for a response or a back request that carries one.
  # @abstract
  module ChargePredicates
    Model::Charge::STATES.each do |name|
      define_method(:"charge_#{name}?") do
        #: self as ChargePredicates
        charge&.state == name
      end
    end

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
