module Browser
  class Bookmarks
    class Record
      include ActiveModel::Model
      include ActiveModel::Attributes

      attribute :description
      attribute :uri
    end
  end
end
