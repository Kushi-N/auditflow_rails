class FindingsController < ApplicationController
  before_action :load_audit
  before_action :set_finding, only: [:update, :resolve, :verify, :ai_suggest]
  def create
    head(:forbidden) and return unless @audit.editable_by?(current_user)
    finding = @audit.findings.new(finding_params.except(:documents).merge(created_by: current_user))
    if finding.save
      finding.documents.attach(finding_params[:documents]) if finding_params[:documents].present?
      redirect_to @audit, notice: "Finding created"
    else
      redirect_to @audit, alert: finding.errors.full_messages.to_sentence
    end
  end
  def update
    head(:forbidden) and return unless @audit.editable_by?(current_user)
    if @finding.update(finding_params.except(:documents))
      @finding.documents.attach(finding_params[:documents]) if finding_params[:documents].present?
      redirect_to @audit, notice: "Finding updated"
    else
      redirect_to @audit, alert: @finding.errors.full_messages.to_sentence
    end
  end
  def resolve
    head(:forbidden) and return unless current_user.admin? || @audit.auditee_id == current_user.id
    head(:unprocessable_entity) and return if @audit.status == "approved"
    action = params[:corrective_action].to_s.strip
    if action.empty?
      redirect_to @audit, alert: "Enter corrective action" and return
    end
    @finding.update!(status: "resolved", corrective_action: action, resolved_at: Time.current)
    @finding.documents.attach(params[:documents]) if params[:documents].present?
    redirect_to @audit, notice: "Resolution submitted for verification"
  end
  def verify
    head(:forbidden) and return unless @audit.auditor?(current_user)
    head(:unprocessable_entity) and return if @audit.status == "approved" || @finding.status != "resolved"
    @finding.update!(status: params[:decision] == "accept" ? "verified" : "open")
    redirect_to @audit, notice: "Resolution reviewed"
  end
  def ai_suggest
    head(:forbidden) and return unless @audit.auditor?(current_user) || @audit.reviewer_id == current_user.id
    @suggestion = AiAssistant.suggest("Suggest severity, likely impact, and corrective actions. Express uncertainty; a human must review.", "Finding: #{@finding.title}\n#{@finding.description}")
    render :ai_suggest
  end
  private
  def set_finding = @finding = @audit.findings.find(params[:id])
  def finding_params = params.require(:finding).permit(:title, :description, :severity, documents: [])
end
