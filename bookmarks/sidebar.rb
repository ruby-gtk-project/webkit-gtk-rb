class Bookmarks
  class Sidebar
    def initialize(parent:, bookmarks:, &on_select)
      @parent = parent
      @bookmarks = bookmarks
      @on_select = on_select
    end

    def dialog
    end

    def scrolled_window
      @scrolled_window ||= Gtk::ScrolledWindow.new.tap { _1.add(content_box) }
    end

    def content_box
      @content_box ||= Gtk::Box.new(:vertical).tap { |vbox|
        @bookmarks.all.each { |item| vbox.pack_start(bookmark_button(item), expand: false) }
      }
    end

    def bookmark_button(item)
      Gtk::Button.new(label: item[:title] || item[:uri]).tap do |btn|
        btn.signal_connect(:clicked) do
          @on_select.call(item[:uri])
          dialog.destroy
        end
      end
    end

    def run
      Gtk::Dialog.new(title: "Bookmarks", parent: @parent, flags: :modal).tap do |dialog|
        d.set_default_size(400, 500)
        d.content_area.pack_start(scrolled_window, expand: true, fill: true)
        d.content_area.show_all

      end.run.then { dialog.destroy }
    end
  end
end
