# Has Claude draft a reply when a customer asks about plans, prices or buying API access.
# Off unless AI_REPLY_ANTHROPIC_API_KEY is set.
class AiReplyListener < BaseListener
  # Customers often send a question in several short messages, and the spam label is added in this time too.
  DRAFT_DELAY = 1.minute

  # Only messages with one of these words leave the server. Claude then decides if it is really a sales question.
  SALES_WORDS = Regexp.union(
    /\b(?:pric(?:e|es|ing)|costs?|how\s+much|plans?|api|subscri\w*|purchas\w*|buy|buying|pay\w*|paid|credits?|quot(?:e|es|ation)|billing|upgrade|
        premium|discount|trial|enterprise|licen[cs]e|gpay|phonepe|visa|mastercard)\b/ix,
    /\b(?:preci\w*|cu[aá]nto|compra\w*|pag(?:o|ar|amento)|pre[cç]o\w*|quanto|plano|prix|co[uû]t|combien|acheter|abonnement|tarif\w*|preis\w*|
        kosten|kaufen|abo|prezz\w*|costo|harga|berapa|beli|bayar|fiyat\w*|ücret\w*|kaç\s+(?:lira|tl|para)|trả\s+tiền|giá|gói|mua)\b/ix,
    /قیمت|سعر|اشتراك|цен|купить|тариф|подписк|价格|价钱|多少钱|購入|料金|कीमत/
  )

  def message_created(event)
    return if ENV['AI_REPLY_ANTHROPIC_API_KEY'].blank?

    message = event.data[:message]
    return unless from_customer?(message)
    return unless "#{message.conversation.additional_attributes['mail_subject']} #{message.content}".match?(SALES_WORDS)
    return if AiReplies::Facts.new(message.inbox).site_facts.blank?

    AiReplies::DraftJob.set(wait: DRAFT_DELAY).perform_later(message)
  end

  private

  def from_customer?(message)
    message.incoming? && !message.auto_reply_email? && (message.inbox.email? || message.inbox.web_widget?)
  end
end
