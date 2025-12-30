#!/usr/bin/env ruby
# frozen_string_literal: true

# Converts Chrome bookmarks HTML export to JSONL format.
#
# Usage:
#   ./bookmarks_to_jsonl.rb bookmarks.html > bookmarks.jsonl
#   cat bookmarks.html | ./bookmarks_to_jsonl.rb > bookmarks.jsonl
#   ./bookmarks_to_jsonl.rb bookmarks.html | jq .  # pretty print
#
# Output (one JSON object per line):
#   {"url":"https://example.com","title":"Example","added_at":"2025-11-16T12:45:26+00:00","icon":"data:image/png;base64,..."}
#
# To export bookmarks from Chrome:
#   1. Open chrome://bookmarks
#   2. Click the three-dot menu (top right)
#   3. Select "Export bookmarks"

require 'json'
require 'time'

class BookmarkParser
  BOOKMARK_PATTERN = /<DT><A\s+HREF="(?<url>[^"]+)"(?<attrs>[^>]*)>(?<title>[^<]*)<\/A>/i

  def initialize(html)
    @html = html
  end

  def bookmarks
    @html.scan(BOOKMARK_PATTERN).lazy.map { |url, attrs, title| build_bookmark(url, attrs, title) }
  end

  private

  def build_bookmark(url, attrs, title)
    {
      uri: url,
      description: decode_entities(title),
      added_at: extract_timestamp(attrs, 'ADD_DATE'),
      icon: extract_attr(attrs, 'ICON')
    }.compact
  end

  def extract_attr(attrs, name)
    match = attrs.match(/#{name}="([^"]*)"/)
    match&.[](1)
  end

  def extract_timestamp(attrs, name)
    raw = extract_attr(attrs, name)
    raw && Time.at(raw.to_i).iso8601
  end

  def decode_entities(text)
    text
      .gsub('&amp;', '&')
      .gsub('&lt;', '<')
      .gsub('&gt;', '>')
      .gsub('&#39;', "'")
      .gsub('&quot;', '"')
  end
end

class JsonlWriter
  def initialize(output = $stdout)
    @output = output
  end

  def write(enumerable)
    enumerable.each { |item| @output.puts(JSON.generate(item)) }
  end
end

html = ARGF.read
parser = BookmarkParser.new(html)
writer = JsonlWriter.new

writer.write(parser.bookmarks)
