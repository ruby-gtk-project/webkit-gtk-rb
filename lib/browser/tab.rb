module Browser
  class Tab
    def initialize(main:)
      @main = main
    end

    def content
      this_tab = self
      @content ||= WebKitGtk::WebView.new.tap do |view|
        view.network_session.cookie_manager.set_persistent_storage(
          "#{DATA_DIR}/cookies.sqlite", :sqlite
        )
        view.settings.enable_developer_extras = true
        view.settings.enable_write_console_messages_to_stdout = true

        @main.user_content.scripts.each { view.user_content_manager.add_script(_1) }
        @main.user_content.style_sheets.each { view.user_content_manager.add_style_sheet(_1) }

        view.signal_connect("load-changed") do |_, event|
          if @main.tab_manager.current == this_tab
            @main.navbar.entry.text = view.uri if view.uri
          end

          @main.navbar.update_nav_buttons
          @main.update_bookmark_button

          if view.title.present?
            this_tab.label.text = view.title[0..20]
          end

          if event == :finished && view.uri
            @main.history.add(view.uri, view.title)
          end
        end

        view.signal_connect("load-failed") do |_, _, failed_uri, error|
          puts "Load failed: #{failed_uri} - #{error.message}"
        end
      end
    end

    def label
      @label ||= Gtk::Label.new("New Tab")
    end

    def close_btn
      @close_btn ||= Gtk::Button.new(label: "×").tap do |b|
        b.focus_on_click = false
        b.style_context.add_class("flat")
        b.signal_connect("clicked") do
          @main.close_tab(self)
        end
      end
    end

    def tab
      @tab ||= Gtk::Box.new(:horizontal, 6).tap do |box|
        box.append(label)
        box.append(close_btn)

        Gtk::GestureClick.new.tap do |gesture|
          gesture.button = 2
          gesture.signal_connect("pressed") do
            @main.close_tab(self)
          end
          box.add_controller(gesture)
        end
      end
    end
  end
end
