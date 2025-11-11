class EventsController < ApplicationController
  before_action :authenticate_user!, only: [ :check_in ]
  before_action :require_admin, only: [ :new, :create, :edit, :update, :destroy ]
  before_action :set_event, only: %i[show edit update destroy check_in]

  def index
    current_events_query = Event.where("event_finish >= ?", Time.current).order(:event_finish)
    past_events_query = Event.where("event_finish < ?", Time.current).order(event_finish: :desc)

    if current_user && current_user.role && (current_user.role.role_name == "Admin" || current_user.role.role_name == "Member" || current_user.role.role_name == "Alumni")
      @current_events = current_events_query
      @past_events = past_events_query
    else
      @current_events = current_events_query.where(is_public: true)
      @past_events = past_events_query.where(is_public: true)
    end
  end

  def show
  end

  def new
    @event = Event.new
  end

  def edit
  end

  def create
    @event = Event.new(event_params)

    respond_to do |format|
      if @event.save
        format.html { redirect_to @event, notice: "Event was successfully created." }
        format.json { render :show, status: :created, location: @event }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @event.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @event.update(event_params)
        format.html { redirect_to @event, notice: "Event was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @event }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @event.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @event.destroy!

    respond_to do |format|
      format.html { redirect_to events_path, notice: "Event was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # Check-in action
  def check_in
    # Validate event is active
    unless @event.active?
      redirect_to events_path, alert: "This event is not currently active for check-in." and return
    end

    # Validate user has permission to check in
    unless @event.can_check_in?(current_user)
      redirect_to events_path, alert: "You do not have permission to check in to this event." and return
    end

    # Check if already checked in
    if @event.user_checked_in?(current_user)
      redirect_to events_path, alert: "You are already checked in for this event." and return
    end

    # Attempt to create attendance record (with race condition protection)
    begin
      attendance = @event.attendances.create!(
        user: current_user,
        checked_in_at: Time.current
      )

      redirect_to events_path, notice: "Successfully checked in to #{@event.event_name}!"
    rescue ActiveRecord::RecordInvalid => e
      # Handle duplicate check-in attempt (race condition caught by unique index)
      redirect_to events_path, alert: "You are already checked in for this event."
    rescue => e
      # Handle any other errors (network issues, etc.)
      redirect_to events_path, alert: "Check-in failed. Please try again."
    end
  end

  private

  def set_event
    @event = Event.find(params.expect(:id))
  end

  def require_admin
    unless current_user && current_user.role && current_user.role.role_name == "Admin"
      redirect_to events_path, alert: "You must be an admin to perform this action."
    end
  end

  def event_params
    params.require(:event).permit(
      :event_name,
      :event_location,
      :event_info,
      :event_type,
      :event_start,
      :event_finish,
      :speaker_name,
      :event_points,
      :is_public
    )
  end
end
