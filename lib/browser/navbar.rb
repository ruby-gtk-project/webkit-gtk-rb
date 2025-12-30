module Browser
  class Navbar < Browser::View

    def update_nav_buttons
      back_btn.sensitive = @main.web_view.can_go_back?
      forward_btn.sensitive = @main.web_view.can_go_forward?
      stop_btn.sensitive = @main.web_view.loading?
    end

    def new_tab_btn  = @new_tab_btn ||= Gtk::Button.new(label: "+")
    def back_btn     = @back_btn ||= Gtk::Button.new(label: "←")
    def entry = @entry ||= Gtk::Entry.new
    def forward_btn  = @forward_btn ||= Gtk::Button.new(label: "→")
    def refresh_btn  = @refresh_btn ||= Gtk::Button.new(label: "↻")
    def stop_btn     = @stop_btn ||= Gtk::Button.new(label: "✕")
    def bookmark_btn = @bookmark_btn ||= Gtk::Button.new(label: "☆")
    def sidebar_toggle
      @sidebar_toggle ||= Gtk::ToggleButton.new(label: "☰").tap do |btn|
        btn.active = false
      end
    end

    def build
      Gtk::HeaderBar.new.tap do |nav|
        nav.pack_start(sidebar_toggle)
        nav.pack_start(back_btn)
        nav.pack_start(forward_btn)
        nav.pack_start(refresh_btn)
        nav.pack_start(stop_btn)
        nav.pack_start(bookmark_btn)
        nav.pack_start(new_tab_btn)

        nav.title_widget = entry

        new_tab_btn.signal_connect(:clicked) { @main.new_tab }
        back_btn.signal_connect(:clicked) { @main.back }
        forward_btn.signal_connect(:clicked) { @main.forward }
        refresh_btn.signal_connect(:clicked) { @main.reload }
        stop_btn.signal_connect(:clicked) { @main.stop }
        bookmark_btn.signal_connect(:clicked) { @main.toggle_bookmark }

        sidebar_toggle.signal_connect(:toggled) do
          @main.sidebar.visible = sidebar_toggle.active?
        end

        entry.signal_connect(:activate) do
          @main.web_view.load_uri(normalize_uri(entry.text))
        end

        update_nav_buttons
      end
    end

    def self.get_search_string(query)
      "https://duckduckgo.com/?q=#{CGI.escape(query)}"
    end

    def self.normalize_uri(input)
      case input
      when /\A\w+:\/\//  then input              # already has a scheme
      when /\A\//        then "file://#{input}"  # local file path
      when /\Alocalhost/ then "http://#{input}"  # localhost
      when /\./          then "https://#{input}" # assume domain if any dots
      else get_search_string(input)
      end
    end
    def normalize_uri(input) = self.class.normalize_uri(input)

  end
end
