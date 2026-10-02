# Головна сторінка адмін-панелі зі статистикою
module Admin
  class DashboardController < BaseController
    def index
      @stats = {
        products: Product.count,
        orders: Order.count,
        revenue: Order.where(status: %i[paid processing shipped delivered]).sum(:total),
        customers: User.customer.count,
        new_messages: ContactMessage.fresh.count,
        reviews: Review.count
      }
      @recent_orders = Order.includes(:user).recent.limit(6)
      @low_stock = ProductSize.includes(:product).where(stock: 0..2).order(:stock).limit(8)
    end
  end
end
