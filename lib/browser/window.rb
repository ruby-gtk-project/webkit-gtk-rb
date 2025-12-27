module Browser
  class Window < View
    def build
      Gtk::ApplicationWindow.new(@app)
    end
  end
end
