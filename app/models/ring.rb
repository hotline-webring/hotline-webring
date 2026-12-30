class Ring
  FAKE_ID = -1

  def initialize(redirection_to_link)
    @redirection_to_link = redirection_to_link
    @from_redirection = Redirection.first
  end

  def link
    Redirection.transaction do
      count = Redirection.count
      if count == 0
        redirection_to_link.next_id = FAKE_ID
        redirection_to_link.save!
        id = redirection_to_link.reload.id
        redirection_to_link.update!(next_id: id)
      elsif count == 1
        redirection_to_link.next_id = FAKE_ID
        redirection_to_link.save!
        from_redirection.update!(next_id: redirection_to_link.id)
        redirection_to_link.update!(next_id: from_redirection.id)
      else
        to_redirection = from_redirection.next
        redirection_to_link.update!(next_id: FAKE_ID)
        from_redirection.update!(next: redirection_to_link)
        redirection_to_link.update!(next: to_redirection)
      end
    end
  end

  private

  attr_reader :from_redirection, :redirection_to_link
end
