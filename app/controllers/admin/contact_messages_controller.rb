# Звернення покупців і відповіді на них
module Admin
  class ContactMessagesController < BaseController
    def index
      @messages = ContactMessage.recent
      @messages = @messages.where(status: params[:status]) if params[:status].in?(ContactMessage.statuses.keys)
    end

    def show
      @message = ContactMessage.find(params[:id])
    end

    def update
      @message = ContactMessage.find(params[:id])
      reply = params.dig(:contact_message, :reply).to_s.strip
      if reply.length >= 5
        @message.reply!(reply)
        redirect_to admin_contact_messages_path, notice: "Відповідь збережено, звернення закрито."
      else
        flash.now[:alert] = "Напишіть відповідь (щонайменше 5 символів)."
        render :show, status: :unprocessable_entity
      end
    end
  end
end
