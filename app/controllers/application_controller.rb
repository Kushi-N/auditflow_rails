class ApplicationController < ActionController::Base
  helper_method :current_user
  before_action :require_login
  private
  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end
  def require_login
    redirect_to login_path, alert: "Please sign in" unless current_user
  end
  def require_admin
    head :forbidden unless current_user&.admin?
  end
  def require_planner
    head :forbidden unless current_user&.role.in?(%w[admin auditor])
  end
  def load_audit
    @audit = Audit.find(params[:audit_id] || params[:id])
    head :forbidden unless @audit.visible_to?(current_user)
  end
  def authorize_edit
    head :forbidden unless @audit.editable_by?(current_user)
  end
end
