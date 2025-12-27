module Browser
  class UserContent
    def initialize(user_content_dir)
      @directory = user_content_dir
    end

    def scripts
      Dir["#{@directory}/*.js"].map { |path|
        content, patterns = parse_resource(path)
        WebKitGtk::UserScript.new(content, :top_frame, :end, patterns[:allow], patterns[:deny])
      }
    end

    def style_sheets
      Dir["#{@directory}/*.css"].map { |path|
        content, patterns = parse_resource(path)
        WebKitGtk::UserStyleSheet.new(content, :all_frames, :author, patterns[:allow], patterns[:deny])
      }
    end

    private

      def extract_patterns(lines)
        allow_patterns = lines.filter_map { _1[/^@allow\s+(.+)/, 1]&.strip }
        deny_patterns = lines.filter_map { _1[/^@deny\s+(.+)/, 1]&.strip }
        
        {
          allow: allow_patterns.presence,
          deny: deny_patterns.presence
        }
      end

      def parse_resource(path)
        lines = File.readlines(path)
        patterns = extract_patterns(lines)
        content = lines.reject { _1.start_with?("@allow", "@deny") }.join
        
        [content, patterns]
      end
  end
end
