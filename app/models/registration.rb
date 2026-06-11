class Registration < ApplicationRecord
  belongs_to :event

  STATUSES = %w[active cancelled].freeze

  validates :user_name, presence: true
  validates :registered_at, presence: true
  validates :status, presence: true, inclusion: { in: STATUSES }
  validate :event_must_have_available_seats, on: :create
  validate :user_not_already_registered, on: :create

  scope :active, -> { where(status: "active") }
  scope :cancelled, -> { where(status: "cancelled") }

  def cancel!
    update!(status: "cancelled")
  end

  def active?
    status == "active"
  end

  private

  def event_must_have_available_seats
    return if event.nil?

    if event.full?
      errors.add(:base, "Event is full. No seats available.")
    end
  end

  def user_not_already_registered
    return if event.nil? || user_name.blank?

    if event.active_registrations.exists?(user_name: user_name)
      errors.add(:user_name, "is already registered for this event")
    end
  end
end
