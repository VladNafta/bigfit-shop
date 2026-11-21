module ApplicationHelper
  # Ціна у гривнях: 1 299 ₴ (нерозривні пробіли, щоб сума не переносилась)
  def money(amount)
    number_to_currency(amount, unit: "₴", format: "%n\u00A0%u", precision: 0, delimiter: "\u00A0")
  end

  # Зображення товару: завантажене фото або ілюстрація з каталогу assets
  def product_image(product, **options)
    options[:alt] ||= product.name
    if product.image.attached?
      image_tag(url_for(product.image), **options)
    else
      image_tag("products/#{product.image_name.presence || 'placeholder.svg'}", **options)
    end
  end

  # Відмінювання іменника після числа: 1 відгук, 2 відгуки, 5 відгуків
  def ua_plural(count, one, few, many)
    n = count % 100
    word = if n.between?(11, 14) then many
    elsif count % 10 == 1 then one
    elsif (count % 10).between?(2, 4) then few
    else many
    end
    "#{count} #{word}"
  end

  # Дата словами з малої літери: 29 листопада 2026
  def ua_date(time)
    l(time.to_date, format: :long).downcase
  end

  def rating_stars(value)
    return "" if value.nil?
    full = value.round
    tag.span("★" * full + "☆" * (5 - full), class: "rating-stars", title: "#{value} з 5")
  end

  def order_status_badge(order)
    tag.span(order.status_name, class: "order-status #{order.status}")
  end

  # Активний пункт меню адмін-панелі
  def admin_nav_link(title, path)
    active = current_page?(path) || (path != admin_root_path && request.path.start_with?(path))
    link_to title, path, class: "nav-link#{' active' if active}"
  end

  def sizes_line(product)
    sizes = product.available_sizes.map(&:size)
    sizes.any? ? "Розміри: #{sizes.join(', ')}" : "Немає в наявності"
  end

  # Параметри фільтра каталогу зі зміною одного значення
  def catalog_params(overrides = {})
    request.query_parameters.merge(overrides.stringify_keys).compact_blank
  end
end
