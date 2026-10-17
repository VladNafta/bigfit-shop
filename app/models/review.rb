# Відгук покупця про товар
class Review < ApplicationRecord
  belongs_to :product
  belongs_to :user

  FITS = { "small" => "Маломірить", "true" => "Відповідає розміру", "large" => "Великомірить" }.freeze

  validates :rating, inclusion: { in: 1..5, message: "оберіть від 1 до 5 зірок" }
  validates :body, presence: true, length: { minimum: 10, maximum: 2000 }
  validates :fit, inclusion: { in: FITS.keys }, allow_blank: true
  validates :user_id, uniqueness: { scope: :product_id, message: "вже залишав відгук на цей товар" }

  scope :recent, -> { order(created_at: :desc) }

  def fit_name = FITS[fit]
end
