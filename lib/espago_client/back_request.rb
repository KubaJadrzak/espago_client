# typed: strict
# frozen_string_literal: true

module EspagoClient
  class BackRequest
    include ChargePredicates

    #: Model::Charge
    attr_reader :body

    #: String
    attr_reader :raw_body

    #: (String raw_body) -> void
    def initialize(raw_body)
      @raw_body = raw_body
      @body = Model::Charge.parse(raw_body) #: Model::Charge
    end

    private

    # @override
    #: -> Model::Charge
    def charge = @body
  end
end
