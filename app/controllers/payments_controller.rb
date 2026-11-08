# Оплата замовлення банківською карткою
class PaymentsController < ApplicationController
  before_action :set_order

  def new
    redirect_to order_path(@order), notice: "Замовлення вже оплачено." unless @order.payable?
  end

  def create
    return redirect_to(order_path(@order)) unless @order.payable?

    result = PaymentGateway.charge(order: @order, **card_params.to_h.symbolize_keys)
    if result.success?
      redirect_to order_path(@order),
                  notice: "Оплату #{helpers.money(@order.total)} пройдено (#{result.brand} •••• #{result.last4}). Дякуємо!"
    else
      flash.now[:alert] = "Оплата не пройшла: #{result.error}"
      render :new, status: :unprocessable_entity
    end
  end

  private
    def set_order
      @order = current_user.orders.find(params[:order_id])
    end

    def card_params
      params.expect(card: [ :number, :expiry, :cvv, :holder ])
    end
end
