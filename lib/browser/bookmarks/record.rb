module Browser
  class Bookmarks
    class Record
      include ActiveModel::Model
      include ActiveModel::Attributes

      attribute :description
      attribute :added_at
      attribute :icon
      attribute :uri
    end
  end
end
