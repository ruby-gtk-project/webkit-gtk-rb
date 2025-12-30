module Browser
  class Tab
    def initialize(main:)
      @main = main
    end

    def destroy
      content.signal_handler_disconnect(@load_changed_handler) if @load_changed_handler
      content.signal_handler_disconnect(@tls_handler) if @tls_handler
      content.stop_loading
      content.terminate_web_process

      instance_variables.each { remove_instance_variable(_1) }
    end

    def content
      @content ||= WebKitGtk::WebView.new.tap do |view|
        view.network_session.cookie_manager.set_persistent_storage(
          "#{DATA_DIR}/cookies.sqlite", :sqlite
        )
        view.settings.enable_developer_extras = true
        view.settings.enable_write_console_messages_to_stdout = true

        @main.user_content.scripts.each { view.user_content_manager.add_script(_1) }
        @main.user_content.style_sheets.each { view.user_content_manager.add_style_sheet(_1) }

        @load_changed_handler = view.signal_connect("load-changed") do |_, event|
          if @main.tab_manager.current == self
            if view.uri && !@main.navbar.entry.has_focus?
              @main.navbar.entry.text = view.uri
            end
          end

          @main.navbar.update_nav_buttons
          @main.update_bookmark_button

          if view.title.present?
            self.label.text = view.title[0..20]
          end

          if event == :finished && view.uri
            @main.history.add(view.uri, view.title)
          end
        end

        @tls_handler = view.signal_connect("load-failed-with-tls-errors") do |_, failed_uri, certificate, error|
          message = error.message.to_s
          host = URI(failed_uri).host

          Gtk::AlertDialog.new.tap do |dialog|
            @tls_dialog = dialog
            dialog.message = "Certificate Error"
            dialog.detail = "The certificate for #{host} is not trusted.\n\n#{message}"
            dialog.buttons = ["Cancel", "Accept Risk"]

            dialog.choose(@main.window, nil) do |_, result|
              if dialog.choose_finish(result) == 1
                view.network_session.allow_tls_certificate_for_host(certificate, host)
                view.load_uri(failed_uri)
              end
            rescue
              # user cancelled
              @tls_dialog = nil
            end
          end

          true
        end

        #view.signal_connect("load-failed") do |_, _, failed_uri, error|
        #  # You must copy error.message to a variable, otherwise you get a segfault
        #  # when calling puts.
        #  # It's something to do with a double-free error, where ruby tries to garbage-collect
        #  # twice.
        #  #
        #  # Claude says this:
        #  # The GError* passed to your signal handler is owned by WebKit. WebKit creates it, passes it to your callback, and frees it when the signal emission completes.
        #  # The Ruby GObject bindings wrap that pointer in a Ruby object. When that Ruby object gets garbage collected, its finalizer calls g_error_free(). But WebKit already freed it → double free → crash.
        #  # When you call error.message.to_s, you're copying the string data into Ruby-managed memory. That Ruby string has no connection to the GError* — it's just bytes Ruby allocated independently. So when WebKit frees the GError and later Ruby GCs the wrapper, it doesn't matter because your string copy is safe.
        #  # The sequence:
        #  # Without .to_s:
        #  #   WebKit creates GError
        #  #   Ruby wraps pointer in object
        #  #   Your block returns
        #  #   WebKit calls g_error_free(ptr)  ✓
        #  #   ...later...
        #  #   Ruby GC runs finalizer → g_error_free(ptr)  💥 already freed
        #  # 
        #  # With .to_s:
        #  #   WebKit creates GError
        #  #   Ruby wraps pointer in object
        #  #   You copy message bytes into Ruby string
        #  #   Your block returns
        #  #   WebKit calls g_error_free(ptr)  ✓
        #  #   ...later...
        #  #   Ruby GC frees your Ruby string  ✓ (separate memory)
        #  # The bug is in ruby-gnome's introspection data — it should mark this GError as "transfer none" so the finalizer doesn't try to free it. Your .to_s is the correct workaround: extract what you need into Ruby-owned memory before the C side reclaims the original.
        #  message = error.message.to_s
        #  puts "Load failed: #{failed_uri}# - #{message}"
        #  true
        #end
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
          @tab_gesture = gesture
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
