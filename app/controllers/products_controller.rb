# Каталог товарів: пошук, фільтри, сортування, сторінка товару
class ProductsController < ApplicationController
  allow_unauthenticated_access
  PER_PAGE = 12

  SORTS = {
    "new" => { created_at: :desc },
    "price_asc" => { price: :asc },
    "price_desc" => { price: :desc },
    "name" => { name: :asc }
  }.freeze

  def index
    scope = Product.active.includes(:category, :product_sizes)
    scope = scope.search(params[:q]) if params[:q].present?
    scope = scope.where(gender: [ params[:gender], "unisex" ]) if params[:gender].in?(%w[women men])
    scope = scope.joins(:category).where(categories: { kind: params[:kind] }) if params[:kind].in?(Category.kinds.keys)
    if params[:category].present?
      @category = Category.find_by(slug: params[:category])
      scope = scope.where(category: @category) if @category
    end
    scope = scope.with_sizes(Array(params[:sizes])) if params[:sizes].present?
    scope = scope.where(price: params[:min_price].to_d..) if params[:min_price].present?
    scope = scope.where(price: ..params[:max_price].to_d) if params[:max_price].present?
    scope = scope.where.not(old_price: nil) if params[:sale] == "1"

    @total = scope.count
    @page = [ params[:page].to_i, 1 ].max
    @pages = (@total / PER_PAGE.to_f).ceil
    @products = scope.order(SORTS.fetch(params[:sort], SORTS["new"]))
                     .offset((@page - 1) * PER_PAGE).limit(PER_PAGE)

    @categories = Category.ordered
    @size_options = filter_sizes
  end

  def show
    @product = Product.active.includes(:product_sizes, :category).find_by!(slug: params[:id])
    @reviews = @product.reviews.includes(:user).recent
    @review = @product.reviews.new
    @user_review = current_user && @reviews.find { |r| r.user_id == current_user.id }
    @related = Product.active.where(category: @product.category).where.not(id: @product.id).limit(4)
  end

  private
    # Розміри для фільтра: одяг (52–72) або взуття (44–50)
    def filter_sizes
      sizes = ProductSize.joins(product: :category).where(products: { active: true })
      sizes = sizes.where(categories: { kind: params[:kind] }) if params[:kind].in?(Category.kinds.keys)
      sizes.distinct.pluck(:size).sort_by { |s| [ s.to_i, s ] }
    end
end
