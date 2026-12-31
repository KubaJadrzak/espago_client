# typed: strict
# frozen_string_literal: true

require 'test_helper'

class EnvTest < Minitest::Test
  #: -> void
  def test_defaults_timeouts
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_equal 10, env.open_timeout
    assert_equal 30, env.read_timeout
    assert_equal 30, env.write_timeout
  end

  #: -> void
  def test_accepts_custom_timeouts
    env = EspagoClient::Env.new(
      base_url:      'https://sandbox.espago.com',
      app_id:        'ms_app',
      password:      'secret',
      open_timeout:  2,
      read_timeout:  5.5,
      write_timeout: 7,
    )

    assert_equal 2, env.open_timeout
    assert_in_delta 5.5, env.read_timeout
    assert_equal 7, env.write_timeout
  end

  #: -> void
  def test_rejects_base_url_that_is_not_http
    ['not a url', 'ftp://sandbox.espago.com', 'https://', 'sandbox.espago.com', ''].each do |url|
      error = assert_raises(EspagoClient::Error) { EspagoClient::Env.new(base_url: url, app_id: 'ms_app', password: 'secret') }

      assert_match(/base_url/, error.message)
    end
  end

  #: -> void
  def test_accepts_http_and_https_base_urls
    local = EspagoClient::Env.new(base_url: 'http://localhost:3000', app_id: 'ms_app', password: 'secret')
    production = EspagoClient::Env.new(base_url: 'https://secure.espago.com', app_id: 'ms_app', password: 'secret')

    assert_equal 'http://localhost:3000', local.base_url
    assert_equal 'https://secure.espago.com', production.base_url
  end

  #: -> void
  def test_rejects_empty_credentials
    assert_raises(EspagoClient::Error) { EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: '', password: 'secret') }
    assert_raises(EspagoClient::Error) { EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: '') }
  end

  #: -> void
  def test_rejects_non_positive_timeouts
    [0, -1].each do |seconds|
      assert_raises(EspagoClient::Error) do
        EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret', open_timeout: seconds)
      end
      assert_raises(EspagoClient::Error) do
        EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret', read_timeout: seconds)
      end
      assert_raises(EspagoClient::Error) do
        EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret', write_timeout: seconds)
      end
    end
  end

  #: -> void
  def test_inspect_hides_password
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_includes env.inspect, 'ms_app'
    refute_includes env.inspect, 'secret'
  end

  #: -> void
  def test_builds_one_connection_and_reuses_it
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_instance_of EspagoClient::Connection, env.connection
    assert_same env.connection, env.connection
  end
end
