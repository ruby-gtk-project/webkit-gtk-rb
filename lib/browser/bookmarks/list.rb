module Browser
  class Bookmarks
    class List < Browser::View
      def refresh
        widget.model.model = build_model
      end

      def factory
        Gtk::SignalListItemFactory.new.tap do |f|
          f.signal_connect("setup") do |_factory, list_item|
            title = Gtk::Label.new.tap do |l|
              l.xalign = 0.0
              l.ellipsize = Pango::EllipsizeMode::END
            end

            desc = Gtk::Label.new.tap do |l|
              l.xalign = 0.0
              l.wrap = true
              l.wrap_mode = Pango::WrapMode::WORD_CHAR
            end

            box = Gtk::Box.new(:vertical, 4).tap do |b|
              b.margin_top = 6
              b.margin_bottom = 6
              b.margin_start = 10
              b.margin_end = 10
              b.append(title)
              b.append(desc)
            end

            list_item.child = box
          end

          f.signal_connect("bind") do |_factory, list_item|
            obj = JSON.parse(list_item.item.string)

            box = list_item.child
            title_label = box.first_child
            desc_label = title_label.next_sibling

            title_label.label = obj["attributes"]["description"]
            desc_label.label  = obj["attributes"]["uri"]
          end

        end
      end

      def selection
        Gtk::SingleSelection.new(build_model).tap do |s|
          s.autoselect = true
          s.can_unselect = true
        end
      end

      def build_model
        Gtk::StringList.new(@main.bookmarks.all.map(&:to_json))
      end

      def build
        Gtk::ListView.new(selection, factory).tap do |list|
          list.signal_connect(:activate) do |_, position|
            item = selection.model.get_string(position)
            data = JSON.parse(item)
            @main.navigate(data["attributes"]["uri"])
          end
        end
      end
    end
  end
end
