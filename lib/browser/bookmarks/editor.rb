module Browser
  class Bookmarks
    class Editor < Browser::View
      def save_button
        Gtk::Button.new(label: "Save")
      end

      def cancel_button
        Gtk::Button.new(label: "Cancel")
      end

      def buttons
        Gtk::Box.new(:horizontal, 8).tap do |b|
          b.halign = Gtk::Align::END
          b.append(cancel_btn)
          b.append(save_btn)
        end
      end

      def content
        Gtk::Box.new(:vertical, 10).tap do |box|
          box.margin_top = 12
          box.margin_bottom = 12
          box.margin_start = 12
          box.margin_end = 12

          box.append(Gtk::Label.new("Title").tap { |l| l.xalign = 0.0 })
          #box.append(title_entry)

          box.append(Gtk::Label.new("Description").tap { |l| l.xalign = 0.0 })
          box.append(
            Gtk::ScrolledWindow.new.tap do |sw|
             sw.vexpand = true
             #sw.child = desc_view
           end
          )

          box.append(buttons)
        end
      end

      def build
        Gtk::Window.new.tap do |w|
          w.title = "Edit item ##{index + 1}"
          w.set_default_size(640, 420)
          w.transient_for = window
          w.modal = true
          w.child = content

          cancel_btn.signal_connect("clicked") { w.destroy }
          save_btn.signal_connect("clicked") { w.destroy }

          w.present
        end
      end
    end
  end
end
