# Тестовий платіжний шлюз (sandbox).
# Перевіряє реквізити картки так само, як це робить справжній еквайринг
# (алгоритм Луна, строк дії, CVV), але гроші не списує.
# Тестові картки:
#   4242 4242 4242 4242 — успішна оплата
#   4000 0000 0000 0002 — відмова банку (недостатньо коштів)
class PaymentGateway
  Result = Struct.new(:success, :transaction_id, :brand, :last4, :error, keyword_init: true) do
    def success? = success
  end

  DECLINED_CARDS = { "4000000000000002" => "Недостатньо коштів на картці" }.freeze

  def self.charge(order:, number:, expiry:, cvv:, holder:)
    new.charge(order:, number:, expiry:, cvv:, holder:)
  end

  def charge(order:, number:, expiry:, cvv:, holder:)
    number = number.to_s.gsub(/\D/, "")
    brand = card_brand(number)

    error = validate(number, expiry.to_s, cvv.to_s, holder.to_s)
    error ||= DECLINED_CARDS[number]

    payment = order.payments.create!(
      amount: order.total,
      status: error ? :declined : :succeeded,
      card_brand: brand,
      card_last4: number.last(4),
      transaction_id: "TX#{SecureRandom.hex(6).upcase}",
      error_message: error
    )
    order.mark_paid! if payment.succeeded?

    Result.new(success: payment.succeeded?, transaction_id: payment.transaction_id,
               brand: brand, last4: payment.card_last4, error: error)
  end

  # Алгоритм Луна — контрольна сума номера картки
  def self.luhn_valid?(number)
    digits = number.to_s.reverse.chars.map(&:to_i)
    sum = digits.each_with_index.sum { |d, i| i.odd? ? (d * 2 > 9 ? d * 2 - 9 : d * 2) : d }
    digits.any? && (sum % 10).zero?
  end

  private
    def validate(number, expiry, cvv, holder)
      return "Вкажіть ім'я власника картки" if holder.strip.length < 3
      return "Номер картки має містити 16 цифр" unless number.length == 16
      return "Неправильний номер картки" unless self.class.luhn_valid?(number)
      return "Строк дії вкажіть у форматі ММ/РР" unless expiry =~ %r{\A(0[1-9]|1[0-2])/(\d{2})\z}

      month = Regexp.last_match(1).to_i
      year = 2000 + Regexp.last_match(2).to_i
      return "Строк дії картки минув" if Date.new(year, month, -1) < Date.current
      return "CVV має містити 3 цифри" unless cvv =~ /\A\d{3}\z/
      nil
    end

    def card_brand(number)
      case number
      when /\A4/ then "Visa"
      when /\A(5[1-5]|2[2-7])/ then "Mastercard"
      else "Картка"
      end
    end
end
