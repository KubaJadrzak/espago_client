# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ConnectionTest < Minitest::Test
  #: -> void
  def test_sends_fixed_headers_and_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges').to_return(status: 201, body: '{"id":"pay_1"}')

    env.connection.call(http_method: :post, path: 'api/charges', body: '{"amount":"10.00"}')

    assert_requested(
      :post,
      'https://sandbox.espago.com/api/charges',
      body:    '{"amount":"10.00"}',
      headers: {
        'Authorization' => 'Basic bXNfYXBwOnNlY3JldA==',
        'Accept'        => 'application/vnd.espago.v3+json',
        'Content-Type'  => 'application/json',
        'User-Agent'    => "espago_client/#{EspagoClient::VERSION}",
      },
    )
  end

  #: -> void
  def test_returns_status_and_raw_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_return(status: 200, body: '{"id":"pay_1"}')

    result = env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal 200, result.status
    assert_equal '{"id":"pay_1"}', result.body
    assert_nil result.error
  end

  #: -> void
  def test_sends_the_query_as_url_parameters
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges')
      .with(query: { page: '2', client: 'cli_1' })
      .to_return(status: 200, body: '{}')

    result = env.connection.call(http_method: :get, path: 'api/charges', query: { page: 2, client: 'cli_1' })

    assert_equal 200, result.status
  end

  #: -> void
  def test_returns_error_statuses_without_raising
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/charges').to_return(status: 422, body: '{"errors":[]}')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_return(status: 503, body: 'Service Unavailable')

    unprocessable = env.connection.call(http_method: :post, path: 'api/charges', body: '{}')
    unavailable = env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal 422, unprocessable.status
    assert_equal '{"errors":[]}', unprocessable.body
    assert_nil unprocessable.error
    assert_equal 503, unavailable.status
    assert_equal 'Service Unavailable', unavailable.body
    assert_nil unavailable.error
  end

  #: -> void
  def test_maps_read_timeout_to_timeout
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_raise(Net::ReadTimeout)

    result = env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal :timeout, result.error
    assert_nil result.status
    assert_nil result.body
  end

  #: -> void
  def test_maps_write_timeout_to_timeout
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_raise(Net::WriteTimeout)

    result = env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal :timeout, result.error
    assert_nil result.status
    assert_nil result.body
  end

  #: -> void
  def test_maps_open_timeout_to_connection_failed
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_timeout

    result = env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal :connection_failed, result.error
    assert_nil result.status
    assert_nil result.body
  end

  #: -> void
  def test_maps_connection_failure_to_error
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_raise(Errno::ECONNREFUSED)

    result = env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal :connection_failed, result.error
    assert_nil result.status
    assert_nil result.body
  end

  #: -> void
  def test_maps_ssl_failure_to_error
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_raise(OpenSSL::SSL::SSLError)

    result = env.connection.call(http_method: :get, path: 'api/charges/pay_1')

    assert_equal :ssl_error, result.error
    assert_nil result.status
    assert_nil result.body
  end

  #: -> void
  def test_lets_other_exceptions_propagate
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:get, 'https://sandbox.espago.com/api/charges/pay_1').to_raise(ArgumentError)

    assert_raises(ArgumentError) { env.connection.call(http_method: :get, path: 'api/charges/pay_1') }
  end

  #: -> void
  def test_applies_env_timeouts_to_faraday
    env = EspagoClient::Env.new(
      base_url:      'https://sandbox.espago.com',
      app_id:        'ms_app',
      password:      'secret',
      open_timeout:  3,
      read_timeout:  4,
      write_timeout: 5,
    )

    options = env.connection.instance_variable_get(:@faraday).options

    assert_equal 3, options.open_timeout
    assert_equal 4, options.read_timeout
    assert_equal 5, options.write_timeout
  end
end
