class ApplicationController < ActionController::API
  before_action :authenticate_user
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable

  private
  def authenticate_user
    token = request.headers["Authorization"]
    unless token.present? && token == "ammad123"
      render json: { error: "unauthorized" }, status: :unauthorized
    end
  end

  def not_found(exception)
    render json: { error: exception.message }, status: :not_found
  end

  def unprocessable(exception)
    render json: { error: exception.message }, status: :unprocessable_entity
  end
end
