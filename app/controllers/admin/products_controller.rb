# Наповнення каталогу: створення, редагування та видалення товарів
module Admin
  class ProductsController < BaseController
    before_action :set_product, only: %i[edit update destroy]

    def index
      @products = Product.includes(:category, :product_sizes).order(created_at: :desc)
      @products = @products.search(params[:q]) if params[:q].present?
    end

    def new
      @product = Product.new(active: true)
      default_sizes.each_with_index { |s, i| @product.product_sizes.build(size: s, stock: 0, position: i) }
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_products_path, notice: "Товар «#{@product.name}» додано до каталогу."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      2.times { @product.product_sizes.build(position: @product.product_sizes.size) }
    end

    def update
      if @product.update(product_params)
        redirect_to admin_products_path, notice: "Товар «#{@product.name}» оновлено."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @product.destroy
        redirect_to admin_products_path, notice: "Товар видалено.", status: :see_other
      else
        @product.update(active: false)
        redirect_to admin_products_path, alert: "Товар є в замовленнях, тому його приховано з каталогу.",
                                         status: :see_other
      end
    end

    private
      def set_product
        @product = Product.find_by!(slug: params[:id])
      end

      def default_sizes
        %w[52 54 56 58 60 62 64 66]
      end

      def product_params
        params.expect(product: [ :name, :brand, :category_id, :gender, :drive_type, :price, :old_price, :color, :material,
                                 :description, :image, :active,
                                 product_sizes_attributes: [ [ :id, :size, :stock, :position, :_destroy ] ] ])
      end
  end
end
