require "test_helper"

class SizeChartTest < ActiveSupport::TestCase
  test "підбирає найменший розмір, у якому всі обхвати не менші за виміряні" do
    row = SizeChart.recommend(gender: "women", chest: 118, waist: 100, hip: 126)
    assert_equal 60, row[:size] # груди 120, талія 106, стегна 128
    assert_equal "6XL", row[:intl]
  end

  test "широкі стегна збільшують розмір" do
    assert_equal 64, SizeChart.recommend(gender: "women", chest: 110, waist: 95, hip: 135)[:size]
  end

  test "для чоловіків інша таблиця талії" do
    assert_equal 54, SizeChart.recommend(gender: "men", chest: 106, waist: 99, hip: 108)[:size]
  end

  test "якщо обхвати більші за сітку — розміру немає" do
    assert_nil SizeChart.recommend(gender: "women", chest: 150, waist: 130, hip: 160)
  end

  test "розмір взуття за довжиною стопи" do
    assert_equal 46, SizeChart.recommend_shoe(29.1)
    assert_nil SizeChart.recommend_shoe(33)
  end
end
