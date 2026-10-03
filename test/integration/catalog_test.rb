require "test_helper"

# Функція 2: наповнення та перегляд товарів
class CatalogTest < ActionDispatch::IntegrationTest
  test "каталог показує лише активні товари" do
    get products_path
    assert_response :success
    assert_select ".product-card", 2
    assert_select ".product-card .title", text: "Прихована сукня", count: 0
  end

  test "фільтри за типом, статтю і розміром" do
    get products_path(kind: "shoes")
    assert_select ".product-card .title", text: "Кросівки Comfort Wide"
    assert_select ".product-card", 1

    get products_path(gender: "women", sizes: [ "56" ])
    assert_select ".product-card .title", text: "Сукня на запах"
    assert_select ".product-card", 1
  end

  test "пошук" do
    get products_path(q: "кросівки")
    assert_select ".product-card", 1
  end

  test "сторінка товару з розмірами" do
    get product_path(products(:dress))
    assert_response :success
    assert_select "h1", "Сукня на запах"
    assert_select ".size-picker label", 2
    assert_select ".size-picker input[disabled]", 1 # розмір 58 закінчився
  end

  test "адміністратор додає товар із розмірами" do
    sign_in_as users(:admin)
    get new_admin_product_path
    assert_response :success

    assert_difference [ "Product.count" ], 1 do
      post admin_products_path, params: { product: {
        name: "Сорочка лляна", brand: "Curvy Line", category_id: categories(:dresses).id, gender: "women", price: 1290,
        product_sizes_attributes: { "0" => { size: "60", stock: 4, position: 0 }, "1" => { size: "", stock: 0 } }
      } }
    end
    product = Product.find_by!(slug: "sorochka-lliana")
    assert_equal [ "60" ], product.product_sizes.map(&:size), "порожній рядок розміру не зберігається"
    assert_redirected_to admin_products_path
  end

  test "адміністратор змінює ціну і залишок" do
    sign_in_as users(:admin)
    size = product_sizes(:sneaker_46)
    patch admin_product_path(products(:sneaker)), params: { product: { price: 1999,
      product_sizes_attributes: { "0" => { id: size.id, size: "46", stock: 10 } } } }
    assert_equal 1999, products(:sneaker).reload.price
    assert_equal 10, size.reload.stock
  end

  test "покупець не має доступу до адмін-панелі" do
    sign_in_as users(:customer)
    get admin_products_path
    assert_redirected_to root_path
  end
end
