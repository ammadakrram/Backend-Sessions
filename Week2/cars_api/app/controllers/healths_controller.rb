class HealthsController < ApplicationController
  ## action for checking
  def show
    puts "Everything is OK"
    if params[:car_id]
      car = Car.find(health_params[:car_id])
      return render json: { status: :ok }
    end
    render json: { status: :ok }
  end

  private
  def health_params
    params.permit(:car_id)
  end
end

=begin
curl -i localhost:3000/health:
HTTP/1.1 200 OK
x-frame-options: SAMEORIGIN
x-xss-protection: 0
x-content-type-options: nosniff
x-permitted-cross-domain-policies: none
referrer-policy: strict-origin-when-cross-origin
content-type: application/json; charset=utf-8
vary: Accept, X-Requested-With
etag: W/"a29ee2b15c494311c52521766e44af56"
cache-control: max-age=0, private, must-revalidate
x-request-id: 75fdcfba-3ab4-48c6-b954-77c45963572a
x-runtime: 0.067010
server-timing: sql.active_record;dur=16.47, start_processing.action_controller;dur=0.00, process_action.action_controller;dur=2.05
content-length: 15

{"status":"ok"}%
=end