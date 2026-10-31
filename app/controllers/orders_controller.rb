# Оформлення замовлення: вибір доставки й способу оплати, історія замовлень
class OrdersController < ApplicationController
  before_action :load_delivery_methods, only: %i[new create]

  def index
    @orders = current_user.orders.includes(:delivery_method).recent
  end

  def show
    @order = current_user.orders.includes(order_items: { product_size: :product }).find(params[:id])
  end

  def new
    return redirect_to(cart_path, alert: "Кошик порожній.") if current_cart.empty?

    last = current_user.orders.recent.first
    @order = Order.new(recipient_name: current_user.name, phone: current_user.phone,
                       city: last&.city, delivery_method: @delivery_methods.first, payment_method: :card)
  end

  def create
    @order = Order.place_from_cart(current_cart, user: current_user, attributes: order_params)
    if @order.persisted?
      if @order.card?
        redirect_to new_order_payment_path(@order), notice: "Замовлення #{@order.number} створено. Залишилось оплатити."
      else
        redirect_to order_path(@order), notice: "Замовлення #{@order.number} прийнято! Оплата при отриманні."
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def load_delivery_methods
      @delivery_methods = DeliveryMethod.available
      @cart_total = current_cart.total
    end

    def order_params
      params.expect(order: [ :recipient_name, :phone, :city, :address, :delivery_method_id, :payment_method, :comment ])
    end
end
