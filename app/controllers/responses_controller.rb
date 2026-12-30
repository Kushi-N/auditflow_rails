class ResponsesController < ApplicationController
  before_action :load_audit
  before_action :authorize_edit
  def create
    item = @audit.checklist.checklist_items.find(params.require(:audit_response)[:checklist_item_id])
    response = @audit.audit_responses.find_or_initialize_by(checklist_item: item)
    response.assign_attributes(response_params.except(:documents).merge(answered_by: current_user))
    if response.save
      response.documents.attach(response_params[:documents]) if response_params[:documents].present?
      @audit.update!(status: "in_progress") if @audit.status == "scheduled"
      redirect_to @audit, notice: "Checklist answer saved"
    else
      redirect_to @audit, alert: response.errors.full_messages.to_sentence
    end
  end
  def update = create
  private
  def response_params = params.require(:audit_response).permit(:answer, :notes, documents: [])
end
