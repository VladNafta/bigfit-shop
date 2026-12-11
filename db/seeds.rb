# Початкові дані магазину BigFit.
# Скрипт ідемпотентний: його можна запускати повторно (у т. ч. при кожному деплої на Render),
# існуючі записи оновлюються, нові — додаються, дублікати не створюються.

puts "Наповнення бази даних…"

# ---------- Категорії ----------
categories = [
  { slug: "dresses",   name: "Сукні",                kind: :clothing, image_name: "dresses.svg" },
  { slug: "tshirts",   name: "Футболки і поло",      kind: :clothing, image_name: "tshirts.svg" },
  { slug: "shirts",    name: "Сорочки",              kind: :clothing, image_name: "shirts.svg" },
  { slug: "knitwear",  name: "Светри і кардигани",   kind: :clothing, image_name: "knitwear.svg" },
  { slug: "hoodies",   name: "Худі та світшоти",     kind: :clothing, image_name: "hoodies.svg" },
  { slug: "jeans",     name: "Джинси",               kind: :clothing, image_name: "jeans.svg" },
  { slug: "trousers",  name: "Штани",                kind: :clothing, image_name: "trousers.svg" },
  { slug: "outerwear", name: "Верхній одяг",         kind: :clothing, image_name: "outerwear.svg" },
  { slug: "sneakers",  name: "Кросівки",             kind: :shoes,    image_name: "sneakers.svg" },
  { slug: "boots",     name: "Черевики",             kind: :shoes,    image_name: "boots.svg" },
  { slug: "shoes",     name: "Туфлі та лофери",      kind: :shoes,    image_name: "shoes.svg" },
  { slug: "cars",      name: "Автомобілі",           kind: :cars,     image_name: "cars.svg" }
]
categories.each_with_index do |attrs, i|
  Category.find_or_initialize_by(slug: attrs[:slug]).update!(attrs.merge(position: i + 1))
end
cat = Category.all.index_by(&:slug)

# ---------- Способи доставки ----------
[
  { code: "np_branch",  name: "Нова пошта — відділення", description: "Доставка у відділення або поштомат",
    price: 80, free_from: 2500, address_type: :branch, estimate: "1–2 дні", position: 1 },
  { code: "np_courier", name: "Нова пошта — кур'єр", description: "Адресна доставка кур'єром",
    price: 130, free_from: 4000, address_type: :courier, estimate: "1–2 дні", position: 2 },
  { code: "ukrposhta",  name: "Укрпошта", description: "Доставка у відділення Укрпошти",
    price: 55, free_from: nil, address_type: :branch, estimate: "3–5 днів", position: 3 },
  { code: "pickup",     name: "Самовивіз з магазину", description: "м. Івано-Франківськ, вул. Незалежності, 25",
    price: 0, free_from: nil, address_type: :pickup, estimate: "сьогодні", position: 4 }
].each { |attrs| DeliveryMethod.find_or_initialize_by(code: attrs[:code]).update!(attrs) }

# ---------- Товари ----------
CLOTHING = %w[52 54 56 58 60 62 64 66 68]
WOMEN_SHOES = %w[41 42 43 44]
MEN_SHOES = %w[44 45 46 47 48 49 50]
CAR_SEATS = [ "5 місць", "7 місць" ]

# Залишки генеруються детерміновано, щоб при повторному запуску не «стрибали»
def stock_for(slug, size)
  (slug.sum + size.to_i * 7) % 9
end

