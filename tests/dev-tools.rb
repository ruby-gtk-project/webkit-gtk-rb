require "webkit2-gtk"

app = Gtk::Application.new("com.example.browser", :flags_none)

app.signal_connect(:activate) do
  window = Gtk::ApplicationWindow.new(app)
  window.set_default_size(1200, 800)

  view = WebKitGtk::WebView.new
  
  # Enable developer extras
  settings = view.settings
  settings.enable_developer_extras = true
  settings.enable_javascript = true
  settings.enable_write_console_messages_to_stdout = true
  
  # Get the inspector and show it
  inspector = view.inspector
  inspector.show
  
  # Or attach it to the window (docked)
  # inspector.attach
  
  view.load_uri("https://secure.tradeportal.pro")
  
  window.add(view)
  window.show_all
end

app.run
