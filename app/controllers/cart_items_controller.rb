# Додавання, зміна кількості та видалення товарів у кошику
class CartItemsController < ApplicationController
  allow_unauthenticated_access

  def create
    size = ProductSize.find_by(id: params[:product_size_id])
    return redirect_back(fallback_location: products_path, alert: "Оберіть розмір.") unless size

    item = current_cart.add(size, params.fetch(:quantity, 1))
    if item.persisted? && item.errors.empty?
      redirect_to cart_path, notice: "#{size.product.name} (розмір #{size.size}) додано до кошика."
    else
      redirect_to product_path(size.product), alert: item.errors.full_messages.to_sentence
    end
  end

  def update
    item = current_cart.cart_items.find(params[:id])
    if item.update(quantity: params[:quantity])
      redirect_to cart_path, notice: "Кількість оновлено."
    else
      redirect_to cart_path, alert: item.errors.full_messages.to_sentence
    end
  end

  def destroy
    current_cart.cart_items.find(params[:id]).destroy
    redirect_to cart_path, notice: "Товар видалено з кошика.", status: :see_other
  end
end
