require "webkit2-gtk"

module BrowserExtensions
  UserScript = ->(code, inject_time = :start) {
    WebKit2Gtk::UserScript.new(code, :all_frames, inject_time, nil, nil)
  }

  UserStyleSheet = ->(css) {
    WebKit2Gtk::UserStyleSheet.new(css, :all_frames, :user, nil, nil)
  }

  ContentBlocker = ->(json_rules) {
    WebKit2Gtk::UserContentFilter.new(json_rules)
  }
end

class ExtensibleBrowser
  include BrowserExtensions

  EXTENSIONS = [
    UserScript.("console.log('Injected at document start');", :start),
    UserScript.("console.log('Injected at document end');", :end),
    UserStyleSheet.("body { font-family: system-ui !important; }")
  ].freeze

  def initialize(uri: "https://example.com")
    @uri = uri
    @app = Gtk::Application.new("com.example.browser", :flags_none)
    @app.signal_connect(:activate) { activate }
  end

  def activate
    @window = Gtk::ApplicationWindow.new(@app).tap { |w|
      w.set_default_size(1200, 800)
    }

    @view = build_view
    @window.add(@view)
    @window.show_all

    @view.inspector.show  # Open dev tools automatically
  end

  def build_view
    WebKit2Gtk::WebView.new.tap { |view|
      configure_settings(view)
      install_extensions(view)
      view.load_uri(@uri)
    }
  end

  def configure_settings(view)
    view.settings.tap { |s|
      s.enable_developer_extras = true
      s.enable_javascript = true
      s.enable_write_console_messages_to_stdout = true
    }
  end

  def install_extensions(view)
    manager = view.user_content_manager
    
    EXTENSIONS.each { |ext|
      case ext
      when WebKit2Gtk::UserScript then manager.add_script(ext)
      when WebKit2Gtk::UserStyleSheet then manager.add_style_sheet(ext)
      end
    }
  end

  def run = @app.run
end

ExtensibleBrowser.new(uri: ARGV.first || "https://webkitgtk.org/").run
