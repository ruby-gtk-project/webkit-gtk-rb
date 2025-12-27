module Browser
  module Errors
    class SlotNotAttachedError < StandardError
      def initialize(slot:, view:)
        super(<<~MSG)
          Slot :#{slot} was called in #{view}, but it was never attached in #build.

          The "header" slot must be attached or initialized before trying to insert another view into it.

          Fix:
            class #{view} < View
              def build
                Gtk::Box.new.tap do |box|
                  box.append(#{slot}.widget)
                end
              end
            end
        MSG
      end
    end

    class SlotInvalidBuilderResultError < StandardError
      def initialize(slot:, view:, result:)
        super(<<~MSG)
          Slot :#{slot} builder in #{view} must return a SwiftishGTK::View.

          The "#{slot}" returned a #{result.class}.
          It needs to return a SwiftishGTK::View.

          Example:

            class #{view} < View
              slot :#{slot} do
                VBox.new
              end
            end
        MSG
      end
    end
  end
end
