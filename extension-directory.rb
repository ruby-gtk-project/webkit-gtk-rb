require "webkit2-gtk"

app = Gtk::Application.new("com.example.browser", :flags_none)

context = WebKit2Gtk::WebContext.default
extensions_dir = File.expand_path("./extensions", __dir__)
context.set_web_extensions_directory(extensions_dir)

# Connect BEFORE the activate signal (must be before any WebView is created)
context.signal_connect("initialize-web-extensions") do |ctx|
  puts "Extensions initializing..."
  # Skip the user data for now
end

app.signal_connect(:activate) do
  window = Gtk::ApplicationWindow.new(app)
  window.set_default_size(1200, 800)

  view = WebKit2Gtk::WebView.new(context: context)
  view.settings.enable_developer_extras = true
  view.load_uri("https://example.com")

  window.add(view)
  window.show_all
end

app.run
