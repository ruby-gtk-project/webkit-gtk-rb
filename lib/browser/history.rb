module Browser
  class History
    def initialize(path)
      @path = path
    end

    def add(uri, title)
      return if uri.blank? || uri.start_with?("about:")
      
      entry = { uri: uri, title: title, visited_at: Time.now.iso8601 }
      File.open(@path, "a") { _1.puts(JSON.generate(entry)) }
    end

    def all
      return [] unless File.exist?(@path)
      File.readlines(@path).map { JSON.parse(_1, symbolize_names: true) }
    end

    def recent(n = 100) = all.last(n).reverse

    def search(query)
      all.select { _1[:uri].include?(query) || _1[:title]&.include?(query) }.reverse
    end

    def clear = FileUtils.rm_f(@path)
  end
end
