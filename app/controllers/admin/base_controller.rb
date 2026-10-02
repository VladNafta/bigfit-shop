# Базовий контролер адмін-панелі: доступ лише для адміністратора
module Admin
  class BaseController < ApplicationController
    before_action :require_admin
    layout "admin"
  end
end
