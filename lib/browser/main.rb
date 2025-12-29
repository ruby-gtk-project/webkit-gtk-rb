module Browser
  class Main
    include Gdk::Keyval


    def initialize(initial_uri:)
      @initial_uri = initial_uri
    end

    def user_content = @user_content ||= UserContent.new(USER_CONTENT_DIR)
    def history = @history ||= History.new("#{DATA_DIR}/history.json")
    def bookmarks = @bookmarks ||= Bookmarks.new("#{DATA_DIR}/bookmarks.jsonl")

    def app = @app ||= Gtk::Application.new("email.kremlin.git.webkit-gtk-rb", :default_flags)
    def window = @window ||= Gtk::ApplicationWindow.new(app)

    def navbar = @navbar ||= Navbar.new(main: self)
    def sidebar = @sidebar ||= Sidebar.new(main: self)

    def tab_manager
      @tab_manager ||= Browser::TabManager.new(main: self).tap do |tabs|
        tabs.add
      end
    end
    def new_tab
      tab_manager.add
      tab_manager.notebook.page = tab_manager.notebook.n_pages - 1
    end
    def close_current_tab = close_tab(tab_manager.current)
    def close_tab(tab) = tab_manager.close(tab)
    def web_view = tab_manager.current.content

    def content_pane
      @content_pane ||= Gtk::Paned.new(:horizontal).tap do |pane|
        pane.start_child = sidebar.widget
        pane.end_child = tab_manager.notebook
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

        sidebar.bookmarks_list.refresh
        update_bookmark_button
      end
    end

    def update_bookmark_button
      navbar.bookmark_btn.label = bookmarks.bookmarked?(web_view.uri) ? "★" : "☆"
    end

    def run
      app.signal_connect(:activate) do
        window.set_default_size(700,700)
        window.titlebar = navbar.widget
        window.child = content_pane

        Gtk::EventControllerKey.new.tap do |c|
          @key_event_handler = c
          c.signal_connect(:key_pressed) do |_, keyval, keycode, state|
            handle_shortcut(state, keyval)
          end
        end.then { |x| window.add_controller(x) }

        if @initial_uri.scheme.nil? && File.exist?(@initial_uri.path)
          web_view.load_html(File.read(@initial_uri.path), "file://#{@initial_uri.path}")
        else
          web_view.load_uri(Navbar.normalize_uri(@initial_uri.to_s))
        end

        window.present
      end


      app.run
    end


    # --------------------------------
    # Browser Controll Actions
    # --------------------------------
    def navigate(uri) = GLib::Idle.add {
      web_view.stop_loading
      web_view.load_uri(uri); false
    }
    def execute_js(code) = GLib::Idle.add { web_view.evaluate_javascript(code, -1, nil, nil, nil) { |_, result| }; false }
    def open_inspector = GLib::Idle.add { web_view.inspector.show; false }
    def reload  = GLib::Idle.add { web_view.reload; false }
    def back    = GLib::Idle.add { web_view.go_back; false }
    def forward = GLib::Idle.add { web_view.go_forward; false }
    def stop    = GLib::Idle.add { web_view.stop_loading; false }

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

    def handle_shortcut(state, keyval)
      ctrl = state.control_mask?

      case [ctrl,  keyval]
      when [true,  KEY_r]     then reload; true
      when [true,  KEY_l]     then navbar.entry.grab_focus; true
      when [true,  KEY_w]     then close_current_tab; true
      when [true,  KEY_Left]  then back; true
      when [true,  KEY_Right] then forward; true
      when [true,  KEY_plus]  then web_view.zoom_level += 0.1; true
      when [true,  KEY_minus] then web_view.zoom_level -= 0.1; true
      when [true,  KEY_0]     then web_view.zoom_level = 1.0; true
      when [true,  KEY_i]     then open_inspector; true
      when [true,  KEY_t]     then new_tab; true
      when [true,  KEY_d]     then toggle_bookmark; true
      when [true,  KEY_b]     then navbar.sidebar_toggle.active = !navbar.sidebar_toggle.active?; true
      when [false, KEY_Escape] then stop; true
      else false
      end

    end
  end
end
