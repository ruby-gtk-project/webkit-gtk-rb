require "webkit2-gtk"

# # Execute JavaScript and get result
# @view.evaluate_javascript(
#   "document.title",
#   -1,           # length (-1 for null-terminated)
#   nil,          # world name
#   nil,          # source URI
#   nil           # cancellable
# ) do |view, result|
#   value = view.evaluate_javascript_finish(result)
#   puts "Title: #{value.to_string}"
# end

# Or fire-and-forget
# @view.run_javascript("alert('Hello from Ruby!')")

class Browser
  def initialize
    @app = Gtk::Application.new("com.example.browser", :flags_none)
    @app.signal_connect(:activate) { setup_window }
  end

  def setup_window
    @window = Gtk::ApplicationWindow.new(@app)
    @window.set_default_size(1200, 800)

    @view = WebKitGtk::WebView.new
    configure_settings
    setup_user_content
    setup_message_handler

    @view.load_uri("https://example.com")
    @window.add(@view)
    @window.show_all
  end

  def configure_settings
    settings = @view.settings
    settings.enable_developer_extras = true
    settings.enable_javascript = true
  end

  def setup_user_content
    content_manager = @view.user_content_manager

    # Inject CSS
    css = WebKitGtk::UserStyleSheet.new(
      "body { background: #1a1a2e !important; }",
      :all_frames,
      :user,
      nil,  # allowlist
      nil   # blocklist
    )
    content_manager.add_style_sheet(css)

    # Inject JavaScript that runs at document start
    js = WebKitGtk::UserScript.new(
      <<~JS,
        console.log('Extension loaded!');
        
        window.addEventListener('DOMContentLoaded', () => {
          // Send message to Ruby
          window.webkit.messageHandlers.rubyHandler.postMessage({
            type: 'pageLoaded',
            url: window.location.href,
            title: document.title
          });
        });
      JS
      :all_frames,
      :start,
      nil,
      nil
    )
    content_manager.add_script(js)
  end

  def setup_message_handler
    content_manager = @view.user_content_manager
    
    content_manager.register_script_message_handler("rubyHandler")
    content_manager.signal_connect("script-message-received::rubyHandler") do |_, result|
      value = result.js_value
      puts "Received from JS: #{value.to_json}"
    end
  end

  def build = @app.run
end

Browser.new.run
