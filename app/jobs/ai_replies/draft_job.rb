class AiReplies::DraftJob < ApplicationJob
  queue_as :low

  def perform(message)
    AiReplies::DraftService.new(message: message).perform
  end
end
