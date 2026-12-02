# Build 03 - Practice projects, project records and contract setup

Build on accepted Build 01 and Build 02. Read the Stage 1A, 1C and Stage 1D v1.2 sections on projects, parties, contracts, documents, work calendars and contract setup.

## Task
Implement Projects workspace, create/edit project, project member access, project parties and a single primary head contract per project. Add contract type AS4000 or AS2124, edition, parties, date particulars, original Contract Sum source amount / tax basis / normalised ex-GST / GST, original PC date, Site Possession and contract status. Original confirmed Contract Sum and original PC date are immutable; correction is an audited separate operation.

Implement document upload for the executed contract PDF to private Supabase Storage, original checksum/metadata record, safe file validation and secure short-lived retrieval. Initially create an extraction adapter interface and a local mock provider. Display extracted candidate fields with page/evidence/confidence fields and a manual confirm/correct/reject step. No AI result can update confirmed contract fields without user action. Do not select a real AI vendor or send any real client documents externally in this build.

Implement project work calendar versions and exceptions, but contractual date rules cannot use an unconfirmed calendar. Calendar version used in a due-date snapshot is immutable.

## Acceptance
Can create project and contract; can upload and securely view PDF; extracted fields remain candidates until confirmation; confirmed data includes user and timestamp; original values cannot be edited directly; cross-project document access denied; all data synthetic.
