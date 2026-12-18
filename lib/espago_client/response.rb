# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Response
    extend T::Generic

    Body = type_member

    SUCCESS_STATUSES = 200..299 #: Range[Integer]
    CLIENT_ERROR_STATUSES = 400..499 #: Range[Integer]
    SERVER_ERROR_STATUSES = 500..599 #: Range[Integer]

    #: Integer?
    attr_reader :http_status

    #: String?
    attr_reader :raw_body

    #: Body?
    attr_reader :body

    #: Array[Model::Error]
    attr_reader :api_errors

    #: Symbol?
    attr_reader :http_error

    #: (Connection::Result result, ^(String raw_body) -> Body parse_body) -> void
    def initialize(result, parse_body)
      @http_status = result.status #: Integer?
      @raw_body = result.body #: String?
      @body = nil #: Body?
      @api_errors = [] #: Array[Model::Error]
      @http_error = result.error #: Symbol?
      classify(parse_body) if @http_error.nil?
    end

    #: -> bool
    def request_succeeded? = @http_error.nil?

    #: -> bool
    def request_failed? = @http_error == :client_error

    #: -> bool
    def request_uncertain? = !request_succeeded? && !request_failed?

    private

    #: -> bool
    def not_found? = @http_status == 404

    #: (^(String raw_body) -> Body parse_body) -> void
    def classify(parse_body)
      case @http_status
      when SUCCESS_STATUSES then read_body(parse_body)
      when CLIENT_ERROR_STATUSES
        @http_error = :client_error
        read_api_errors
      when SERVER_ERROR_STATUSES then @http_error = :server_error
      else @http_error = :unexpected_status
      end
    end

    #: (^(String raw_body) -> Body parse_body) -> void
    def read_body(parse_body)
      @body = parse_body.call(@raw_body.to_s)
    rescue ParseError
      @http_error = :parse_error
    end

    #: -> void
    def read_api_errors
      @api_errors = errors_from(JSON.parse(@raw_body.to_s))
    rescue JSON::ParserError
      @api_errors = []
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
