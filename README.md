# Insurance Risk Engineering

A decentralized loss control platform for risk engineering firms conducting property surveys and safety assessments.

Engineers conduct on-site property surveys that capture risk levels and location data. Each survey generates safety recommendations categorized by priority (high/medium/low) with tracked implementation status. Training programs link directly to surveys - firms schedule safety training for property staff, track participant counts, and mark completion status.

Follow-up inspections verify compliance with recommendations. Inspectors record compliance status and detailed notes, creating an audit trail from initial survey through remediation. Status transitions flow naturally: recommendations start as "open", move to "in-progress" during implementation, then "completed" once verified.

The contract maintains separate data structures for surveys, recommendations, training sessions, and follow-ups. This separation allows independent querying of each workflow component while preserving relationships through survey IDs. Risk engineers get complete visibility into their loss control programs without relying on disconnected spreadsheets or manual tracking systems.
