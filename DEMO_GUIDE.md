# AgriTwin AI — 6–8 minute official demonstration

## Opening (30 seconds)

“Farmers often need separate contacts for crop planning, inputs, equipment, crop health and selling. AgriTwin AI proposes a single digital farm record that connects these decisions to measurable economic outcomes. This is a working local prototype using fictional data, intended to show what we will validate in an Andhra Pradesh pilot.”

## Live journey

1. **Onboarding and Farm Twin** (45 sec)
   - Open the app, select English or Telugu, and choose **Explore sample farm**. Alternatively use the mock login with a fictional number and 123456.
   - Open the farm card or Farm tab. Show the sample plot, soil, water and crop.
   - Explain that all services append activity to the same twin.

2. **Decide: crop planner** (45 sec)
   - Home → Plan. Select Paddy; show sample cost, assumed yield, price and low/high estimates.
   - Move the price/yield sliders briefly. Save the plan. (Return both sliders to zero first for the default scenario.)
   - Explain that agronomic rules, local model training and data validation are still required.

3. **Access: input verification, ordering and rental** (90 sec)
   - Home → Verify inputs → Run simulated label scan. Try “mismatched / expired” and “matching” examples. Say: “Label matching cannot prove product authenticity.”
   - Market → Input marketplace → order Greenfield Inputs at ₹2,400, confirm simulated COD. Advance the order through Accepted, Packed, Out for delivery, Delivered. The cost posts only on delivery.
   - Market → Machinery rental → select cluster booking → request → advance through acceptance and completion. Show the ₹700 sample saving vs individual rental for two acres; ₹2,000 posts as rental expense.

4. **Monitor: advisory and responsible AI** (60 sec)
   - Farm → Crop advisory → mark a sample task done.
   - Farm → Health & radar → Run sample crop health check. Scripted 58% confidence routes to the review queue without a diagnosis. Open expert workflow and record the sample expert review.
   - Return to the crop health screen to show the review status. The field-monitoring screen illustrates the potential satellite, drone and sensor layer. All readings are simulated.

5. **Sell: harvest and residue** (75 sec)
   - Market → AgriSell. Use default 42 quintals and select the Riverbank Produce Buyer: ₹2,380/q, ₹1,800 deductions. Accept sample offer. Advance pickup and record payment.
   - Market → Waste-to-Wealth. Default 1.8 tonnes at ₹2,200/t, collection cost ₹650/t. Match buyer, advance collection and payment. Show ₹2,790 net residue recovery.
   - Explain that buyer prices, collection and payments are samples, not live trade.

6. **Measure: season economics** (60 sec)
   - Profit tab: view the calculated ledger below, income and expenses, plus the Farm Passport preview.
   - Close the season if all open transactions are complete. Start a new one only after showing the final ledger; prior crop and net result remain available in next season's planner.
   - Explain that this is the project's important differentiator: measure the actual recorded outcome and carry that learning forward.

7. **Support and pilot plan** (45 sec)
   - More → AgriShield: demonstrate consent and a fictional coordinator check-in. More → coordinator: mark a sample follow-up completed.
   - More → Admin: show sample metrics, complaint resolution and fictional partner verification.
   - More → About this prototype: clarify what is simulated and our proposed pilot.

## Expected calculations (default paddy walkthrough)

These numbers are not projections, market evidence, or results from a real farmer. They are a deterministic demonstration using the default farm.

| Ledger line | Income | Expense |
|---|---:|---:|
| Initial fictional land preparation, seed, labour/irrigation | — | ₹32,200 |
| Completed input order | — | ₹2,400 |
| Clustered equipment job | — | ₹2,000 |
| Harvest gross: 42 q × ₹2,380 | ₹99,960 | — |
| Harvest pickup and deductions | — | ₹1,800 |
| Residue gross: 1.8 t × ₹2,200 | ₹3,960 | — |
| Residue collection cost: 1.8 t × ₹650 | — | ₹1,170 |
| **Total** | **₹1,03,920** | **₹39,570** |
| **Net recorded outcome** | **₹64,350** | |
| **Net residue recovery included** | **₹2,790** | |

The prototype is not intended to estimate realistic farm profit. The example is solely for showing how separate transactions are linked.

## Blueprint coverage and limitations

| Module | Prototype |
|---|---|
| M1 Onboarding + consent | Mock OTP, local fictional profile, language selection, revocable sample consent toggles, delete/reset. No actual SMS/KYC. |
| M2 Digital Farm Twin | Editable single sample plot, illustrated boundary, estimated soil/water, timeline and shared ledger. No actual GPS or multiple-plot sync. |
| M3 Planner + simulator | Three sample crops with yield/price sliders and low/expected/high arithmetic. No agronomy model or validated suitability. |
| M4 Stage advisory | Sample task checklist and task status; no real dynamic scheduling or notifications. |
| M5 Health + Outbreak Radar | Scripted uncertain scan and expert review; no real model, image capture, geographic outbreak detection. |
| M6 Compare & verify | Three label-check scenarios and fictional dealer prices; no OCR, real licence or batch database. |
| M7 AgriDirect | Sample order confirmation, status progression, group-buy join and ledger expense. No real delivery, payment or inventory service. |
| M8 Equipment | Sample request, grouped-rate calculation, acceptance, completion and ledger posting. No actual date scheduling/availability or drone service. |
| M9 AgriSell | Quantity slider, two net buyer offer comparisons, pickup/weigh/payment progress and ledger. No actual listings/market data. |
| M10 Waste-to-Wealth | Post-harvest sample residue matching, pickup, costs, payment, net result. No actual buyer matching. |
| M11 Profit + Passport + Loss Evidence | Calculated ledger, manual entries, season closing, next-season carryover, clipboard preview, loss placeholder. No genuine GPS/image evidence, share grants or PDF certificate. |
| M12 AgriShield | Sample consented check-in and coordinator follow-up; scheme/insurance concept navigation. No actual confidential referral service, automated stress detection or eligibility. |
| M13 Trust & complaints | Completed sample order rating, complaint and admin resolution. No verified score or seller identity. |
| M14 Voice/chat | Local preset text replies referencing twin data; limited English/Telugu responses, no real LLM, RAG, voice, WhatsApp or IVR. |
| M15 Partner/admin/expert | Interactive role previews with sample order, booking, sales, review and dispute actions. No secure authenticated portal or production audit system. |

## Suggested request to officials

“We are seeking guidance and support to establish the company and validate the concept through a limited field pilot. Our next requirement is access to a farmer organisation, local experts and permitted partner data so we can test usefulness, accuracy and safety before commercial deployment.”

Do not claim company registration, approval, patent status, pilot partners, AI accuracy, market share, licence verification, adoption or field results unless independently documented. The source research paper itself describes a pre-pilot hypothesis, not a completed field study.
