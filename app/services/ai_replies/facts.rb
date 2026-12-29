# The approved facts of an inbox's website, from the YAML file at AI_REPLY_FACTS_PATH (see eclix/ai_reply_facts.example.yml).
class AiReplies::Facts
  pattr_initialize :inbox

  # Our website inboxes are named "site.com" or "site.com (support)".
  def site
    inbox.name.split.first.downcase
  end

  def site_facts
    data['sites'][site]
  end

  def shared_facts
    data['shared']
  end

  def handover_users
    inbox.account.users.where(id: data['handover_user_ids'])
  end

  private

  def data
    @data ||= YAML.safe_load_file(ENV.fetch('AI_REPLY_FACTS_PATH'))
  end
end
