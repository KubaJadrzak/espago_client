# typed: strict
# frozen_string_literal: true

module EspagoClient
  class Connection
    ACCEPT = 'application/vnd.espago.v3+json'
    CONTENT_TYPE = 'application/json'
    USER_AGENT = "espago_client/#{VERSION}".freeze #: String

    #: (Env env) -> void
    def initialize(env)
      @faraday = build_faraday(env) #: Faraday::Connection
    end

    #: (http_method: Symbol, path: String, ?body: String?, ?query: Hash[Symbol, String | Integer]) -> Result
    def call(http_method:, path:, body: nil, query: {})
      response = @faraday.run_request(http_method, path, body, nil) { |request| request.params.update(query) }
      Result.new(status: response.status, body: response.body, error: nil)
    rescue Faraday::TimeoutError
      Result.new(status: nil, body: nil, error: :timeout)
    rescue Faraday::SSLError
      Result.new(status: nil, body: nil, error: :ssl_error)
    rescue Faraday::ConnectionFailed
      Result.new(status: nil, body: nil, error: :connection_failed)
    end

    private

    #: (Env env) -> Faraday::Connection
    def build_faraday(env)
      Faraday.new(
        url:     env.base_url,
        headers: headers(env),
        request: {
          open_timeout:  env.open_timeout,
          read_timeout:  env.read_timeout,
          write_timeout: env.write_timeout,
        },
      ) do |builder|
        builder.adapter :net_http
      end
    end

    #: (Env env) -> Hash[String, String]
    def headers(env)
      {
        'Authorization' => "Basic #{["#{env.app_id}:#{env.password}"].pack('m0')}",
        'Accept'        => ACCEPT,
        'Content-Type'  => CONTENT_TYPE,
        'User-Agent'    => USER_AGENT,
      }
    end
  end
end
