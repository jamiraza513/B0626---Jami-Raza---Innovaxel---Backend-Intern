module Api
  class EventsController < ApplicationController
    def index

      events = Event.all
      events = events.upcoming if params[:upcoming_only].in?([ "true", "1", true ])


      direction = params[:sort] == "desc" ? :desc : :asc
      events = events.sorted_by_date(direction)

      render json: events
    end

    def show
      event = Event.find(params[:id])
      render json: event
    end

    def create

      event = Event.new(event_params)

      if event.save
        render json: event, status: :created
      else
        render_validation_errors(event)
      end
    end

    private

    def event_params
      params.require(:event).permit(:name, :total_seats, :event_date)
    end
  end
end
