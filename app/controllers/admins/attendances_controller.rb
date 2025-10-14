# app/controllers/admins/attendances_controller.rb
module Admins
  class AttendancesController < ApplicationController
    before_action :authenticate_user!
    before_action :require_admin!
    before_action :set_attendance, only: [:show, :edit, :update, :destroy]

    def index
      @attendances = Attendance.all.order(created_at: :desc)
    end

    def show; end

    def new
      @attendance = Attendance.new
    end

    def create
      @attendance = Attendance.new(attendance_params)
      if @attendance.save
        redirect_to [:admins, @attendance], notice: "Attendance was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @attendance.update(attendance_params)
        redirect_to [:admins, @attendance], notice: "Attendance was successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @attendance.destroy
      redirect_to admins_attendances_path, notice: "Attendance was successfully deleted."
    end

    private

    def set_attendance
      @attendance = Attendance.find(params[:id])
    end

    def attendance_params
      params.require(:attendance).permit(:user_id, :event_id)
    end

    def require_admin!
      redirect_to root_path, alert: "Not authorized" unless current_user&.role&.name == "admin"
    end
  end
end
