module Browser
  class Sidebar < Browser::View

    def bookmarks_list
      @bookmarks_list ||= Browser::Bookmarks::List.new(main: @main)
    end

    def bookmarks_list_view
      @bookmarks_list_view ||= Gtk::ScrolledWindow.new.tap do |sw|
        sw.vexpand = true
        sw.hexpand = true
        sw.child = bookmarks_list.widget
      end
    end

    def build
      Gtk::Box.new(:vertical, 0).tap do |box|
        box.visible = false
        box.set_size_request(250, -1)
        box.append(bookmarks_list_view)
      end
    end
  end
end
