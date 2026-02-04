# Email Plan — creatives.ke Platform

## Purpose
Transactional & informational emails for onboarding, proposals, payments, approvals, disputes.

## Sender Strategy (MVP)
- From: onboarding@resend.dev (Testing)
- Target: support@creatives.ke
- API: Resend

## Templates & triggers
1. Welcome email (on sign-up)
2. Lead assigned to commissioner (in-app + email)
3. Proposal sent (email with PDF + pay link)
4. Deposit received (receipt + link to project page)
5. Milestone submitted (to client & commissioner)
6. Milestone approved (receipt + next steps)
7. Payment failed (retry instructions)
8. Refund processed (110% refund notification)
9. Dispute opened (admin will review)
10. Monthly statement (commissioners & developers)

## Example: Milestone submitted email
Subject: "Milestone 2 ready for review — [ProjectName]"
Body:
Hi [ClientName],
Milestone 2 ("[MilestoneTitle]") has been submitted by [DeveloperName].
• View demo: [stagingUrl]
• What to check: [list first 3 acceptance criteria]
Click here to review & approve: [projectPageLink]
Thanks,
creatives.ke
