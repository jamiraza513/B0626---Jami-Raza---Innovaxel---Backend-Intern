class Event < ApplicationRecord
  has_many :registrations, dependent: :destroy
  has_many :active_registrations, -> { active }, class_name: "Registration"

  validates :event_date,  presence: true
  validates :name,        presence: true, uniqueness: { case_sensitive: false }
  validates :total_seats, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validate :event_date_must_be_in_future, on: :create

  scope :upcoming, -> { where("event_date > ?", Time.current) }
  scope :sorted_by_date, ->(direction = :asc) {
    order(event_date: direction == :desc ? :desc : :asc)
  }

  def available_seats
    total_seats - active_registrations.count
  end

  def total_registrations
    active_registrations.count
  end

  def full?
    available_seats <= 0
  end

  def as_json(options = {})
    super(options).merge(
      "available_seats" => available_seats,
      "total_registrations" => total_registrations
    )
  end

  private

  def event_date_must_be_in_future
    return if event_date.blank?

    if event_date <= Time.current
      errors.add(:event_date, "must be in the future")
    end
  end
end
