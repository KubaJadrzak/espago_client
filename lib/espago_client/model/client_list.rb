# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    class ClientList < Shale::Mapper
      include Shale::Builder
      extend Parsing

      attribute :count, Shale::Type::Integer, doc: 'Number of clients on every page together.'
      attribute :clients, Client, collection: true
    end
  end
end
