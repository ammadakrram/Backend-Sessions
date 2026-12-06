class Api::V1::DealersController < ApplicationController
  before_action :load_dealer, only: [ :cars ]
  def cars
    @cars = @dealer.cars.available
    @cars = @cars.cheaper_than(dealer_params[:max_price]) if dealer_params[:max_price].present?
    @cars = @cars.where(make: dealer_params[:make]) if dealer_params[:make].present?
    puts @cars.to_sql
    render json: { cars: @cars }
  end

  private
  def dealer_params
    params.permit([ :name, :max_price, :make ])
  end
  def load_dealer
    @dealer = Dealer.find(params[:id])
  end
end
