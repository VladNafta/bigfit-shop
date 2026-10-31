# Налаштування способів доставки і тарифів
module Admin
  class DeliveryMethodsController < BaseController
    before_action :set_method, only: %i[edit update]

    def index
      @delivery_methods = DeliveryMethod.order(:position)
    end

    def edit; end

    def update
      if @delivery_method.update(params.expect(delivery_method: [ :name, :description, :price, :free_from, :estimate, :active ]))
        redirect_to admin_delivery_methods_path, notice: "Тариф «#{@delivery_method.name}» оновлено."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private
      def set_method
        @delivery_method = DeliveryMethod.find(params[:id])
      end
  end
end