products = [
  [ "Сукня на запах «Слива»", "dress-wrap-plum.svg", "dresses", :women, "Mirella", 1890, 2290, "сливовий", "95% віскоза, 5% еластан",
    "Сукня на запах довжини міді з V-подібним вирізом. Запах можна регулювати поясом, тому сукня добре сідає на фігуру з будь-яким обхватом талії. Тканина тягнеться і не мнеться." ],
  [ "Сукня міді з рукавом-ліхтариком", "dress-midi-coral.svg", "dresses", :women, "Mirella", 1690, nil, "кораловий", "100% бавовна",
    "Легка бавовняна сукня трапецієподібного силуету з об'ємним рукавом. Приховує живіт і стегна, підходить на кожен день і для відпочинку." ],
  [ "Трикотажна сукня-футляр", "dress-knit-graphite.svg", "dresses", :women, "Curvy Line", 2150, nil, "графіт", "70% віскоза, 25% поліамід, 5% еластан",
    "Щільний трикотаж утягує і тримає форму. Довжина нижче коліна, розріз ззаду. Класична модель для офісу." ],
  [ "Футболка базова Comfort", "tshirt-basic-white.svg", "tshirts", :unisex, "BigFit Basic", 490, nil, "молочний", "100% бавовна, 180 г/м²",
    "Базова футболка з подовженою спинкою, яка не задирається. Щільна бавовна не просвічує і не деформується після прання." ],
  [ "Футболка оверсайз «Олива»", "tshirt-oversize-olive.svg", "tshirts", :men, "Urban XL", 650, 790, "оливковий", "95% бавовна, 5% еластан",
    "Вільна футболка зі спущеним плечем. Подовжений рукав і широкий манжет горловини." ],
  [ "Поло класичне", "tshirt-polo-navy.svg", "tshirts", :men, "Gentleman Plus", 890, nil, "темно-синій", "100% бавовна піке",
    "Поло з тканини піке з бічними розрізами — зручне, якщо носити навипуск. Комір не скручується." ],
  [ "Сорочка лляна оверсайз", "shirt-linen-sky.svg", "shirts", :women, "Curvy Line", 1290, nil, "небесний", "100% льон",
    "Вільна сорочка з льону, яку можна носити заправленою або як легкий жакет. Вкорочений рукав." ],
  [ "Сорочка фланелева в клітинку", "shirt-flannel-red.svg", "shirts", :men, "Lumber King", 1150, 1350, "червоний", "100% бавовна, фланель",
    "Тепла фланелева сорочка з двома нагрудними кишенями. Розширений крій у плечах і животі." ],
  [ "Светр із мериносу", "sweater-merino-mustard.svg", "knitwear", :women, "Nordic Soft", 2390, nil, "гірчичний", "50% вовна мериноса, 50% акрил",
    "М'який светр з орнаментом, який не колеться. Подовжений крій прикриває стегна." ],
  [ "Кардиган оверсайз", "sweater-cardigan-beige.svg", "knitwear", :women, "Nordic Soft", 1990, 2490, "бежевий", "60% бавовна, 40% акрил",
    "Затишний кардиган із великими кишенями. Добре поєднується із сукнями та джинсами." ],
  [ "Худі на флісі", "hoodie-fleece-grey.svg", "hoodies", :unisex, "Urban XL", 1450, nil, "сірий меланж", "80% бавовна, 20% поліестер",
    "Тепле худі з начосом та кишенею-кенгуру. Капюшон із регульованим шнурком." ],
  [ "Худі на блискавці", "hoodie-zip-black.svg", "hoodies", :men, "Urban XL", 1590, nil, "чорний", "70% бавовна, 30% поліестер",
    "Худі на металевій блискавці з подовженою спинкою, манжети з еластаном." ],
  [ "Джинси стрейч прямі", "jeans-stretch-blue.svg", "jeans", :men, "Denim Giant", 1790, nil, "синій", "98% бавовна, 2% еластан",
    "Прямі джинси з високою посадкою та розширеним стегном — не тиснуть при ходьбі й сидінні." ],
  [ "Джинси мом з високою талією", "jeans-mom-light.svg", "jeans", :women, "Denim Giant", 1690, 1990, "світло-блакитний", "99% бавовна, 1% еластан",
    "Модні мом-джинси з високою посадкою. Широкий пояс не врізається в живіт." ],
  [ "Чинос із бавовни", "trousers-chino-sand.svg", "trousers", :men, "Gentleman Plus", 1390, nil, "пісочний", "97% бавовна, 3% еластан",
    "Класичні чинос з еластичними вставками в поясі. Звужуються донизу." ],
  [ "Штани класичні зі стрілками", "trousers-classic-black.svg", "trousers", :women, "Curvy Line", 1490, nil, "чорний", "65% поліестер, 32% віскоза, 3% еластан",
    "Офісні штани прямого крою з високою посадкою і м'яким поясом на гумці ззаду." ],
  [ "Пуховик подовжений", "jacket-puffer-teal.svg", "outerwear", :women, "Warm Hug", 4290, 4990, "бірюзовий", "утеплювач: 80% пух, 20% перо",
    "Теплий пуховик нижче стегон. Двостороння блискавка — зручно сідати в авто. Знімний капюшон." ],
  [ "Куртка софтшел", "jacket-softshell-khaki.svg", "outerwear", :men, "Trail Big", 2890, nil, "хакі", "94% поліестер, 6% еластан, мембрана",
    "Вітрозахисна куртка з мембраною для міжсезоння. Регульовані манжети та низ." ],
  [ "Пальто вовняне", "coat-wool-camel.svg", "outerwear", :women, "Warm Hug", 5490, nil, "кемел", "60% вовна, 40% поліестер",
    "Двобортне пальто прямого крою. Підкладка з віскози, внутрішні кишені." ],
  [ "Парка зимова", "coat-parka-bordeaux.svg", "outerwear", :men, "Trail Big", 4790, 5590, "бордовий", "утеплювач Thinsulate",
    "Зимова парка до −25 °C з хутряною облямівкою капюшона та чотирма кишенями." ],
  [ "Кросівки Comfort Wide", "sneaker-comfort-white.svg", "sneakers", :women, "StepWide", 2190, nil, "білий", "натуральна шкіра, підошва EVA",
    "Кросівки на широку стопу (повнота H) з ортопедичною устілкою. Легкі й амортизують при ходьбі." ],
  [ "Кросівки бігові XL Run", "sneaker-run-blue.svg", "sneakers", :men, "StepWide", 2590, 2990, "синій", "текстиль, гумова підошва",
    "Бігові кросівки з посиленим задником і широкою колодкою для ваги до 150 кг." ],
  [ "Черевики челсі", "boot-chelsea-brown.svg", "boots", :men, "Oak Boots", 3190, nil, "коричневий", "натуральна шкіра, гума",
    "Класичні челсі з еластичними вставками — легко взувати при високому підйомі." ],
  [ "Черевики зимові на хутрі", "boot-winter-black.svg", "boots", :women, "Oak Boots", 3490, nil, "чорний", "натуральна шкіра, вовняне хутро",
    "Теплі черевики на шнурівці з блискавкою збоку. Протиковзна підошва." ],
  [ "Лофери шкіряні", "loafer-leather-cognac.svg", "shoes", :men, "Gentleman Plus", 2490, nil, "коньячний", "натуральна шкіра",
    "Лофери з м'якої шкіри для широкої стопи. Підходять до костюма і до джинсів." ],
  [ "Мокасини замшеві", "loafer-suede-grey.svg", "shoes", :women, "StepWide", 1890, 2290, "сірий", "натуральна замша",
    "Легкі мокасини з гнучкою підошвою, повнота H." ],
  [ "Позашляховик Titan XL", "car-suv-graphite.svg", "cars", :unisex, "Titan Motors", 1890000, nil, "графітовий", "сталевий кузов, шкіряний салон",
    "Повнорозмірний колісний позашляховик із просторим салоном: широкі сидіння з електрорегулюванням, великий кут відкриття дверей і низький поріг — зручно сідати й виходити. Повний привід, дизель 3,0 л, автомат." ]
]

