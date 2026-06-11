require "test_helper"

module Api
  class RegistrationsControllerTest < ActionDispatch::IntegrationTest
    test "registers user for event" do
      event = events(:conference)

      assert_difference("Registration.count") do
        post api_event_registrations_url(event), params: {
          registration: { user_name: "Eve" }
        }, as: :json
      end

      assert_response :created
      json = JSON.parse(response.body)
      assert_equal "Eve", json["user_name"]
      assert_equal "active", json["status"]
    end

    test "rejects registration when event is full" do
      event = Event.create!(
        name: "Full Event",
        total_seats: 1,
        event_date: 1.week.from_now
      )
      event.registrations.create!(
        user_name: "Taken",
        registered_at: Time.current,
        status: "active"
      )

      post api_event_registrations_url(event), params: {
        registration: { user_name: "Late" }
      }, as: :json

      assert_response :unprocessable_entity
    end

    test "rejects duplicate registration" do
      event = events(:conference)

      post api_event_registrations_url(event), params: {
        registration: { user_name: "Alice" }
      }, as: :json

      assert_response :unprocessable_entity
    end

    test "cancels registration" do
      event = events(:conference)

      delete api_event_registration_url(event, registrations(:alice_registration)),
             params: { user_name: "Alice" }

      assert_response :success
      assert_equal "cancelled", registrations(:alice_registration).reload.status
    end

    test "rejects cancel for unknown user" do
      event = events(:conference)

      delete api_event_registration_url(event, 0), params: { user_name: "Ghost" }

      assert_response :not_found
    end
  end
end
