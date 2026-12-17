# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Env
    DEFAULT_OPEN_TIMEOUT = 10
    DEFAULT_READ_TIMEOUT = 30
    DEFAULT_WRITE_TIMEOUT = 30

    #: String
    attr_reader :base_url

    #: String
    attr_reader :app_id

    #: String
    attr_reader :password

    #: Numeric
    attr_reader :open_timeout

    #: Numeric
    attr_reader :read_timeout

    #: Numeric
    attr_reader :write_timeout

    #: Connection
    attr_reader :connection

    #: (base_url: String, app_id: String, password: String, ?open_timeout: Numeric, ?read_timeout: Numeric, ?write_timeout: Numeric) -> void
    def initialize(base_url:, app_id:, password:, open_timeout: DEFAULT_OPEN_TIMEOUT, read_timeout: DEFAULT_READ_TIMEOUT, write_timeout: DEFAULT_WRITE_TIMEOUT)
      @base_url = validate_base_url(base_url) #: String
      @app_id = validate_presence(:app_id, app_id) #: String
      @password = validate_presence(:password, password) #: String
      @open_timeout = validate_timeout(:open_timeout, open_timeout) #: Numeric
      @read_timeout = validate_timeout(:read_timeout, read_timeout) #: Numeric
      @write_timeout = validate_timeout(:write_timeout, write_timeout) #: Numeric
      @connection = Connection.new(self) #: Connection
    end

    #: -> String
    def inspect
      "#<#{self.class.name} base_url=#{@base_url.inspect} app_id=#{@app_id.inspect}>"
    end

    private

    #: (String url) -> String
    def validate_base_url(url)
      uri = parse_uri(url)
      raise Error, "base_url must be an http or https URL, got #{url.inspect}" unless uri.is_a?(URI::HTTP) && !uri.host.to_s.empty?

      url
    end

    #: (String url) -> URI::Generic?
    def parse_uri(url)
      URI.parse(url)
    rescue URI::InvalidURIError
      nil
    end

    #: (Symbol name, String value) -> String
    def validate_presence(name, value)
      raise Error, "#{name} must not be empty" if value.empty?

      value
    end

    #: (Symbol name, Numeric value) -> Numeric
    def validate_timeout(name, value)
      raise Error, "#{name} must be a positive number of seconds, got #{value.inspect}" unless value.positive?

      value
    end
  end
end
