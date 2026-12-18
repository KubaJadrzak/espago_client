# typed: true
# frozen_string_literal: true

require 'test_helper'

class TestConnectionTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/test".freeze

  def test_posts_no_body_and_passes
    stub_request(:post, URL).to_return(status: 200, body: fixture('connection_test_passed'))

    request = EspagoClient::Request::TestConnection.new(env: build_env)
    result = request.call.response.body #: as !nil

    assert_nil request.body
    assert_requested(:post, URL) { |sent| sent.body.nil? || sent.body.empty? }
    assert_predicate result, :passed?
    assert_empty result.warnings
  end

  def test_wrong_credentials_succeed_with_a_failed_state
    stub_request(:post, URL).to_return(status: 200, body: fixture('connection_test_failed'))

    response = EspagoClient::Request::TestConnection.new(env: build_env).call.response
    result = response.body #: as !nil

    assert_predicate response, :request_succeeded?
    refute_predicate result, :passed?
    assert_equal([['Access denied', 'Wrong app_id or password.']], (result.warnings || []).map { |warning| [warning.title, warning.message] })
  end
end
