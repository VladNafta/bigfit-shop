# Вхід і вихід користувача
class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to new_session_path, alert: "Забагато спроб. Спробуйте пізніше." }

  def new
  end

  def create
    if user = User.authenticate_by(params.permit(:email_address, :password))
      start_new_session_for user
      merge_guest_cart(user)
      redirect_to after_authentication_url, notice: "Ви увійшли як #{user.name}."
    else
      redirect_to new_session_path, alert: "Неправильний email або пароль."
    end
  end

  def destroy
    terminate_session
    redirect_to root_path, notice: "Ви вийшли з облікового запису.", status: :see_other
  end
end
