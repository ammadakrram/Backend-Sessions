class CarSerializer
  def initialize(car)
    @car = car
  end

  def as_json(*)
    {
      id: @car.id,
      make: @car.make,
      model: @car.model,
      year: @car.year,
      price: @car.price,
      dealer: { id: @car.dealer.id, name: @car.dealer.name }
    }
  end
end