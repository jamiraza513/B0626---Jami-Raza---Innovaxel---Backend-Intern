module Api
  class RegistrationsController < ApplicationController
    def create

      user_name = registration_params[:user_name].to_s.strip

      if user_name.blank?
        return render json: { errors: [ "User name is required" ] }, status: :bad_request
      end

      registration = nil

      ActiveRecord::Base.transaction do
        event = Event.find(params[:event_id])

        if event.full?
          return render json: { errors: [ "Event is full. No seats available." ] }, status: :unprocessable_entity
        end

        if event.active_registrations.exists?(user_name: user_name)
          return render json: { errors: [ "User is already registered for this event" ] }, status: :unprocessable_entity
        end

        registration = event.registrations.create!(
          user_name: user_name,
          registered_at: Time.current,
          status: "active"
        )
      end

      render json: registration, status: :created
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Event not found" }, status: :not_found
    rescue ActiveRecord::RecordNotUnique
      render json: { errors: [ "User is already registered for this event" ] }, status: :unprocessable_entity
    rescue ActiveRecord::RecordInvalid => e
      render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
    end

    def destroy

      user_name = params[:user_name].to_s.strip

      if user_name.blank?
        return render json: { errors: [ "User name is required" ] }, status: :bad_request
      end

      registration = nil

      ActiveRecord::Base.transaction do
        event = Event.find(params[:event_id])
        registration = event.active_registrations.find_by(user_name: user_name)

        unless registration
          return render json: { errors: [ "No active registration found for this user" ] }, status: :not_found
        end

        registration.update!(status: "cancelled")
      end

      render json: {
        message: "Registration cancelled successfully",
        registration: registration
      }
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Event not found" }, status: :not_found
    end

    private

    def registration_params
      params.require(:registration).permit(:user_name)
    end
  end
end
