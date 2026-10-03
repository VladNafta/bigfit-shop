# Розмірна сітка магазину і підбір розміру за обхватами тіла (см)
module SizeChart
  UA_SIZES = (52..68).step(2).to_a.freeze
  INTERNATIONAL = { 52 => "2XL", 54 => "3XL", 56 => "4XL", 58 => "5XL", 60 => "6XL",
                    62 => "7XL", 64 => "8XL", 66 => "9XL", 68 => "10XL" }.freeze

  # Обхват грудей = розмір × 2; талія і стегна залежать від типу фігури
  def self.rows(gender)
    UA_SIZES.map do |size|
      chest = size * 2
      waist = gender == "men" ? chest - 8 : chest - 14
      hip = gender == "men" ? chest + 2 : chest + 8
      { size: size, intl: INTERNATIONAL[size], chest: chest, waist: waist, hip: hip }
    end
  end

  # Взуття: розмір EU і довжина стопи
  SHOES = { 41 => 26.0, 42 => 26.7, 43 => 27.3, 44 => 28.0, 45 => 28.7,
            46 => 29.3, 47 => 30.0, 48 => 30.7, 49 => 31.3, 50 => 32.0 }.freeze

  # Найменший розмір, у якому всі обхвати не менші за виміряні
  def self.recommend(gender:, chest:, waist:, hip:)
    rows(gender).find { |r| r[:chest] >= chest.to_f && r[:waist] >= waist.to_f && r[:hip] >= hip.to_f }
  end

  def self.recommend_shoe(foot_length)
    SHOES.find { |_size, length| length >= foot_length.to_f }&.first
  end
end
