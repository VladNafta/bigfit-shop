# Категорія товарів (сукні, джинси, кросівки …)
class Category < ApplicationRecord
  has_many :products, dependent: :restrict_with_error

  enum :kind, { clothing: 0, shoes: 1, cars: 2 }

  KIND_NAMES = { "clothing" => "Одяг", "shoes" => "Взуття", "cars" => "Автомобілі" }.freeze

  def kind_name = KIND_NAMES[kind]

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }

  scope :ordered, -> { order(:position, :name) }

  def to_param = slug
end
