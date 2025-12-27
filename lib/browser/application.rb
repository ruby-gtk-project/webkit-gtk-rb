class Application < View
  def build
    @app = Gtk::Application.new(*args)
  end
end
