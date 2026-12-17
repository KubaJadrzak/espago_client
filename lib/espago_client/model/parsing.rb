# typed: strict
# frozen_string_literal: true

module EspagoClient
  module Model
    module Parsing
      extend T::Generic
      extend T::Helpers

      has_attached_class!(:out)
      requires_ancestor { T.class_of(Shale::Mapper) }

      # Parses Espago's raw JSON. Raises ParseError when it can't.
      #: (String raw_body) -> instance
      def parse(raw_body) = from_hash(Json.parse_object(raw_body))
    end
  end
end
