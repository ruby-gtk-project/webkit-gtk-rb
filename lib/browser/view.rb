module Browser
  class View
    attr_reader :widget, :app, :args, :kwargs

    def initialize(
      *args, app: nil, parent: nil, parent_view: nil, **kwargs, &block
    )
      @app = app
      @__parent_view__ = parent_view
      @parent = parent
      @args = args
      @kwargs = kwargs
      #@block = block

      build_widget
        .then { attach_to_parent }
        .then { execute_block(&block) }

      self

    end

    def self.exists?(view_name)
      # Check if a view exists

      # What error does this raise?
      SwiftishGTK
        .const_get(view_name, false) < SwiftishGTK::View

    rescue # put the actual error here
      false
    end

    def self.slot(name, &builder)
      define_method(name) do |&block|
        instance_variable_get("@#{name}").then do |ivar|
          if ivar.present?
            unless ivar.is_a?(SwiftishGTK::View)
              raise SlotInvalidBuilderResultError.new(
                slot: name,
                view: self.class,
                result: ivar
              )
            end
          end

          if block.present?
            unless ivar.present?
              raise SlotNotAttachedError.new(
                slot: name,
                view: self.class
              )
            end
            ivar.execute_block(&block)
          else
            ivar || instance_variable_set(
              "@#{name}", instance_exec(&builder)
            )
          end
        end
      end
    end

    def method_missing(name, *args, **kwargs, &block)
      if (
        name.to_s =~ /\A[A-Z]/ && # starts with capital letter
        View.exists?(name)
      )

        SwiftishGTK
          .const_get(name, false)
          .new(
            *args,
            **kwargs.merge(app: @app, parent: @parent, parent_view: self),
            &block
          )

      elsif @widget.respond_to?(name)
        @widget.public_send(name, *args, **kwargs, &block)
      else
        super
      end end


    def respond_to_missing?(name, include_private = false)
      (
        name.to_s =~ /\A[A-Z]/ &&
        (
          begin
            SwiftishGTK.const_get(name, false)
          rescue
            nil
          end
        )&.<(SwiftishGTK::View)

      ) ||
      @widget.respond_to?(name, include_private) ||
      super
    end

    def build
      raise NotImplementedError, "
        #{self.class} must implement #build
      "
    end

    def execute_block(&block)
      if block.present?
        previous_parent = @parent
        @parent = @widget
        instance_exec(&block)
        @parent = previous_parent
      end
    end

    private

      def build_widget
        @widget = build
      end

      def attach_to_parent
        multiple_child_error = -> {
          <<~ERROR
            Attempted to add more than one child to #{ @parent.class }.

            #{@parent.class} only supports a single child.
            You likely want to wrap your views in a VBox / HBox.

            Example:

              #{@__parent_view__.class} do
                VBox do
                  #{self.class} "example"
                  #{self.class} "example"
                end
              end
          ERROR
        }

        if @parent.respond_to?(:append)
          @parent.append(@widget)

        elsif @parent.respond_to?(:child=)
          if @parent.child.present?
            raise multiple_child_error.call
          else
            @parent.child = @widget
          end

        elsif @parent.respond_to?(:set_child)
          if @parent.respond_to?(:child)
            if @parent.child.present?
              raise multiple_child_error.call
            else
              @parent.set_child(@widget)
            end
          else
            nil
          end
        end
      end
  end
end
