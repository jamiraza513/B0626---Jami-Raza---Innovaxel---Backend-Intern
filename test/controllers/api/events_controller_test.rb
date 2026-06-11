require "test_helper"

module Api
  class EventsControllerTest < ActionDispatch::IntegrationTest
    test "lists all events" do
      get api_events_url
      assert_response :success

      json = JSON.parse(response.body)
      assert json.length >= 2
      assert json.first.key?("available_seats")
      assert json.first.key?("total_registrations")
    end

    test "filters upcoming events only" do
      event = Event.new(
        name: "Past Event",
        total_seats: 10,
        event_date: 1.day.ago
      )
      event.save(validate: false)

      get api_events_url, params: { upcoming_only: true }
      assert_response :success

      json = JSON.parse(response.body)
      json.each do |event|
        assert Time.parse(event["event_date"]) > Time.current
      end
    end

    test "sorts events by date" do
      get api_events_url, params: { sort: "asc" }
      assert_response :success

      dates = JSON.parse(response.body).map { |e| Time.parse(e["event_date"]) }
      assert_equal dates.sort, dates
    end

    test "creates event" do
      assert_difference("Event.count") do
        post api_events_url, params: {
          event: {
            name: "Hackathon 2026",
            total_seats: 200,
            event_date: 1.month.from_now.iso8601
          }
        }, as: :json
      end

      assert_response :created
      json = JSON.parse(response.body)
      assert_equal "Hackathon 2026", json["name"]
      assert_equal 200, json["available_seats"]
    end

    test "rejects invalid event" do
      post api_events_url, params: {
        event: {
          name: "",
          total_seats: -5,
          event_date: 1.day.ago.iso8601
        }
      }, as: :json

      assert_response :unprocessable_entity
      json = JSON.parse(response.body)
      assert json["errors"].present?
    end

    test "rejects duplicate event name" do
      post api_events_url, params: {
        event: {
          name: events(:conference).name,
          total_seats: 50,
          event_date: 1.month.from_now.iso8601
        }
      }, as: :json

      assert_response :unprocessable_entity
    end
  end
end
