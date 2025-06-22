class Book < ApplicationRecord
  belongs_to :author

  validates :title, presence: true, uniqueness: { scope: :author_id, message: "should be unique per author" }

  def to_s
      # Rails.cache.fetch([ self, :to_s ]) do
      "#{title} by #{author.name}"
    # end
  end

  # def author
  #   Rails.cache.fetch("#{cache_key_with_version}/author") do
  #     self.author
  #   end
  # end
end
