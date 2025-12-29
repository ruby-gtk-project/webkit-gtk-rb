require 'gtk4'
require 'webkit-gtk'
require 'uri'
require 'drb/drb'
require 'listen'
require 'cgi'
require 'active_support/all'
require 'active_model'

require_relative './browser/jsonl'
require_relative "./browser/view"
require_relative './browser/tab'
require_relative './browser/tab_manager'
require_relative "./browser/user_content"
require_relative "./browser/main"
require_relative "./browser/navbar"
require_relative "./browser/sidebar"
require_relative "./browser/history"
require_relative "./browser/bookmarks"
require_relative "./browser/sidebar"
#require_relative "./browser/bookmarks/dialog"
#require_relative "./browser/bookmarks/sidebar"

module Browser
end
