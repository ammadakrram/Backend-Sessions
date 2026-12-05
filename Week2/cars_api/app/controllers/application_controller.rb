class ApplicationController < ActionController::API
  before_action :authenticate_user

  private
  def authenticate_user
    token = request.headers["Authorization"]
    unless token.present? && token == "ammad123"
      render json: { error: "unauthorized" }, status: :unauthorized
    end
  end
end
