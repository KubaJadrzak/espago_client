# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # A hosted page where the customer enters the card Espago stores on a client.
    class ClientCardPage < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :id, Shale::Type::String
      attribute :url, Shale::Type::String, doc: 'Where to send the customer.'
      attribute :client, Shale::Type::String
      attribute :store, Shale::Type::String, doc: 'all or recurring.'
      attribute :check, Shale::Type::String, doc: 'nothing or recurring.'
      attribute :title, Shale::Type::String
      attribute :positive_url, Shale::Type::String
      attribute :negative_url, Shale::Type::String
      attribute :used, Shale::Type::Boolean
      attribute :valid_to, Type::EpochTime
      attribute :created_at, Type::EpochTime
    end
  end
end
