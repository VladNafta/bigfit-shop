class ApplicationController < ActionController::Base
  include Authentication
  include CurrentCart
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user

  private
    # Поточний користувач (сесія відновлюється з cookie і на відкритих сторінках)
    def current_user
      resume_session
      Current.user
    end

    # Доступ лише для адміністратора
    def require_admin
      redirect_to root_path, alert: "Доступ лише для адміністратора." unless current_user&.admin?
    end
end
