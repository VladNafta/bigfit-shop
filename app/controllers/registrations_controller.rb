# Реєстрація нового покупця
class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to new_registration_path, alert: "Забагато спроб. Спробуйте пізніше." }

  def new
    redirect_to root_path if authenticated?
    @user = User.new
  end

  def create
    @user = User.new(registration_params)
    if @user.save
      start_new_session_for @user
      merge_guest_cart(@user)
      redirect_to after_authentication_url, notice: "Вітаємо, #{@user.name}! Реєстрацію завершено."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def registration_params
      params.expect(user: [ :name, :email_address, :phone, :password, :password_confirmation ])
    end
end
