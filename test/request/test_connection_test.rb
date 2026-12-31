# typed: strict
# frozen_string_literal: true

require 'test_helper'

class TestConnectionTest < Minitest::Test
  #: -> void
  def test_posts_no_body_and_passes
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/test').to_return(status: 200, body: File.read('test/fixtures/connection_test_passed.json'))

    request = EspagoClient::Request::TestConnection.new(env:)
    response = request.call.response

    assert_nil request.body
    assert_requested(:post, 'https://sandbox.espago.com/api/test') { |sent| sent.body.nil? || sent.body.empty? }
    assert_instance_of EspagoClient::Request::TestConnection::Response, response

    result = response.body #: as !nil

    assert_predicate result, :passed?
    assert_empty result.warnings
  end

  #: -> void
  def test_wrong_credentials_succeed_with_a_failed_state
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/test').to_return(status: 200, body: File.read('test/fixtures/connection_test_failed.json'))

    response = EspagoClient::Request::TestConnection.new(env:).call.response
    result = response.body #: as !nil
    warnings = result.warnings #: as !nil

    assert_predicate response, :request_succeeded?
    refute_predicate result, :passed?
    assert_equal([['Access denied', 'Wrong app_id or password.']], warnings.map { |warning| [warning.title, warning.message] })
  end
end
