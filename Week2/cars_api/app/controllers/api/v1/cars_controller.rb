class Api::V1::CarsController < ApplicationController
  before_action :load_car, only: [ :show, :update, :destroy ]
  def show
    render json: { car: CarSerializer.new(@car) }
  end
  def index
    page = [ params[:page].to_i, 1 ].max
    per_page = 20
    total = Car.count
    cars = Car.order(:id).limit(per_page).offset((page - 1) * per_page)
    render json: {
      cars: cars.map { |car| CarSerializer.new(car) },
      meta: { page: page, per_page: per_page, total: total, total_pages: (total / per_page.to_f).ceil }
    }
  end
  def destroy
    @car.destroy
    head :no_content
  end
  def update
    @car.update!(car_params[:car])
    render json: { car: CarSerializer.new(@car) }
  end
  def create
    car = Car.new(car_params[:car])
    car.save!
    render json: { car: CarSerializer.new(car) }, status: :created
  end

  private

  def car_params
    params.permit(car: [ :make, :model, :year ])
  end

  def load_car
    @car = Car.find(params[:id])
  end
end
