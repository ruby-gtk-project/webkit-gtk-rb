module Browser
  class Bookmarks
    class NewDialog < Browser::View

      def title_label
        @title_label ||= Gtk::Label.new("Title:").tap { _1.xalign = 0 }
      end

      def title_entry
        @title_entry ||= Gtk::Entry.new.tap { _1.text = @initial_title || "" }
      end

      def on_save(input)
        # not implemented
      end

      def build
        Gtk::Dialog.new(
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
              on_save(title_entry.text)
            end
            dialog.destroy
          end

          dialog.present
        end
      end
    end
  end
end
