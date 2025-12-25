class Bookmarks
  class Dialog
    def initialize(parent:, title:, uri:, &on_save)
      @parent = parent
      @initial_title = title
      @uri = uri
      @on_save = on_save
    end

    def dialog
      @dialog ||= Gtk::Dialog.new(
        title: "Add Bookmark",
        parent: @parent,
        flags: :modal,
        buttons: [["Cancel", :cancel], ["Save", :ok]]
      ).tap do  |dialog|
        dialog.content_area.pack_start(title_label, expand: false)
        dialog.content_area.pack_start(title_entry, expand: false)
        dialog.content_area.show_all

        dialog.signal_connect(:response) do |_, response|
          if response == :ok
            @on_save.call(title_entry.text)
          end
          dialog.destroy
        end
      end
    end

    def title_label = @title_label ||= Gtk::Label.new("Title:").tap { _1.xalign = 0 }

    def title_entry
      @title_entry ||= Gtk::Entry.new.tap { _1.text = @initial_title || "" }
    end

    def run = dialog.run
  end
end
