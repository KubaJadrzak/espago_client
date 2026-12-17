# typed: true
# frozen_string_literal: true

require 'test_helper'

class EnvTest < Minitest::Test
  def build_env(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret', open_timeout: 10, read_timeout: 30, write_timeout: 30)
    EspagoClient::Env.new(base_url:, app_id:, password:, open_timeout:, read_timeout:, write_timeout:)
  end

  def test_defaults_timeouts
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_equal 10, env.open_timeout
    assert_equal 30, env.read_timeout
    assert_equal 30, env.write_timeout
  end

  def test_accepts_custom_timeouts
    env = build_env(open_timeout: 2, read_timeout: 5.5, write_timeout: 7)

    assert_equal 2, env.open_timeout
    assert_in_delta 5.5, env.read_timeout
    assert_equal 7, env.write_timeout
  end

  def test_rejects_base_url_that_is_not_http
    ['not a url', 'ftp://sandbox.espago.com', 'https://', 'sandbox.espago.com', ''].each do |url|
      error = assert_raises(EspagoClient::Error) { build_env(base_url: url) }

      assert_match(/base_url/, error.message)
    end
  end

  def test_accepts_http_and_https_base_urls
    assert_equal 'http://localhost:3000', build_env(base_url: 'http://localhost:3000').base_url
    assert_equal 'https://secure.espago.com', build_env(base_url: 'https://secure.espago.com').base_url
  end

  def test_rejects_empty_credentials
    assert_raises(EspagoClient::Error) { build_env(app_id: '') }
    assert_raises(EspagoClient::Error) { build_env(password: '') }
  end

  def test_rejects_non_positive_timeouts
    [0, -1].each do |seconds|
      assert_raises(EspagoClient::Error) { build_env(open_timeout: seconds) }
      assert_raises(EspagoClient::Error) { build_env(read_timeout: seconds) }
      assert_raises(EspagoClient::Error) { build_env(write_timeout: seconds) }
    end
  end

  def test_inspect_hides_password
    inspected = build_env.inspect

    assert_includes inspected, 'ms_app'
    refute_includes inspected, 'secret'
  end

  def test_builds_one_connection_and_reuses_it
    env = build_env

    assert_instance_of EspagoClient::Connection, env.connection
    assert_same env.connection, env.connection
  end
end
