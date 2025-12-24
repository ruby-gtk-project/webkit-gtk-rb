require "webkit2-gtk"

# List all classes in the namespace
WebKit2Gtk.constants.sort.each { puts _1 }

# List methods on WebView
WebKit2Gtk::WebView.instance_methods(false).sort.each { puts _1 }

# List methods on Settings
WebKit2Gtk::Settings.instance_methods(false).sort.each { puts _1 }

# Introspect directly from GI repository
repo = GObjectIntrospection::Repository.default
repo.require("WebKit2", nil)

# Find a specific class
info = repo.find("WebKit2", "Settings")
info.n_methods.times { |i| puts info.get_method(i).name }

# Find properties (these become attr accessors)
info.n_properties.times { |i| puts info.get_property(i).name }
