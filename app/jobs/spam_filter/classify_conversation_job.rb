# Label only: the conversation's status, assignee and notifications are left alone.
class SpamFilter::ClassifyConversationJob < ApplicationJob
  queue_as :low

  LABEL = 'spam'.freeze
  TIMEOUT_SECONDS = 5

  def perform(message)
    result = classify(message)

    message.conversation.with_lock do
      conversation = message.conversation
      # Automation rules label known spam and system emails first; the classifier isn't trained on system emails.
      next if conversation.label_list.any?

      conversation.additional_attributes['spam_score'] = result['score']
      conversation.label_list = [LABEL] if result['spam']
      conversation.save!
    end
  end

  private

  # The fields must match what the classifier was trained on.
  def classify(message)
    response = HTTParty.post(
      "#{ENV.fetch('SPAM_FILTER_URL')}/classify",
      headers: { 'Content-Type' => 'application/json' },
      body: {
        channel: 'Email',
        from_domain: message.sender.email.to_s.split('@').last.to_s,
        subject: message.conversation.additional_attributes['mail_subject'].to_s,
        text: message.content.to_s
      }.to_json,
      timeout: TIMEOUT_SECONDS
    )
    raise "Spam filter returned #{response.code}" unless response.success?

    response.parsed_response
  end
end
