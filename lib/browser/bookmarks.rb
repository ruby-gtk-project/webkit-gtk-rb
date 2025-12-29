require_relative './bookmarks/record'
require_relative './bookmarks/list'

module Browser
  class Bookmarks

    include Enumerable
    include Browser::Jsonl

    def each(&) = @records.each(&)

    FILE_PATH = File.expand_path("bookmarks.jsonl", __dir__)

    def initialize(path = FILE_PATH)
      ensure_file_exists(path)
      @records = read_jsonl || []
    end

    def build_record_constant(attributes = {})
      Browser::Bookmarks::Record.new(attributes)
    end

    def add(uri, description)
      unless bookmarked?(uri)
        @records << build_record_constant(
          uri: uri,
          description: description
        )
        write_jsonl(@records)
      end
    end

    def remove(uri)
      if bookmarked?(uri)
        @records = @records.reject do |record|
          record.uri == uri
        end
        write_jsonl(@records)
      end
    end

    def all = self # because Enumerable

    def search(query)
      all.select { _1.uri.include?(query) || _1.title&.include?(query) }
    end

    def bookmarked?(uri)
      all.any? { _1.uri == uri }
    end
  end
end
