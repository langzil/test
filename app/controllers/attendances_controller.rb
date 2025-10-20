# app/controllers/attendances_controller.rb
class AttendancesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_attendance, only: [:show, :edit, :update, :destroy]

  def index
    # Leaderboard by total_points (NULL-safe, highest first)
    @leaderboard = User
      .select(:id, :first_name, :last_name, :email, :total_points)
      .order(Arel.sql("COALESCE(total_points, 0) DESC"))

    # Optional: show details panel when clicking “View details”
    if params[:user_id].present?
      @selected_user = User.find(params[:user_id])
      @user_attendances = Attendance
        .includes(:event)
        .where(user_id: @selected_user.id)
        .order(created_at: :desc)
    end
  end

  def show; end

  def new
    @attendance = Attendance.new
  end

  def create
    @attendance = Attendance.new(attendance_params)

    # SECURITY TIP: prevent spoofing user_id from the form
    @attendance.user_id = current_user.id

    if @attendance.save
      redirect_to @attendance, notice: "Attendance was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    # SECURITY TIP: don’t allow changing user_id via params
    safe_params = attendance_params.except(:user_id)

    if @attendance.update(safe_params)
      redirect_to @attendance, notice: "Attendance was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @attendance.destroy
    redirect_to attendances_path, notice: "Attendance was successfully deleted."
  end

  def details
    @user = User.find(params[:id])

    # Events this user has actually checked in to (change filter if you want all)
    @attendances = Attendance
      .includes(:event)
      .where(user_id: @user.id)
      .where.not(checked_in_at: nil)
      .order("events.event_start NULLS LAST") 
  end

  private

  def set_attendance
    @attendance = Attendance.find(params[:id])
  end

  def attendance_params
    params.require(:attendance).permit(:user_id, :event_id, :status, :notes)
  end
end
