# Головна сторінка, інформація про магазин, таблиця розмірів
class PagesController < ApplicationController
  allow_unauthenticated_access

  def home
    @categories = Category.ordered.includes(:products)
    @new_products = Product.active.includes(:product_sizes).where(old_price: nil).order(created_at: :desc, id: :asc).limit(8)
    @sale_products = Product.active.includes(:product_sizes).where.not(old_price: nil).limit(4)
  end

  def about
    @delivery_methods = DeliveryMethod.available
  end

  def size_guide
  end
end
