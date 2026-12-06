dealer1 = Dealer.find_or_create_by(name: "Dewan Motors")
dealer2 = Dealer.find_or_create_by(name: "Shabaz Motors")
dealer3 = Dealer.find_or_create_by(name: "Samuel Williams")

10.times do |i|
  Car.create!(make: "Corolla", model: "Gli", year:  2000, dealer: dealer1)
end

10.times do |i|
  Car.create!(make: "Honda", model: "City", year:  2000, dealer: dealer2)
end

30.times do |i|
  Car.create!(make: "Suzuki", model: "Mehran", year:  2000 + (i % 25), dealer: dealer2)
end
