class Api::V1::CarsController < ApplicationController
  before_action :load_car, only: [ :show, :update, :destroy ]
  def show
    render json: { car: @car }, status: :ok
  end
  def index
    page = [ params[:page].to_i, 1 ].max
    per_page = 20
    cars = Car.order(:id).limit(per_page).offset((page - 1) * per_page)
    render json: { cars: cars, page: page }
  end
  def destroy
    @car.destroy
    head :no_content
  end
  def update
    @car.update!(car_params[:car])
    render json: { car: @car }
  end
  def create
    car = Car.new(car_params[:car])
    car.save!
    render json: { car: car }, status: :created
  end

  private

  def car_params
    params.permit(car: [ :make, :model, :year ])
  end

  def load_car
    @car = Car.find(params[:id])
  end
end
