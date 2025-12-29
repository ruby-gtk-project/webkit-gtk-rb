require_relative './history/record'
require_relative './history/list'

module Browser
  class History

    include Enumerable
    include Browser::Jsonl

    def each(&) = @records.each(&)

    FILE_PATH = File.expand_path("history.jsonl", __dir__)

    def initialize(path = FILE_PATH)
      ensure_file_exists(path)
      @records = read_jsonl || []
    end

    def build_record_constant(attributes = {})
      Browser::History::Record.new(attributes)
    end

    def add(uri, title)
      #if uri.blank? || uri.start_with?("about:")
      #else
      #  entry = { uri: uri, title: title, visited_at: Time.now.iso8601 }
      #  File.open(@path, "a") { _1.puts(JSON.generate(entry)) }
      #end
    end

    def all = self # because Enumerable

    def recent(n = 100) = all.last(n).reverse

    def search(query)
      []
      #all.select { _1[:uri].include?(query) || _1[:title]&.include?(query) }.reverse
    end

    def clear = FileUtils.rm_f(@path)
  end
end
