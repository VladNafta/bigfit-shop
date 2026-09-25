# Особистий кабінет: перегляд і редагування профілю
class AccountsController < ApplicationController
  def show
    @user = Current.user
  end

  def update
    @user = Current.user
    if @user.update(account_params)
      redirect_to account_path, notice: "Дані профілю збережено."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private
    def account_params
      params.expect(user: [ :name, :phone ])
    end
end
