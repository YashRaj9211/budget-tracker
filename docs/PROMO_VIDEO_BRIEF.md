# Dekh Kar promo video: feature brief

For the agent making the video. Features were checked against the code on 2026-12-31, not by running the app.

## The product

- **Name:** Dekh Kar. Use it in every caption, voiceover and end card. The code now says Dekh Kar too, but the live site may still say **divvit** until it is redeployed. Record from a build of the current code and keep "divvit" out of every shot.
- **One line:** Track what you spend. Split what you share.
- **For:** people in India managing day-to-day money with friends and flatmates. Currency is ₹.
- **Address:** dekhkar.prjly.org
- **Platforms:** web app you can install on Android and iPhone.

## Must show (in this order)

| # | Feature | What to show on screen | Caption idea |
|---|---------|------------------------|--------------|
| 1 | Daily allowance | Set a budget for 30 days. The "Today's allowance" card appears with days left and a progress bar. | Know what you can spend today |
| 2 | Fast entry | Type `120+80` in the amount box. It adds up. Enter "Chai tapri" or "Auto fare". | Add it in seconds |
| 3 | Voice entry | Hold the + button and say "chai 20, auto 120, lunch 240" in Hinglish. Several entries appear. | Just say it |
| 4 | Split a bill | Dinner ₹1,200 with Meera and Kabir. | Who joined you? |
| 5 | Four ways to split | Quick flip: Equally, Amounts, Percent, Shares. | Split it your way |
| 6 | Groups | "Goa Trip" and "Roommates" with their cover art. | One place per group |
| 7 | Simplify debts and settle up | Several payments collapse into fewer, then "Settled up". | Fewer payments |
| 8 | Analytics | Spent, income, saved, category chart, and the "What stands out" line. | See where it went |

## Show if there is time

- The clay mascot's mood changes with spending: happy, watchful, worried.
- Works offline. Changes sync when the connection returns.
- Live updates: a friend adds a split and it appears on your screen.
- Push notifications for friend requests, new splits and settlements.
- Friends: add by email or username.
- Light and dark themes.
- Excel export and import.

## Do not show or claim

- **Finance hub** (salary, savings, cashflow, payment methods). It is switched off in the app.
- **Sending money.** "Settle up" only records a payment. No UPI or bank transfer.
- **Bank or SMS auto-import, receipt scanning.** Neither was found in the code, apart from a README line about voice receipt parsing.
- **A Play Store or App Store listing.** None was found.
- **Voice, notifications and Excel on the Flutter app.** Show these on the web app only.
- **The AI-assistant (MCP) connector.** It is a developer feature, not part of this video.
- Made-up user counts, ratings, testimonials or savings figures.

## Suggested cut (about 45 seconds, vertical 9:16)

| Time | Scene |
|------|-------|
| 0–4 s | Hook: "Month end. Where did the money go?" Mascot looks worried. |
| 4–12 s | Daily allowance card |
| 12–20 s | Type an expense, then add three by voice |
| 20–32 s | Dinner split, then group and settle up |
| 32–39 s | Analytics |
| 39–45 s | Logo, "Track what you spend. Split what you share", web address |

## Look and assets

- Real app screens with animated UI, big short captions, one idea per scene.
- Characters: You (charcoal `#2F302D`), Meera (green `#5DB562`), Kabir (lavender `#AFA0F8`), Zoya (cream).
- Theme colours and font: `web/src/index.css`.
- Mascot: `web/public/dekhkar-mascot.js`, loading animation: `web/public/dekhkar-loader.js`.
- Clay illustrations: `web/public/illustrations/`.
- Logo pack and mascot faces: `temp_assets/dekhkar-logo-pack/`.

## Rules for recording

- Use a local or test account with invented names and amounts. No real people's emails, phone numbers or spending.
- Check each feature works before recording it. Drop any that does not.
