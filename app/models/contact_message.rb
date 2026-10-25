# Звернення через форму зворотного зв'язку
class ContactMessage < ApplicationRecord
  belongs_to :user, optional: true

  TOPICS = [ "Підбір розміру", "Замовлення та доставка", "Обмін і повернення", "Співпраця", "Інше" ].freeze

  enum :status, { fresh: 0, answered: 1 }

  validates :name, :topic, :body, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :topic, inclusion: { in: TOPICS }, allow_blank: true
  validates :body, length: { minimum: 10, maximum: 3000 }, allow_blank: true

  scope :recent, -> { order(created_at: :desc) }

  def reply!(text)
    update!(reply: text, status: :answered, replied_at: Time.current)
  end
end
