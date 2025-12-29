module Browser
  class View
    attr_reader :widget, :app

    def initialize(app: nil, **kwargs)
      @app = app
      kwargs.each { |k,v| instance_variable_set(:"@#{k}", v) }
      @widget = build # must be called last
    end

    def build
      raise "not implemented"
    end

    def method_missing(name, *args, **kwargs, &block)
      if @widget.respond_to?(name)
        @widget.public_send(name, *args, **kwargs, &block)
      else
        super
      end
    end

    def respond_to_missing?(name, include_private = false)
      @widget.respond_to?(name, include_private) || super
    end
  end
end
