# Build 01 - Toolchain, repository and Ochre design foundation

You are working on the Ochre Project Services contract administration and project controls web application. First read `REPLIT_CONTEXT.md`, `docs/PRODUCT_BASELINE.md`, and the accepted Stage 1D UX notes in this pack.

## Task
Create the application foundation only. Use Next.js App Router, React, TypeScript strict mode, Tailwind CSS and a minimal component system. Use the current supported stable versions at project creation; pin exact dependencies in the lockfile. Use Node.js LTS supported by the Replit image (prefer Node 26 LTS where available; otherwise Node 24 LTS).

Create the Ochre visual tokens and reusable components: `ProjectShell`, `SummaryCard`, `StatusPill`, `AmountDisplay`, `DateDisplay`, `ActionCard`, `TimelineEvent`, `RegisterTable`, `EmptyState`, `ConfirmActionDialog`, and `FileAttachmentList`. Palette: Yellow Ochre #C47000, Rust Brown #934916, Burnt Sienna #913832, Charcoal #333333, warm white canvas and white cards. Preserve the approved Stage 1D v1.2 layout hierarchy. Use safe licensed-font fallbacks (Arial / system sans-serif); do not fetch or redistribute unlicensed brand fonts.

## Required routes (static shell / mock data only)
`/login`, `/projects`, `/actions`, `/team`, `/projects/[projectId]/overview`, `/projects/[projectId]/contract`, `/projects/[projectId]/variations`, `/projects/[projectId]/eots`, `/projects/[projectId]/claims`, `/projects/[projectId]/budget`, `/projects/[projectId]/timeline`, `/projects/[projectId]/documents`. Keep project name, number and client visible in project shell.

## Guardrails
Do not create business database tables or real authentication yet. Do not add builder, procurement, site diary, safety, defects, subcontractor or field-management functionality. Do not invent final branding assets. Do not use real client data.

## Before coding
Return a short plan, file list, dependencies and acceptance tests. Then implement.

## Acceptance
Responsive desktop-first layout; mobile Project Pulse; Ochre palette consistently applied; all routes render with synthetic mock data; no dense spreadsheet-style overview; lint, typecheck and production build pass. Report exact tests and any unresolved items.
