require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "valid event" do
    event = Event.new(
      name: "New Event",
      total_seats: 50,
      event_date: 1.week.from_now
    )
    assert event.valid?
  end

  test "requires unique name" do
    event = Event.new(
      name: events(:conference).name,
      total_seats: 50,
      event_date: 1.week.from_now
    )
    assert_not event.valid?
    assert_includes event.errors[:name], "has already been taken"
  end

  test "requires total seats greater than zero" do
    event = Event.new(
      name: "Invalid Seats Event",
      total_seats: 0,
      event_date: 1.week.from_now
    )
    assert_not event.valid?
  end

  test "requires future event date on create" do
    event = Event.new(
      name: "Past Event",
      total_seats: 10,
      event_date: 1.day.ago
    )
    assert_not event.valid?
    assert_includes event.errors[:event_date], "must be in the future"
  end

  test "calculates available seats" do
    event = events(:workshop)
    assert_equal 9, event.available_seats
    assert_equal 1, event.total_registrations
  end
end
