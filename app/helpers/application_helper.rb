module ApplicationHelper
  def planner? = current_user&.role.in?(%w[admin auditor])
  def readable_date(date) = date&.strftime("%d %b %Y, %I:%M %p")
end
