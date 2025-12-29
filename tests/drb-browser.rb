#!/usr/bin/env ruby

require 'fileutils'
require 'uri'
require 'webkit2-gtk'
require 'drb/drb'

# conectiong:
# browser = DRbObject.new_with_uri("drbunix:///tmp/browser.sock")
# browser.navigate("https://ruby-lang.org")
# browser.execute_js("document.body.style.background = 'red'")


class Browser
  def initialize(initial_uri:)
    @initial_uri = initial_uri
  end

  def app
    @app ||= Gtk::Application.new("email.kremlin.git.webkit-gtk-rb", :flags_none)
  end

  def web_view
    @web_view ||= WebKitGtk::WebView.new.tap do |view|
      view.settings.enable_developer_extras = true
      view.settings.enable_write_console_messages_to_stdout = true
    end
  end

  def window
    @window ||= Gtk::ApplicationWindow.new(app)
  end

  def box
    @box ||= Gtk::Box.new(:vertical)
  end

  def entry
    @entry ||= Gtk::Entry.new
  end

  def build
    app.signal_connect(:activate) do
      window.set_default_size(700,700)
      window.add(box)

      box.pack_start(entry)

      if @initial_uri.class == URI::Generic
        web_view.load_html(File.read(@initial_uri.path), @initial_uri.to_s)
      else
        web_view.load_uri(@initial_uri.to_s)
      end

      box.pack_start(web_view, expand: true, fill: true)

      window.show_all
    end


    entry.signal_connect(:activate) do
      web_view.load_uri(entry.text)
    end

    web_view.signal_connect("load-changed") do |_, load_event|
      #entry.text = web_view.uri
    end

    web_view.signal_connect("load-failed") do |_, _, failed_uri, error|
      puts "Load failed: #{uri} - #{error.message}"
    end

    app.run
  end

  def navigate(uri) = GLib::Idle.add { @view.load_uri(uri); false }
  def execute_js(code) = GLib::Idle.add { @view.evaluate_javascript(code, -1, nil, nil, nil) { |_, result| }; false }
  def reload = GLib::Idle.add { @view.reload; false }
  def back = GLib::Idle.add { @view.go_back; false }
  def forward = GLib::Idle.add { @view.go_forward; false }
end

Browser.new(initial_uri: URI.parse(ARGV.shift || "https://secure.tradeportal.pro/")).tap do |browser|
  FileUtils.mkdir_p('/root/tmp/browsers')

  Thread.new {
    DRb.start_service("drbunix:///root/tmp/browsers/#{Time.now.to_i}.sock", browser)
    DRb.thread.join
  }
end.run

