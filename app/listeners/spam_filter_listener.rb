# Has our classifier look at the first message of a new conversation. Off unless SPAM_FILTER_URL is set.
class SpamFilterListener < BaseListener
  def message_created(event)
    return if ENV['SPAM_FILTER_URL'].blank?

    message = event.data[:message]
    return unless message.incoming? && !message.auto_reply_email?
    return unless message.inbox.email? || message.inbox.web_widget?
    return unless starts_conversation?(message)

    SpamFilter::ClassifyConversationJob.perform_later(message)
  end

  private

  def starts_conversation?(message)
    message.conversation.messages.where(message_type: %i[incoming outgoing]).minimum(:id) == message.id
  end
end
