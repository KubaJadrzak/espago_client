# typed: true
# frozen_string_literal: true

require 'test_helper'

class ClientCreateCardPageTest < Minitest::Test
  include TestSupport

  URL = "#{TestSupport::BASE_URL}/api/clients/card_page".freeze

  def test_sends_an_existing_client_id
    request = EspagoClient::Request::Client::CreateCardPage.new(env: build_env) do |b|
      b.client = 'cli_1'
      b.title = 'Add a card'
    end

    assert_equal '{"client":"cli_1","title":"Add a card"}', request.body.to_json
  end

  def test_sends_new_client_details_as_an_object
    request = EspagoClient::Request::Client::CreateCardPage.new(env: build_env) do |b|
      b.client = EspagoClient::Model::ClientDetails.new(description: 'customer 1', email: 'customer@example.com')
      b.store = 'recurring'
    end

    assert_equal '{"client":{"description":"customer 1","email":"customer@example.com"},"store":"recurring"}', request.body.to_json
  end

  def test_posts_and_parses_the_page
    stub_request(:post, URL).to_return(status: 200, body: fixture('client_card_page'))

    request = EspagoClient::Request::Client::CreateCardPage.new(env: build_env) { |b| b.client = 'cli_1' }
    page = request.call.response.body #: as !nil

    assert_requested :post, URL, body: '{"client":"cli_1"}'
    assert_equal 'https://sandbox.espago.com/client_card_page/cpl_a340ahVR5O7vtod4', page.url
    assert_equal 'cli_a34p8KatQxHIWAnQ', page.client
    assert_equal 'all', page.store
    assert_equal Time.at(1_797_631_713), page.valid_to
    refute page.used
  end
end
