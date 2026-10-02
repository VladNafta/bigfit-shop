require "test_helper"

class ProductTest < ActiveSupport::TestCase
  test "адреса товару формується транслітерацією назви" do
    product = Product.create!(name: "Светр із мериносу", category: categories(:dresses), price: 2000)
    assert_equal "svetr-iz-merynosu", product.slug
  end

  test "однакові назви отримують різні адреси" do
    a = Product.create!(name: "Худі", category: categories(:dresses), price: 1000)
    b = Product.create!(name: "Худі", category: categories(:dresses), price: 1100)
    assert_equal "khudi", a.slug
    assert_equal "khudi-2", b.slug
  end

  test "знижка рахується у відсотках" do
    assert products(:dress).on_sale?
    assert_equal 25, products(:dress).discount_percent
    assert_not products(:sneaker).on_sale?
  end

  test "стара ціна має бути більшою за нову" do
    product = products(:sneaker)
    product.old_price = 1000
    assert_not product.valid?
  end

  test "доступні лише розміри, які є на складі" do
    assert_equal [ "56" ], products(:dress).available_sizes.map(&:size)
  end

  test "пошук за назвою і брендом без урахування регістру" do
    assert_includes Product.search("сукня"), products(:dress)
    assert_includes Product.search("stepwide"), products(:sneaker)
    assert_not_includes Product.search("stepwide"), products(:dress)
  end

  test "фільтр за розміром повертає лише товари з таким розміром у наявності" do
    assert_equal [ products(:dress) ], Product.with_sizes([ "56" ]).to_a
    assert_empty Product.with_sizes([ "58" ]), "розмір 58 закінчився"
  end
end
