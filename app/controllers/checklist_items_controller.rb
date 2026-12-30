class ChecklistItemsController < ApplicationController
  before_action :require_planner
  def create
    checklist = Checklist.find(params[:checklist_id])
    head(:forbidden) and return if checklist.audits.exists?
    item = checklist.checklist_items.new(params.require(:checklist_item).permit(:question, :position))
    redirect_to checklist, (item.save ? {notice: "Question added"} : {alert: item.errors.full_messages.to_sentence})
  end
  def destroy
    checklist = Checklist.find(params[:checklist_id])
    head(:forbidden) and return if checklist.audits.exists?
    checklist.checklist_items.find(params[:id]).destroy
    redirect_to checklist, notice: "Question removed"
  end
end
