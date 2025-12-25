require "webkit2-gtk"

# List all classes in the namespace
WebKitGtk.constants.sort.each { puts _1 }

# List methods on WebView
WebKitGtk::WebView.instance_methods(false).sort.each { puts _1 }

# List methods on Settings
WebKitGtk::Settings.instance_methods(false).sort.each { puts _1 }

# Introspect directly from GI repository
repo = GObjectIntrospection::Repository.default
repo.require("WebKit", nil)

# Find a specific class
info = repo.find("WebKit", "Settings")
info.n_methods.times { |i| puts info.get_method(i).name }

# Find properties (these become attr accessors)
info.n_properties.times { |i| puts info.get_property(i).name }