products.each do |name, image, cat_slug, gender, brand, price, old_price, color, material, description|
  product = Product.find_or_initialize_by(image_name: image)
  product.update!(name:, category: cat[cat_slug], gender:, brand:, price:, old_price:, color:, material:,
                  description:, active: true)
  sizes = if cat[cat_slug].cars?
    CAR_SEATS
  elsif cat[cat_slug].shoes?
    gender == :women ? WOMEN_SHOES : MEN_SHOES
  else
    CLOTHING
  end
  sizes.each_with_index do |size, i|
    ps = product.product_sizes.find_or_initialize_by(size: size)
    start_stock = cat[cat_slug].cars? ? 3 : stock_for(product.slug, size)
    ps.update!(position: i, stock: ps.new_record? ? start_stock : ps.stock)
  end
end

# ---------- Користувачі ----------
admin = User.find_or_initialize_by(email_address: "admin@bigfit.ua")
admin.update!(name: "Адміністратор BigFit", phone: "+380972223344", role: :admin,
              password: "admin12345", password_confirmation: "admin12345")

customers = [
  [ "olena@example.com", "Олена Коваль", "+380671112233" ],
  [ "andrii@example.com", "Андрій Мельничук", "+380501234567" ],
  [ "iryna@example.com", "Ірина Бойко", "+380931112244" ]
].map do |email, name, phone|
  User.find_or_initialize_by(email_address: email).tap do |u|
    u.update!(name:, phone:, role: :customer, password: "password123", password_confirmation: "password123") if u.new_record?
  end
end

# ---------- Відгуки ----------
reviews = [
  [ "dress-wrap-plum.svg", 0, 5, "true", "Дуже гарна сукня! Брала 58, сіла ідеально, запах регулюється як треба. Тканина приємна." ],
  [ "dress-wrap-plum.svg", 2, 4, "small", "Колір шикарний, але трохи маломірить у грудях — раджу брати на розмір більше." ],
  [ "jeans-stretch-blue.svg", 1, 5, "true", "Нарешті джинси, які не тиснуть у стегнах. Розмір 62 відповідає таблиці." ],
  [ "sneaker-run-blue.svg", 1, 5, "true", "Широка колодка, нога не втомлюється. При вазі 130 кг амортизація відмінна." ],
  [ "hoodie-fleece-grey.svg", 2, 4, "large", "Тепле й м'яке, але трохи великомірить. Для оверсайзу якраз." ],
  [ "jacket-puffer-teal.svg", 0, 5, "true", "Тепло навіть у мороз, довжина закриває стегна. Двостороння блискавка — супер." ]
]
reviews.each do |image, customer_index, rating, fit, body|
  product = Product.find_by!(image_name: image)
  Review.find_or_create_by!(product:, user: customers[customer_index]) do |r|
    r.rating = rating
    r.fit = fit
    r.body = body
  end
end

# ---------- Звернення ----------
ContactMessage.find_or_create_by!(email: "olena@example.com", topic: "Підбір розміру") do |m|
  m.name = "Олена Коваль"
  m.user = customers[0]
  m.body = "Добрий день! Обхват грудей 124 см, стегна 132 см. Який розмір пальта обрати?"
end
ContactMessage.find_or_create_by!(email: "maria.test@example.com", topic: "Обмін і повернення") do |m|
  m.name = "Марія"
  m.body = "Чи можна обміняти светр на інший колір, якщо бирки збережені?"
end

puts "Готово: #{Category.count} категорій, #{Product.count} товарів, #{ProductSize.count} розмірів, " \
     "#{DeliveryMethod.count} способи доставки, #{User.count} користувачів, #{Review.count} відгуків."
