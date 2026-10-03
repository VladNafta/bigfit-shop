# Довідник категорій товарів
module Admin
  class CategoriesController < BaseController
    before_action :set_category, only: %i[edit update destroy]

    def index
      @categories = Category.ordered.left_joins(:products).group(:id).select("categories.*, COUNT(products.id) AS products_count")
    end

    def new
      @category = Category.new
    end

    def create
      @category = Category.new(category_params)
      if @category.save
        redirect_to admin_categories_path, notice: "Категорію створено."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @category.update(category_params)
        redirect_to admin_categories_path, notice: "Категорію оновлено."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @category.destroy
        redirect_to admin_categories_path, notice: "Категорію видалено.", status: :see_other
      else
        redirect_to admin_categories_path, alert: "У категорії є товари — спершу перенесіть їх.", status: :see_other
      end
    end

    private
      def set_category
        @category = Category.find_by!(slug: params[:id])
      end

      def category_params
        params.expect(category: [ :name, :slug, :kind, :position ])
      end
  end
end
