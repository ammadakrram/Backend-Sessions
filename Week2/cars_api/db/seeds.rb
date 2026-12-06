Car.find_each do |car|
  car.update!(
    price: rand(1_000_000..5_000_000),
    status: ["available", "sold"].sample
  )
end