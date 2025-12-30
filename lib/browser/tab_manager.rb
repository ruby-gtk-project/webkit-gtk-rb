module Browser
  class TabManager
    include Enumerable

    def initialize(main:)
      @main = main
    end

    def each(&) = @tabs.each(&)

    def tabs = @tabs ||= []

    def current
      add if tabs.empty?
      tabs[notebook.current_page]
    end

    def add(new_tab = nil)
      (new_tab || build_new_tab).then do |tab|
        tabs << tab

        notebook.append_page(
          tab.content,
          tab.tab,
        )

        tab
      end
    end

    def close_current = close(current)

    def close(tab)
      notebook.page_num(tab.content).tap do |page_num|
        tab.destroy
        @tabs.delete(tab)
        notebook.remove_page(page_num)
      end
    end

    def build_new_tab = Browser::Tab.new(main: @main)

    def notebook
      @notebook ||= Gtk::Notebook.new.tap do |n|
        n.scrollable = true
        n.tab_pos = Gtk::PositionType::TOP

        n.signal_connect("switch-page") do |notebook, page, page_num|
          if tabs[page_num].content.uri
            @main.navbar.entry.text = tabs[page_num].content.uri
          end
        end
      end
    end
  end
end
