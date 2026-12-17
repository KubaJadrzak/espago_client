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
      @errors = errors_from(JSON.parse(@raw_body.to_s))
    rescue JSON::ParserError
      @errors = []
    end

    #: (untyped json) -> Array[Model::Error]
    def errors_from(json)
      case json
      when Array then error_list(json)
      when Hash
        case (errors = json['errors'])
        when Array then error_list(errors)
        when Hash then field_errors(errors)
        else message_error(json['error'])
        end
      else []
      end
    end

    #: (Array[untyped] list) -> Array[Model::Error]
    def error_list(list) = list.grep(Hash).map { |error| Model::Error.from_hash(error) }

    #: (Hash[untyped, untyped] errors) -> Array[Model::Error]
    def field_errors(errors)
      errors.flat_map do |param, messages|
        Array(messages).map { |message| Model::Error.new(param: param.to_s, message: message.to_s) }
      end
    end

    #: (untyped message) -> Array[Model::Error]
    def message_error(message) = message.is_a?(String) ? [Model::Error.new(message:)] : []
  end
end
