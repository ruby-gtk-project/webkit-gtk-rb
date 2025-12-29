# Read/Write Modes for Existing File
# 
# |------|-----------|----------|----------|----------|-----------|
# | R/W  | Initial   |          | Initial  |          | Initial   |
# | Mode | Truncate? |  Read    | Read Pos |  Write   | Write Pos |
# |------|-----------|----------|----------|----------|-----------|
# | 'r'  |    No     | Anywhere |    0     |   Error  |     -     |
# | 'w'  |    Yes    |   Error  |    -     | Anywhere |     0     |
# | 'a'  |    No     |   Error  |    -     | End only |    End    |
# | 'r+' |    No     | Anywhere |    0     | Anywhere |     0     |
# | 'w+' |    Yes    | Anywhere |    0     | Anywhere |     0     |
# | 'a+' |    No     | Anywhere |   End    | End only |    End    |
# |------|-----------|----------|----------|----------|-----------|
# 
# Read/Write Modes for \File To Be Created
# 
# |------|----------|----------|----------|-----------|
# | R/W  |          | Initial  |          | Initial   |
# | Mode |  Read    | Read Pos |  Write   | Write Pos |
# |------|----------|----------|----------|-----------|
# | 'w'  |   Error  |    -     | Anywhere |     0     |
# | 'a'  |   Error  |    -     | End only |     0     |
# | 'w+' | Anywhere |    0     | Anywhere |     0     |
# | 'a+' | Anywhere |    0     | End only |    End    |
# |------|----------|----------|----------|-----------|
#
# Integer Access Modes:
#
# When mode is an integer it must be one or more of the following constants, 
# which may be combined by the bitwise OR operator |:
# 
# File::RDONLY: Open for reading only.
# File::WRONLY: Open for writing only.
# File::RDWR:   Open for reading and writing.
# File::APPEND: Open for appending only.
# File::CREAT:  Create file if it does not exist.
# File::EXCL:   Raise an exception if File::CREAT is given and the file exists.
# Examples:
#   File.new('t.txt', File::RDONLY)
#   File.new('t.tmp', File::RDWR | File::CREAT | File::EXCL)
#
module Browser
  module Jsonl
    def ensure_file_exists(path)
      @_jsonl_path = path
      File.exist?(@_jsonl_path) || File.write(@_jsonl_path, "")
    end

    def write_jsonl(records)
      tmp = "#{@_jsonl_path}.tmp.#{$$}"

      File.open(tmp, "wb") do |file|
        records.each do |record|
          file.write(record.to_json + "\n")
        end
      end

      File.rename(tmp, @_jsonl_path)
    end

    def build_record_constant(attributes = {})
      raise "not implemented"
    end

    def parse_jsonl_line(line)
      build_record_constant(JSON.parse(line))
    rescue JSON::ParserError
      build_record_constant(
        build_record_constant.to_h.transform_values do
        "(invalid json) #{ line.to_s.strip }"
        end
      )
    end

    def read_jsonl
      File
        .read(@_jsonl_path)
        .lines
        .map(&:strip)
        .reject(&:empty?)
        .map { parse_jsonl_line(_1) }
    end

  end
end
