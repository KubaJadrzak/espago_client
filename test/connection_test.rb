# typed: true
# frozen_string_literal: true

require 'test_helper'

class ConnectionTest < Minitest::Test
  BASE_URL = 'https://sandbox.espago.com'

  def setup
    @env = EspagoClient::Env.new(
      base_url:      BASE_URL,
      app_id:        'ms_app',
      password:      'secret',
      open_timeout:  3,
      read_timeout:  4,
      write_timeout: 5,
    )
  end

  def test_sends_fixed_headers_and_body
    stub_request(:post, "#{BASE_URL}/api/charges").to_return(status: 201, body: '{"id":"pay_1"}')

    @env.connection.call(http_method: :post, path: 'api/charges', body: '{"amount":"10.00"}')

    assert_requested(
      :post,
      "#{BASE_URL}/api/charges",
      body:    '{"amount":"10.00"}',
      headers: {
        'Authorization' => 'Basic bXNfYXBwOnNlY3JldA==',
        'Accept'        => 'application/vnd.espago.v3+json',
        'Content-Type'  => 'application/json',
        'User-Agent'    => "espago_client/#{EspagoClient::VERSION}",
      },
    )
  end

  def test_returns_status_and_raw_body
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_return(status: 200, body: '{"id":"pay_1"}')

    result = @env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal 200, result.status
    assert_equal '{"id":"pay_1"}', result.body
    assert_nil result.error
  end

  def test_sends_the_query_as_url_parameters
    stub_request(:get, "#{BASE_URL}/api/charges").with(query: { page: '2', client: 'cli_1' }).to_return(status: 200, body: '{}')

    result = @env.connection.call(http_method: :get, path: 'api/charges', query: { page: 2, client: 'cli_1' })

    assert_equal 200, result.status
  end

  def test_returns_error_statuses_without_raising
    stub_request(:post, "#{BASE_URL}/api/charges").to_return(status: 422, body: '{"errors":[]}')
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_return(status: 503, body: 'Service Unavailable')

    unprocessable = @env.connection.call(http_method: :post, path: 'api/charges', body: '{}')
    unavailable = @env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal [422, '{"errors":[]}', nil], [unprocessable.status, unprocessable.body, unprocessable.error]
    assert_equal [503, 'Service Unavailable', nil], [unavailable.status, unavailable.body, unavailable.error]
  end

  def test_maps_read_timeout_to_timeout
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_raise(Net::ReadTimeout)

    assert_transport_error :timeout
  end

  def test_maps_write_timeout_to_timeout
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_raise(Net::WriteTimeout)

    assert_transport_error :timeout
  end

  def test_maps_open_timeout_to_connection_failed
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_timeout

    assert_transport_error :connection_failed
  end

  def test_maps_connection_failure_to_error
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_raise(Errno::ECONNREFUSED)

    assert_transport_error :connection_failed
  end

  def test_maps_ssl_failure_to_error
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_raise(OpenSSL::SSL::SSLError)

    assert_transport_error :ssl_error
  end

  def test_lets_other_exceptions_propagate
    stub_request(:get, "#{BASE_URL}/api/charges/pay_1").to_raise(ArgumentError)

    assert_raises(ArgumentError) { @env.connection.call(http_method: :get, path: 'api/charges/pay_1') }
  end

  def test_applies_env_timeouts_to_faraday
    options = @env.connection.instance_variable_get(:@faraday).options

    assert_equal [3, 4, 5], [options.open_timeout, options.read_timeout, options.write_timeout]
  end

  private

  def assert_transport_error(error)
    result = @env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal [nil, nil, error], [result.status, result.body, result.error]
  end
end
