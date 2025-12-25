#!/usr/bin/env ruby

ENV['GTK_A11Y'] = 'none'

require 'fileutils'
require 'uri'
require 'webkit-gtk'
require 'drb/drb'
require 'listen'
require 'active_support/all'
require 'cgi'

require 'gtk4'

require_relative 'user_content'
require_relative 'history'
require_relative 'bookmarks'
require_relative 'bookmarks/dialog'
require_relative 'bookmarks/sidebar'

USER_CONTENT_DIR = "/root/.browser/user_content"
SOCKET_DIR = "/root/tmp/browsers"
DATA_DIR = "/root/.browser/data"

FileUtils.mkdir_p(DATA_DIR)
FileUtils.mkdir_p(USER_CONTENT_DIR)
FileUtils.mkdir_p(SOCKET_DIR)

ENV['WEBKIT_DATA_DIR'] = DATA_DIR

class Browser
  def initialize(initial_uri:)
    @initial_uri = initial_uri
  end

  def user_content = @user_content ||= UserContent.new(USER_CONTENT_DIR)
  def history = @history ||= History.new("#{DATA_DIR}/history.json")
  def bookmarks = @bookmarks ||= Bookmarks.new("#{DATA_DIR}/bookmarks.jsonl")

  def app = @app ||= Gtk::Application.new("email.kremlin.git.webkit-gtk-rb", :default_flags)
  def window = @window ||= Gtk::ApplicationWindow.new(app)
  def entry = @entry ||= Gtk::Entry.new

  def back_btn = @back_btn ||= Gtk::Button.new(label: "←")
  def forward_btn = @forward_btn ||= Gtk::Button.new(label: "→")
  def refresh_btn = @refresh_btn ||= Gtk::Button.new(label: "↻")
  def stop_btn = @stop_btn ||= Gtk::Button.new(label: "✕")
  def bookmark_btn = @bookmark_btn ||= Gtk::Button.new(label: "☆")

  def navbar
    @navbar ||= Gtk::HeaderBar.new.tap do |nav|
      nav.pack_start(sidebar_toggle)
      nav.pack_start(back_btn)
      nav.pack_start(forward_btn)
      nav.pack_start(refresh_btn)
      nav.pack_start(stop_btn)
      nav.pack_start(bookmark_btn)

      nav.title_widget = entry

      back_btn.signal_connect(:clicked) { back }
      forward_btn.signal_connect(:clicked) { forward }
      refresh_btn.signal_connect(:clicked) { reload }
      stop_btn.signal_connect(:clicked) { stop }
      bookmark_btn.signal_connect(:clicked) { toggle_bookmark }

      update_nav_buttons
    end
  end

  def content_pane
    @content_pane ||= Gtk::Paned.new(:horizontal).tap do |pane|
      pane.start_child = sidebar
      pane.end_child = web_view
      pane.position = 250
      pane.vexpand = true
    end
  end

  def toggle_bookmark
    uri = web_view.uri
    if uri
      if bookmarks.bookmarked?(uri)
        bookmarks.remove(uri)
      else
        bookmarks.add(uri, web_view.title)
      end

      update_bookmark_button
    end
  end

  def update_bookmark_button
    bookmark_btn.label = bookmarks.bookmarked?(web_view.uri) ? "★" : "☆"
  end

  def sidebar_toggle
    @sidebar_toggle ||= Gtk::ToggleButton.new(label: "☰").tap do |btn|
      btn.active = true
    end
  end

  def sidebar
    @sidebar ||= Gtk::Box.new(:vertical).tap do |box|
      box.set_size_request(250, -1)
    end
  end


  def web_view
    @web_view ||= WebKitGtk::WebView.new.tap do |view|
      view.settings.enable_developer_extras = true
      view.settings.enable_write_console_messages_to_stdout = true

      user_content.scripts.each { view.user_content_manager.add_script(_1) }
      user_content.style_sheets.each { view.user_content_manager.add_style_sheet(_1) }
    end
  end

  def run
    app.signal_connect(:activate) do
      window.set_default_size(700,700)
      window.titlebar = navbar
      window.child = content_pane

      Gtk::EventControllerKey.new.tap do |c|
        c.signal_connect(:key_pressed) do |_, keyval, keycode, state|
          handle_shortcut(state, keyval)
        end
      end.then { |x| window.add_controller(x) }

      if @initial_uri.scheme.nil? && File.exist?(@initial_uri.path)
        web_view.load_html(File.read(@initial_uri.path), "file://#{@initial_uri.path}")
      else
        web_view.load_uri(normalize_uri(@initial_uri.to_s))
      end

      window.present
    end

    entry.signal_connect(:activate) do
      web_view.load_uri(normalize_uri(entry.text))
    end

    web_view.signal_connect("load-changed") do |_, event|
      entry.text = web_view.uri if web_view.uri
      update_nav_buttons

      if event == :finished && web_view.uri
        history.add(web_view.uri, web_view.title)
      end
    end

    web_view.signal_connect("load-failed") do |_, _, failed_uri, error|
      puts "Load failed: #{failed_uri} - #{error.message}"
    end

    sidebar_toggle.signal_connect(:toggled) do
      sidebar.visible = sidebar_toggle.active?
    end

    app.run
  end

  def normalize_uri(input)
    case input
    when /\A\w+:\/\//  then input              # already has a scheme
    when /\A\//        then "file://#{input}"  # local file path
    when /\Alocalhost/ then "http://#{input}"  # localhost
    when /\./          then "https://#{input}" # assume domain if any dots
    else get_search_string(input)
    end
  end

  def get_search_string(query)
    "https://duckduckgo.com/?q=#{CGI.escape(query)}"
  end

  # --------------------------------
  # Browser Controll Actions
  # --------------------------------
  def navigate(uri) = GLib::Idle.add { web_view.load_uri(uri); false }
  def execute_js(code) = GLib::Idle.add { web_view.evaluate_javascript(code, -1, nil, nil, nil) { |_, result| }; false }
  def reload = GLib::Idle.add { web_view.reload; false }
  def back = GLib::Idle.add { web_view.go_back; false }
  def forward = GLib::Idle.add { web_view.go_forward; false }
  def stop = GLib::Idle.add { web_view.stop_loading; false }
  def open_inspector = GLib::Idle.add { web_view.inspector.show; false }

  # History access (for DRb)
  def history_recent(n = 100) = history.recent(n)
  def history_search(query) = history.search(query)
  def history_clear = history.clear
  def clear_cookies = cookie_manager.delete_all_cookies
  def find_on_page
    GLib::Idle.add {
      controller = web_view.find_controller
      # Could show a find bar and call
      # controller.search(text, options, max_matches)
      false
    }
  end

  def update_nav_buttons
    back_btn.sensitive = web_view.can_go_back?
    forward_btn.sensitive = web_view.can_go_forward?
  end

  def handle_shortcut(state, keyval)
    ctrl = state.control_mask?

    case [ctrl, keyval]
    when [true, Gdk::Keyval::KEY_r] then reload; true
    when [true, Gdk::Keyval::KEY_l] then entry.grab_focus; true
    when [true, Gdk::Keyval::KEY_w] then window.close; true
    when [true, Gdk::Keyval::KEY_Left] then back; true
    when [true, Gdk::Keyval::KEY_Right] then forward; true
    when [true, Gdk::Keyval::KEY_plus] then web_view.zoom_level += 0.1; true
    when [true, Gdk::Keyval::KEY_minus] then web_view.zoom_level -= 0.1; true
    when [true, Gdk::Keyval::KEY_0] then web_view.zoom_level = 1.0; true
    when [true, Gdk::Keyval::KEY_i] then open_inspector; true
    when [true, Gdk::Keyval::KEY_d] then toggle_bookmark; true
    when [true, Gdk::Keyval::KEY_b] then sidebar_toggle.active = !sidebar_toggle.active?; true
    when [false, Gdk::Keyval::KEY_Escape] then stop; true
    else false
    end

  end
end



Browser.new(initial_uri: URI.parse(ARGV.shift || "https://secure.tradeportal.pro/")).tap do |browser|
  FileUtils.mkdir_p(SOCKET_DIR)

  Thread.new {
    DRb.start_service("drbunix://#{SOCKET_DIR}/#{Time.now.to_i}.sock", browser)
    DRb.thread.join
  }
end.run

