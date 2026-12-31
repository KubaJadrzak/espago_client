# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    # @abstract
    class Base < Shale::Mapper
      include Shale::Builder

      class << self
        #: (String raw_body) -> instance
        def parse(raw_body) = from_hash(Json.parse_object(raw_body))
      end
    end
  end
end
