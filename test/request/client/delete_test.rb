# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientDeleteTest < Minitest::Test
  #: -> void
  def test_deletes_the_client_and_has_no_response_body
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:delete, 'https://sandbox.espago.com/api/clients/cli_9d050JomHmRWQFi2').to_return(status: 204, body: '')

    request = EspagoClient::Request::Client::Delete.new(env:, client_id: 'cli_9d050JomHmRWQFi2')
    response = request.call.response

    assert_nil request.body
    assert_requested :delete, 'https://sandbox.espago.com/api/clients/cli_9d050JomHmRWQFi2'
    assert_instance_of EspagoClient::Request::Client::Delete::Response, response
    assert_predicate response, :request_succeeded?
    assert_nil response.body
  end

  #: -> void
  def test_missing_client_is_a_failure
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:delete, 'https://sandbox.espago.com/api/clients/cli_gone').to_return(status: 404, body: '')

    response = EspagoClient::Request::Client::Delete.new(env:, client_id: 'cli_gone').call.response

    assert_predicate response, :request_failed?
    assert_empty response.api_errors
  end

  #: -> void
  def test_refuses_an_empty_client_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    assert_raises(EspagoClient::Error) { EspagoClient::Request::Client::Delete.new(env:, client_id: '') }
  end
end
