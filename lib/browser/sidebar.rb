module Browser
  class Sidebar < Browser::View

    def bookmarks_list
      @bookmarks_list ||= Gtk::ScrolledWindow.new.tap do |sw|
        sw.vexpand = true
        sw.hexpand = true
        sw.child = Browser::Bookmarks::List.new(main: @main).widget
      end
    end

    def build
      Gtk::Box.new(:vertical, 0).tap do |box|
        box.set_size_request(250, -1)
        box.append(bookmarks_list)
      end
    end
  end
end
