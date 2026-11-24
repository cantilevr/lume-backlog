---
id: doc-44
title: Approvals
type: other
created_date: '2026-11-24T02:16:00Z'
updated_date: '2026-11-24T02:16:00Z'
---
The outside approvals lume needs: what each unlocks, what it needs first, how it is started and carried
through, and where it stands. When each starts is in the Roadmap's lead times. Researched in November
2026; what no source states is marked unknown.

## Summary

| Approval | Unlocks | Needs the company first | Takes | Status |
|---|---|---|---|---|
| AT software certification | POS | To file; building and self-checking can start before | 30 days, paused while conformity tests run | Not started |
| SAFE | Invoicing 7 | Yes, a company (NIPC), and AT certification first | Unknown | Not started |
| Meta, WhatsApp through Twilio | Reservations 7, campaigns, Delivery 11 | For business verification; the account and a test sender before | Verification: several weeks | Not started |
| TheFork | Reservations 4, CRM 11 | Likely, to sign the licence | Unknown | Not started |
| Reserve with Google | Reservations 12 | For restaurant contracts; the interest form before | 12 to 16 weeks of integration once accepted | Not started |
| Google Business Profile API | CRM 8 | No; needs a Business Profile verified for 60 days and a website | Up to 2 weeks | Not started |
| Apple Developer Program, as an organization | Team 1, Payments 2 (Tap to Pay) | Yes, with a D-U-N-S number | D-U-N-S: up to 7 business days; review unknown | Not started |
| Google Play, as an organization | Team 1 | Yes, with a D-U-N-S number | D-U-N-S: up to 30 days | Not started |
| Stripe Connect and Terminal | Backoffice 5, Payments 2 | To go live; test mode before | Unknown | Not started |
| Uber Eats | Delivery 1 | Likely, to sign the agreements | Unknown | Not started |
| Glovo | Delivery 4 | Unknown | Unknown | Not started |
| Bolt Food | Delivery 10 | Unknown | Unknown | Not started |

Apple accepts a sole trader only as an individual, and SAFE's protocol asks for a company number
(NIPC), so the company has to be a company, not a sole trader. Google Play accounts cannot move from
personal to organization later.

## AT software certification

- **Start:** https://www.gov.pt/servicos/programa-de-faturacao-certificacao; questions through e-balcao
  (Outras Obrigacoes > Certif Softw).
- **Needs:** lume as the software producer, with a NIF and Portal das Financas access; software meeting
  Despacho 8632/2014 (signatures, SAF-T); the producer's public key.
- **Steps:** build to the Despacho; self-check with the AT's validator; file the Modelo 24 with the
  public key; conformity tests if the AT asks; the certificate, listed publicly.
- **Before the company:** building and self-checking. The filing is the company's, since the
  certificate belongs to the producer.

## SAFE

- **Start:** eid@ama.pt; documents, specifications and the protocol template at
  https://github.com/amagovpt/doc-SAFE. The agency is now ARTE.
- **Needs:** a signed protocol with a company number (NIPC); AT certification; app details, including
  the number of customers; free of charge.
- **Steps:** integrate in pre-production; send a signed report against the guidelines, a demo video,
  five documents signed in pre-production and the source code (or an eIDAS auditor's report); ARTE's
  evaluation; the protocol; production credentials, used after 5 days' notice.
- **Before the company:** reading the documents, building against the specifications, asking for
  pre-production access.

## Meta, WhatsApp through Twilio

- **Start:** Twilio's Tech Provider program,
  https://www.twilio.com/docs/whatsapp/tech-provider-program/integration-guide, since lume registers a
  sender for each restaurant.
- **Needs:** a paid Twilio account; a Meta Business Portfolio; Meta business verification, with the
  legal name, address and website matching the company's records.
- **Steps:** business portfolio and verification; a Meta app and the Tech Provider terms; App Review;
  access verification (about 5 business days); a Twilio ticket to connect the app (1 to 2 business
  days); Embedded Signup; a Twilio subaccount and sender per restaurant. Templates are reviewed in
  minutes to 48 hours.
- **Before the company:** the Twilio account, the portfolio, a test sender with limited sending, the
  Meta app, draft templates.

## TheFork

- **Start:** https://docs.thefork.io/; credentials are requested from integrations@thefork.com
  (third-party source). Each restaurant also turns the partner on in its TheFork account.
- **Needs:** unknown; a partner licence, normally signed by a company.
- **Before the company:** reading the documents, building against the POS API.

## Reserve with Google

- **Start:** the interest form linked from
  https://developers.google.com/actions-center/verticals/dining/guides/end-to-end-integration/overview.
- **Needs:** acceptance as an Actions Center partner, which meeting the requirements does not
  guarantee; a contract with every restaurant in the feed; restaurants matching Google Maps; 30 days of
  availability, online cancellation, real-time availability, answers under a second.
- **Steps:** the form; eligibility; the Partner Portal; sandbox; integration; launch.
- **Before the company:** the interest form, building to the specification.

## Google Business Profile API

- **Start:** https://developers.google.com/my-business/content/prereqs, then the contact form's
  "Application for Basic API Access".
- **Needs:** a Google Cloud project; a Business Profile verified and active for 60 days or more, lume's
  or a pilot restaurant's; a website for that business; applying from an owner or manager address.
- **Steps:** the project; the form; approval shows as a quota of 300 queries a minute; the APIs turned
  on.
- **Before the company:** all of it, through a pilot restaurant's profile.

## Apple Developer Program, as an organization

- **Start:** https://developer.apple.com/programs/enroll/.
- **Needs:** a company able to sign contracts; a D-U-N-S number (free, from D&B); a company email
  address and website; 99 USD a year.
- **Steps:** D-U-N-S; enrolment; Apple's verification; the agreement and payment. Tap to Pay on iPhone
  is requested at https://developer.apple.com/contact/request/tap-to-pay-on-iphone/ as the account
  holder: a development entitlement, then a distribution one after testing, with a "How to Tap" screen.
- **Before the company:** building with a free Apple account.

## Google Play, as an organization

- **Start:** https://support.google.com/googleplay/android-developer/answer/13628312.
- **Needs:** a D-U-N-S number; a payments profile whose name and address match D&B's; a website,
  verified; 25 USD once.
- **Before the company:** nothing worth doing; a personal account cannot become an organization.

## Stripe Connect and Terminal

- **Start:** https://docs.stripe.com/connect/end-to-end-marketplace.
- **Needs:** activation with the business's details; the platform profile; each restaurant's connected
  account verified (companies and sole traders both supported in Portugal).
- **Readers in Portugal:** BBPOS WisePOS E, Stripe Reader S700 and S710, BBPOS WisePad 3, Tap to Pay on
  iPhone and Android, among others.
- **Before the company:** the whole of test mode, with a simulated reader.

## Uber Eats

- **Start:** https://developer.uber.com/docs/eats/guides/getting-started.
- **Needs:** an NDA and an API licence agreement; approval from an Uber Eats partner manager.
- **Steps:** sandbox; the agreements; building; a verification session; production credentials; one
  pilot store, with a week's notice; 3 days at a 98% order success rate before more stores.
- **Before the company:** the sandbox and building.

## Glovo

- **Start:** https://qcommerce.developer.glovoapp.com/api-specifications; API keys through an account
  manager or the Partner Portal.
- **Needs:** unknown for restaurants; the published material covers retail and groceries.
- **Before the company:** reading the specification, asking Glovo.

## Bolt Food

- **Start:** unknown; https://developer.bolt.eu/food/main/ is closed to non-partners.
- **Before the company:** asking Bolt's partnerships team.
