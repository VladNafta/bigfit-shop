# Обробка замовлень: перегляд і зміна статусу
module Admin
  class OrdersController < BaseController
    def index
      @orders = Order.includes(:user, :delivery_method).recent
      @orders = @orders.where(status: params[:status]) if params[:status].in?(Order.statuses.keys)
    end

    def show
      @order = Order.includes(:payments, order_items: { product_size: :product }).find(params[:id])
    end

    def update
      @order = Order.find(params[:id])
      if @order.update(params.expect(order: [ :status ]))
        redirect_to admin_order_path(@order), notice: "Статус замовлення: #{@order.status_name}."
      else
        redirect_to admin_order_path(@order), alert: @order.errors.full_messages.to_sentence
      end
    end
  end
end
