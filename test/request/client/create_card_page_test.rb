# typed: strict
# frozen_string_literal: true

require 'test_helper'

class ClientCreateCardPageTest < Minitest::Test
  #: -> void
  def test_sends_an_existing_client_id
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Client::CreateCardPage.new(env:) do |b|
      b.client = 'cli_1'
      b.title = 'Add a card'
    end

    assert_equal '{"client":"cli_1","title":"Add a card"}', request.body.to_json
  end

  #: -> void
  def test_sends_new_client_details_as_an_object
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')

    request = EspagoClient::Request::Client::CreateCardPage.new(env:) do |b|
      b.client = EspagoClient::Model::ClientDetails.new(description: 'customer 1', email: 'customer@example.com')
      b.store = 'recurring'
    end

    assert_equal '{"client":{"description":"customer 1","email":"customer@example.com"},"store":"recurring"}', request.body.to_json
  end

  #: -> void
  def test_posts_and_parses_the_page
    env = EspagoClient::Env.new(base_url: 'https://sandbox.espago.com', app_id: 'ms_app', password: 'secret')
    stub_request(:post, 'https://sandbox.espago.com/api/clients/card_page').to_return(status: 200, body: File.read('test/fixtures/client_card_page.json'))

    request = EspagoClient::Request::Client::CreateCardPage.new(env:) { |b| b.client = 'cli_1' }
    response = request.call.response

    assert_requested :post, 'https://sandbox.espago.com/api/clients/card_page', body: '{"client":"cli_1"}'
    assert_instance_of EspagoClient::Request::Client::CreateCardPage::Response, response

    page = response.body #: as !nil

    assert_equal 'https://sandbox.espago.com/client_card_page/cpl_a340ahVR5O7vtod4', page.url
    assert_equal 'cli_a34p8KatQxHIWAnQ', page.client
    assert_equal 'all', page.store
    assert_equal Time.at(1_797_631_713), page.valid_to
    refute page.used
  end
end
