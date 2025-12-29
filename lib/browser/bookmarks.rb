require_relative './bookmarks/list'

module Browser
  class Bookmarks
    def initialize(path)
      @path = path
    end

    def add(uri, title)
      File.open(@path, "a") do |file|
        file.puts(
          JSON.generate({
            uri: uri,
            title: title,
            created_at: Time.now.iso8601
          })
        )
      end
    end

    def remove(uri)
      if File.exist?(@path)
        entries = all.reject { _1[:uri] == uri }
        File.write(@path, entries.map { JSON.generate(_1) }.join("\n") + "\n")
      end
    end

    def all
      if File.exist?(@path)
        File.readlines(@path).filter_map { JSON.parse(_1, symbolize_names: true) rescue nil }
      else
        []
      end
    end

    def search(query)
      all.select { _1[:uri].include?(query) || _1[:title]&.include?(query) }
    end

    def bookmarked?(uri)
      all.any? { _1[:uri] == uri }
    end
  end
end
