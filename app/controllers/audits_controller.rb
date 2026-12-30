class AuditsController < ApplicationController
  before_action :require_planner, only: [:new, :create, :edit, :update, :destroy]
  before_action :load_audit, only: [:show, :edit, :update, :destroy, :reschedule, :submit_review, :report, :ai_summary]
  def index
    @audits = Audit.includes(:auditee, :reviewer, :audit_assignments).order(scheduled_at: :desc)
    @audits = @audits.select { |audit| audit.visible_to?(current_user) } unless current_user.admin?
  end
  def show
    @responses = @audit.audit_responses.index_by(&:checklist_item_id)
  end
  def new = @audit = Audit.new(scheduled_at: 1.day.from_now)
  def create
    @audit = Audit.new(audit_params.except(:auditor_ids, :documents).merge(created_by: current_user))
    if save_audit_with_assignments
      @audit.documents.attach(audit_params[:documents]) if audit_params[:documents].present?
      redirect_to @audit, notice: "Audit scheduled"
    else
      render :new, status: :unprocessable_entity
    end
  end
  def edit
    head :forbidden unless current_user.admin? || @audit.created_by_id == current_user.id
  end
  def update
    head(:forbidden) and return unless current_user.admin? || @audit.created_by_id == current_user.id
    if @audit.update(audit_params.except(:auditor_ids, :documents, :checklist_id, :scheduled_at)) && assign_auditors
      @audit.documents.attach(audit_params[:documents]) if audit_params[:documents].present?
      redirect_to @audit, notice: "Audit updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end
  def destroy
    head(:forbidden) and return unless current_user.admin?
    @audit.destroy!
    redirect_to audits_path, notice: "Audit deleted"
  end
  def reschedule
    head(:forbidden) and return unless current_user.admin? || @audit.created_by_id == current_user.id
    head(:unprocessable_entity) and return if @audit.status == "approved"
    new_at = Time.zone.parse(params[:scheduled_at].to_s) rescue nil
    if !new_at || params[:reason].to_s.strip.empty?
      redirect_to @audit, alert: "Valid new date and reason required" and return
    end
    Audit.transaction do
      @audit.schedule_changes.create!(changed_by: current_user, old_at: @audit.scheduled_at, new_at: new_at, reason: params[:reason])
      @audit.update!(scheduled_at: new_at)
    end
    redirect_to @audit, notice: "Audit rescheduled"
  end
  def submit_review
    decision = params[:decision]
    if decision == "submit"
      head(:forbidden) and return unless @audit.auditor?(current_user) && @audit.status.in?(%w[scheduled in_progress changes_requested])
      count = @audit.audit_responses.count
      head(:unprocessable_entity) and return unless count == @audit.checklist.checklist_items.count && count.positive?
      @audit.update!(status: "awaiting_review")
    elsif %w[approve request_changes].include?(decision)
      head(:forbidden) and return unless current_user.admin? || @audit.reviewer_id == current_user.id
      head(:unprocessable_entity) and return unless @audit.status == "awaiting_review"
      if decision == "approve"
        head(:unprocessable_entity) and return if @audit.findings.where(status: "open").exists?
        @audit.update!(status: "approved", completed_at: Time.current, review_note: params[:review_note])
      else
        @audit.update!(status: "changes_requested", review_note: params[:review_note])
      end
    else
      head :unprocessable_entity and return
    end
    redirect_to @audit, notice: "Workflow updated"
  end
  def report
    pdf = Prawn::Document.new(page_size: "A4")
    pdf.text "AUDIT REPORT", size: 22, style: :bold
    pdf.move_down 12
    [["Audit", @audit.title], ["Status", @audit.status.humanize], ["Scheduled", @audit.scheduled_at.to_s],
     ["Auditee", @audit.auditee.name], ["Auditors", @audit.auditors.map(&:name).join(", ")],
     ["Reviewer", @audit.reviewer.name], ["Scope", @audit.scope.to_s], ["Review note", @audit.review_note.to_s]].each do |k,v|
      pdf.text "#{k}: #{v}", size: 10
    end
    pdf.move_down 16
    pdf.text "CHECKLIST RESPONSES", style: :bold
    @audit.checklist.checklist_items.each_with_index do |item, idx|
      r = @audit.audit_responses.find_by(checklist_item_id: item.id)
      pdf.move_down 7
      pdf.text "#{idx+1}. #{item.question}", size: 10
      pdf.text "Answer: #{r&.answer || 'Pending'} | #{r&.notes}", size: 9
    end
    pdf.move_down 16
    pdf.text "FINDINGS (#{@audit.findings.count})", style: :bold
    @audit.findings.each do |f|
      pdf.move_down 8
      pdf.text "#{f.title} | #{f.severity} | #{f.status}", style: :bold, size: 10
      pdf.text f.description, size: 9
      pdf.text "Corrective action: #{f.corrective_action}", size: 9
    end
    send_data pdf.render, filename: "audit-#{@audit.id}.pdf", type: "application/pdf", disposition: "attachment"
  end
  def ai_summary
    head(:forbidden) and return unless @audit.auditor?(current_user) || @audit.reviewer_id == current_user.id
    input = @audit.findings.map { |f| "#{f.severity}: #{f.title} (#{f.status}) #{f.description}" }.join("\n")
    @suggestion = AiAssistant.suggest("Summarize audit findings and recommended follow-up actions in 200 words. Never imply verified compliance.", input)
    render :ai_summary
  end
  private
  def audit_params
    params.require(:audit).permit(:title, :scope, :checklist_id, :auditee_id, :reviewer_id, :scheduled_at, auditor_ids: [], documents: [])
  end
  def save_audit_with_assignments
    Audit.transaction do
      @audit.save!
      ids = Array(audit_params[:auditor_ids]).reject(&:blank?).map(&:to_i).uniq
      raise ActiveRecord::RecordInvalid.new(@audit), "Pick at least one auditor" if ids.empty?
      ids.each { |id| @audit.audit_assignments.create!(user: User.auditors.find(id)) }
    end
    true
  rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotFound => e
    @audit.errors.add(:base, e.message)
    false
  end
  def assign_auditors
    ids = Array(audit_params[:auditor_ids]).reject(&:blank?).map(&:to_i).uniq
    return false if ids.empty? || User.auditors.where(id: ids).count != ids.size
    @audit.auditor_ids = ids
    true
  end
end
