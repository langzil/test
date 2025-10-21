# app/controllers/admins/attendances_controller.rb
class Admin::AttendancesController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin

  # GET /admin/attendances
  def index
    @leaderboard =
      User.left_joins(attendances: :event)
          .group("users.id")
          .select(
            'users.id, users.first_name, users.last_name, users.email,
            COALESCE(SUM(CASE
              WHEN attendances.checked_in_at IS NOT NULL
                THEN COALESCE(events.event_points, 0)
              ELSE 0
            END), 0) AS pts'
          )
          .order("pts DESC")
  end

  # GET /admin/attendances/users/:id
  def details
    @user = User.find(params[:id])
    @user_attendances = Attendance
      .includes(:event)
      .where(user_id: @user.id)
      .where.not(checked_in_at: nil)
      .order(Arel.sql("attendances.checked_in_at DESC NULLS LAST"))
  end

  private

  def require_admin
    unless current_user&.role&.role_name == "Admin"
      redirect_to events_path, alert: "You must be an admin to perform this action."
    end
  end
end
