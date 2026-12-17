# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Response
    extend T::Generic

    Body = type_member

    SUCCESS_STATUSES = 200..299 #: Range[Integer]
    FAILURE_STATUSES = 400..499 #: Range[Integer]
    SERVER_ERROR_STATUSES = 500..599 #: Range[Integer]

    #: Integer?
    attr_reader :status

    #: String?
    attr_reader :raw_body

    #: Body?
    attr_reader :body

    #: Array[Model::Error]
    attr_reader :errors

    #: Symbol?
    attr_reader :error

    #: (Connection::Result result, ^(String raw_body) -> Body parse_body) -> void
    def initialize(result, parse_body)
      @status = result.status #: Integer?
      @raw_body = result.body #: String?
      @body = nil #: Body?
      @errors = [] #: Array[Model::Error]
      @error = result.error #: Symbol?
      classify(parse_body) if @error.nil?
    end

    #: -> bool
    def success?
      @error.nil? && SUCCESS_STATUSES.cover?(@status)
    end

    #: -> bool
    def failure?
      @error.nil? && FAILURE_STATUSES.cover?(@status)
    end

    #: -> bool
    def uncertain?
      !@error.nil?
    end

    private

    #: (^(String raw_body) -> Body parse_body) -> void
    def classify(parse_body)
      case @status
      when SUCCESS_STATUSES then read_body(parse_body)
      when FAILURE_STATUSES then read_errors
      when SERVER_ERROR_STATUSES then @error = :server_error
      else @error = :unexpected_status
      end
    end

    #: (^(String raw_body) -> Body parse_body) -> void
    def read_body(parse_body)
      @body = parse_body.call(@raw_body.to_s)
    rescue ParseError
      @error = :parse_error
    end

    #: -> void
    def read_errors
      @errors = Model::ErrorList.from_hash(Json.parse_object(@raw_body.to_s)).errors || []
    rescue ParseError
      @errors = []
    end
  end
end
