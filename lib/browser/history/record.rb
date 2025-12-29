module Browser
  class History
    class Record
      include ActiveModel::Model
      include ActiveModel::Attributes

      attribute :uri
      attribute :title
      attribute :visited_at
    end
  end
end
