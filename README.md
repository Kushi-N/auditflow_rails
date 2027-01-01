# AuditFlow AI · Rails/PostgreSQL audit management source code

This is a **portfolio-ready MVP source project**, not certified enterprise audit software. It includes:

- User login (hashed passwords), admin, auditor, auditee, reviewer permissions
- User provisioning by the admin
- Checklist library, question ordering, response entry and evidence uploads
- Scheduling with **one or many auditors**, dedicated auditee and reviewer
- Rescheduling with mandatory reason and dated audit history
- Finding creation, severity, resolution with evidence, verification/reopening
- Reviewer approval or change request, and workflow status controls
- PDF audit report containing questions, answers, findings and corrective actions
- Optional AI finding suggestions and summarization requiring human review

## Requirements

- Ruby **3.3+**, Bundler, Rails 8.1 gems, PostgreSQL installed and running
- Docker is optional. Uses `pg` PostgreSQL adapter, `bcrypt`, `prawn`, `propshaft`.

## Development setup

```sh
bundle install
export DATABASE_URL=postgres://postgres:postgres@localhost:5432/auditflow_development
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Open http://localhost:3000/login. Seed demo accounts:

| Role | Email |
| --- | --- |
| Admin | admin@auditflow.local |
| Auditor | auditor@auditflow.local |
| Auditor 2 | auditor2@auditflow.local |
| Auditee | auditee@auditflow.local |
| Reviewer | reviewer@auditflow.local |

Default **local demo only** password: `DemoPassword123!`. Override using `SEED_PASSWORD` before seeding. **Never deploy with the demo credentials.** `DATABASE_URL` can be omitted when your local PostgreSQL user has permission to create the named database.

AI features are disabled until you set `OPENAI_API_KEY`, optionally `OPENAI_MODEL`. When enabled, finding text and audit finding descriptions (not uploaded files) are sent to the configured API. Review data handling and obtain permission before enabling on real audits. The AI suggestion is displayed, never automatically applied.

```sh
export OPENAI_API_KEY=your_api_key
export OPENAI_MODEL=gpt-4o-mini
```

### Try suggestions without API credits

For local development, set `AI_ASSISTANT_MOCK=true` in `.env`. The app returns a clearly labeled mock suggestion and does not send a request to OpenAI. This option only works in the development environment; it is ignored elsewhere.

```sh
AI_ASSISTANT_MOCK=true
```

Restart the Rails server after changing `.env`, then click **Open AI suggestions**. Remove the setting or change it to `false` to use the real API again. Mock output is for testing the interface only and is not an AI-generated recommendation.

## Suggested workflow

1. Admin signs in and creates role-based user accounts.
2. Auditor/admin creates checklist and questions.
3. Auditor/admin schedules audit, selects auditee, reviewer, **multiple assigned auditors**.
4. Assigned auditors answer questions, upload evidence, raise findings.
5. Auditee adds corrective action and supporting documents.
6. Auditor verifies resolution or reopens the finding.
7. Assigned auditors submit all answered questions for review.
8. Reviewer requests changes or approves (approval blocked if any finding is open).
9. Authorized participants download PDF; authorized auditors/reviewer may request AI draft recommendations.

## Production gaps / safeguards

This code is an MVP and **not production audited or runtime verified in this environment**. Before handling sensitive audit records: add tenant isolation, audit-event history/immutable evidence logs, API rate limits, validated upload MIME types and file-size limits, malware scanning, private file download authorization, pagination, robust background jobs, SSO/MFA, password recovery, notification delivery, database backups, locked-down storage, retention controls, monitoring, and thorough security/integration tests. Do not expose the default development setup or seed identity/passwords to the public internet.

**Known limitation:** Rails default Active Storage blob routes are used for evidence. Their signed URLs are bearer links, not full role-level authorization. Replace with an authenticated controller before hosting confidential documents.

## References

- Rails Guides: https://guides.rubyonrails.org/
- Active Storage: https://guides.rubyonrails.org/active_storage_overview.html
# Ai_auditflow
# auditflow_rails
# auditflow_rails
