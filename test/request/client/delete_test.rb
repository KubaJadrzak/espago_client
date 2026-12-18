# typed: true
# frozen_string_literal: true

require 'test_helper'

class ClientDeleteTest < Minitest::Test
  include TestSupport

  def test_deletes_the_client_and_has_no_response_body
    url = "#{BASE_URL}/api/clients/cli_9d050JomHmRWQFi2"
    stub_request(:delete, url).to_return(status: 204, body: '')

    request = EspagoClient::Request::Client::Delete.new(env: build_env, client_id: 'cli_9d050JomHmRWQFi2')
    response = request.call.response

    assert_nil request.body
    assert_requested :delete, url
    assert_predicate response, :request_succeeded?
    assert_nil response.body
  end

  def test_missing_client_is_a_failure
    stub_request(:delete, "#{BASE_URL}/api/clients/cli_gone").to_return(status: 404, body: '')

    response = EspagoClient::Request::Client::Delete.new(env: build_env, client_id: 'cli_gone').call.response

    assert_predicate response, :request_failed?
    assert_empty response.api_errors
  end

  def test_refuses_an_empty_client_id
    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::Delete.new(env: build_env, client_id: '') }
  end
end
