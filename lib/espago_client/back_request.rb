# typed: strict
# frozen_string_literal: true

module EspagoClient
  # A charge that Espago posted to the app's back request URL.
  class BackRequest
    include ChargePredicates

    #: Model::Charge
    attr_reader :body

    #: String
    attr_reader :raw_body

    # Takes the raw request body, such as request.raw_post in Rails. Raises ParseError when it isn't a charge.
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
