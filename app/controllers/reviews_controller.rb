# Відгуки покупців (додавати можуть лише зареєстровані користувачі)
class ReviewsController < ApplicationController
  before_action :set_product

  def create
    @review = @product.reviews.new(review_params.merge(user: current_user))
    if @review.save
      redirect_to product_path(@product, anchor: "reviews"), notice: "Дякуємо за відгук!"
    else
      redirect_to product_path(@product, anchor: "reviews"),
                  alert: "Відгук не збережено: #{@review.errors.full_messages.to_sentence}"
    end
  end

  def destroy
    review = @product.reviews.find(params[:id])
    if review.user == current_user || current_user.admin?
      review.destroy
      redirect_to product_path(@product, anchor: "reviews"), notice: "Відгук видалено."
    else
      redirect_to product_path(@product), alert: "Можна видаляти лише власні відгуки."
    end
  end

  private
    def set_product
      @product = Product.find_by!(slug: params[:product_id])
    end

    def review_params
      params.expect(review: [ :rating, :fit, :body ])
    end
end
