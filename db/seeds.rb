# Demo accounts only. Change all passwords before exposing this system.
password = ENV.fetch("SEED_PASSWORD", "DemoPassword123!")
admin = User.find_or_create_by!(email: "admin@auditflow.local") { |u| u.name = "System Administrator"; u.role = "admin"; u.password = password }
auditor = User.find_or_create_by!(email: "auditor@auditflow.local") { |u| u.name = "Alex Auditor"; u.role = "auditor"; u.password = password }
auditor2 = User.find_or_create_by!(email: "auditor2@auditflow.local") { |u| u.name = "Taylor Auditor"; u.role = "auditor"; u.password = password }
auditee = User.find_or_create_by!(email: "auditee@auditflow.local") { |u| u.name = "Morgan Auditee"; u.role = "auditee"; u.password = password }
reviewer = User.find_or_create_by!(email: "reviewer@auditflow.local") { |u| u.name = "Jordan Reviewer"; u.role = "reviewer"; u.password = password }
checklist = Checklist.find_or_create_by!(title: "Internal Controls Readiness", created_by: admin) { |c| c.description = "Sample controls and evidence review" }
["Are policies reviewed and approved?", "Are access rights reviewed periodically?", "Is change management documented?", "Are incidents recorded and tracked?"].each_with_index do |question, i|
  checklist.checklist_items.find_or_create_by!(question: question) { |item| item.position = i + 1 }
end
unless Audit.exists?(title: "Sample Internal Audit")
  audit = Audit.create!(title: "Sample Internal Audit", scope: "Internal controls walkthrough", checklist: checklist, created_by: admin, auditee: auditee, reviewer: reviewer, scheduled_at: 7.days.from_now)
  audit.auditors << auditor << auditor2
end
puts "Seeded demo accounts using password: #{password} (change before production)"
