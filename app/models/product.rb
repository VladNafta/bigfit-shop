# Товар каталогу
class Product < ApplicationRecord
  belongs_to :category
  has_many :product_sizes, -> { order(:position) }, dependent: :destroy, inverse_of: :product
  has_many :reviews, dependent: :destroy
  has_one_attached :image # фото, завантажене адміністратором

  accepts_nested_attributes_for :product_sizes, allow_destroy: true,
                                reject_if: ->(attrs) { attrs["size"].blank? }

  enum :gender, { women: 0, men: 1, unisex: 2 }

  GENDER_NAMES = { "women" => "Жінкам", "men" => "Чоловікам", "unisex" => "Унісекс" }.freeze

  # Тип ходу автомобіля
  enum :drive_type, { wheels: 0, tracks: 1 }, prefix: :drive
  DRIVE_TYPE_NAMES = { "wheels" => "На колесах", "tracks" => "На гусениці" }.freeze

  def drive_type_name = DRIVE_TYPE_NAMES[drive_type]

  validates :name, presence: true, length: { maximum: 120 }
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }
  validates :price, numericality: { greater_than: 0 }
  validates :old_price, numericality: { greater_than: :price }, allow_blank: true
  validate :image_format

  before_validation :generate_slug

  scope :active, -> { where(active: true) }
  scope :search, ->(q) {
    pattern = "%#{sanitize_sql_like(q.to_s.strip)}%"
    where("products.name ILIKE :p OR products.brand ILIKE :p OR products.description ILIKE :p", p: pattern)
  }
  scope :with_sizes, ->(sizes) {
    where(id: ProductSize.in_stock.where(size: sizes).select(:product_id))
  }

  def to_param = slug

  def gender_name = GENDER_NAMES[gender]

  def on_sale? = old_price.present? && old_price > price

  def discount_percent
    return 0 unless on_sale?
    ((1 - price / old_price) * 100).round
  end

  def available_sizes
    product_sizes.sort_by(&:position).select { |s| s.stock.positive? }
  end

  def in_stock? = product_sizes.any? { |s| s.stock.positive? }

  def average_rating
    reviews.average(:rating)&.round(1)
  end

  private
    # Формує адресу товару з назви (кирилиця транслітерується)
    def generate_slug
      return if slug.present? || name.blank?
      base = Transliterator.call(name).parameterize
      base = "product" if base.blank?
      self.slug = base
      n = 1
      while Product.where.not(id: id).exists?(slug: slug)
        n += 1
        self.slug = "#{base}-#{n}"
      end
    end

    def image_format
      return unless image.attached?
      unless image.content_type.in?(%w[image/png image/jpeg image/webp])
        errors.add(:image, "має бути у форматі PNG, JPEG або WEBP")
      end
      errors.add(:image, "не може бути більшим за 5 МБ") if image.byte_size > 5.megabytes
    end
end
