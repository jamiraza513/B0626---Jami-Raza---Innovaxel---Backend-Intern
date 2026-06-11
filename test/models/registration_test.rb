require "test_helper"

class RegistrationTest < ActiveSupport::TestCase
  test "valid registration" do
    event = events(:conference)
    registration = Registration.new(
      event: event,
      user_name: "Charlie",
      registered_at: Time.current,
      status: "active"
    )
    assert registration.valid?
  end

  test "prevents duplicate active registration" do
    event = events(:conference)
    registration = Registration.new(
      event: event,
      user_name: registrations(:alice_registration).user_name,
      registered_at: Time.current,
      status: "active"
    )
    assert_not registration.valid?
  end

  test "cancelled registration frees seat" do
    registration = registrations(:alice_registration)
    event = registration.event
    seats_before = event.available_seats

    registration.cancel!

    assert_equal "cancelled", registration.status
    assert_equal seats_before + 1, event.reload.available_seats
  end
end
