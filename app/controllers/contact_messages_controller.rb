# Форма зворотного зв'язку
class ContactMessagesController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 5, within: 10.minutes, only: :create,
             with: -> { redirect_to new_contact_message_path, alert: "Забагато звернень. Спробуйте пізніше." }

  def new
    @message = ContactMessage.new(name: current_user&.name, email: current_user&.email_address,
                                  phone: current_user&.phone, topic: params[:topic])
    @my_messages = current_user ? current_user.contact_messages.recent.limit(5) : []
  end

  def create
    @message = ContactMessage.new(message_params.merge(user: current_user))
    if @message.save
      redirect_to new_contact_message_path,
                  notice: "Дякуємо, #{@message.name}! Звернення отримано, ми відповімо протягом робочого дня."
    else
      @my_messages = current_user ? current_user.contact_messages.recent.limit(5) : []
      render :new, status: :unprocessable_entity
    end
  end

  private
    def message_params
      params.expect(contact_message: [ :name, :email, :phone, :topic, :body ])
    end
end
