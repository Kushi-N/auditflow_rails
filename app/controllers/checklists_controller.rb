class ChecklistsController < ApplicationController
  before_action :require_planner, except: [:index, :show]
  before_action :set_checklist, only: [:show, :edit, :update, :destroy]
  def index = @checklists = Checklist.order(created_at: :desc)
  def show; end
  def new = @checklist = Checklist.new
  def create
    @checklist = Checklist.new(checklist_params.merge(created_by: current_user))
    if @checklist.save
      redirect_to @checklist, notice: "Checklist created. Add questions below."
    else
      render :new, status: :unprocessable_entity
    end
  end
  def edit; end
  def update
    if @checklist.update(checklist_params)
      redirect_to @checklist, notice: "Checklist updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end
  def destroy
    if @checklist.destroy
      redirect_to checklists_path, notice: "Checklist deleted"
    else
      redirect_to @checklist, alert: "Checklist has audits and cannot be deleted"
    end
  end
  private
  def set_checklist = @checklist = Checklist.find(params[:id])
  def checklist_params = params.require(:checklist).permit(:title, :description)
end
