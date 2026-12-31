# Cashier Simulator roadmap

An arcade game about getting faster at a real skill. Open the register, recognize the target, tap out change and keep moving. A sale should feel satisfying even without unlocks. Preserve muscle memory with stable slot positions, recognizable currency, tactile feedback and a readable display.

## Playable today

The [main menu](docs/menu.png) opens all three modes in one tap. Sound and Quick Play best score last for the session. [Perfect sales](docs/perfect.png) light a five-segment streak meter and trigger short metallic pings. The fifth and tenth perfect sales have a special sound. Rewards never block input.

Practice has five untimed sales, manual handover and optional count-up hints. Shift has ten customers, finite stock, minimum-piece scoring and extra quarters on eligible sales three and seven. The closing summary shows cash and retries. The remaining sections describe tuning and follow-up work.

## 1. Quick Play · first playable version

The home screen is the register. The first tap starts 60 seconds. Match the change due to advance automatically. No customer dialogue, confirmation, remaining balance or interstitial screens. The drawer is unlimited. A tray count marks chosen pieces. Undo and Clear let players recover quickly.

| Completed sales | Next target |
| --- | --- |
| 0–2 | Quarter increments below $20 |
| 3–5 | Nickel increments below $50 |
| 6–9 | Any cent below $100 |
| 10+ | Any cent below $200 |

Every exact payout adds two seconds and earns 100 base points. Using the fewest pieces without going over earns 150 instead. Five consecutive perfect sales double points and ten triple them. Going over breaks the streak. A correction before overshooting is free. These are starting values for playtesting.

**Next playtest** · Compare phone and browser runs. Can players read the next amount during a reward, find the dime without hesitation, and correct a slip without losing their rhythm? Check small screens and rapid repeated taps. Tune the time bonus against experienced players' average sale times. Try local personal bests, subtle milestone effects, keyboard controls and optional haptics before adding more mechanics.

## 2. Practice · first playable version

[Earlier register study](docs/register.html) explores manual submission for training.

- Offer untimed sets of five customers. Let players retry a mistake and review the first attempt separately. Keep the existing timed rules as an optional speed challenge.

**Ready to move on when** a player can see the full drawer and controls on a 360 × 640 logical-pixel phone at default text size, correct a tap with one hand, and finish five sales without time pressure. Test larger text with scrolling, tablet and desktop widths, sound off, and Android and web asset loading.

### Teach counting up

Use realistic payments. Start with whole-dollar sales, then quarters, then arbitrary cents. Vary tender among $1, $5, $10, $20, $50 and $100 as appropriate. Include exact payment and allow handing back zero. Use integer cents throughout.

**Example** · A $13.63 sale paid with $20 needs $6.37. On request, show one step at a time.

| Give back | Running total |
| --- | --- |
| 2 pennies | $13.65 |
| 1 dime | $13.75 |
| 1 quarter | $14.00 |
| 1 dollar | $15.00 |
| 1 five | $20.00 |

Accept any exact combination in any order. Offer a replay after a mistake. Track first-try accuracy and hints used separately so players can see when they're ready for less help.

## 3. Customer drills · planned

| Mode | Visible before handover | New task |
| --- | --- | --- |
| Easy | Total, paid, change due, tray total | Recognize and select money |
| Standard | Total, paid, tray total | Calculate change independently |
| Challenge | Total, customer's cash, staged pieces | Count the payment, confirm it, then make change |

In Standard and Challenge, hide the remaining amount and avoid answer cues such as a button turning green at the correct sum. Reveal the arithmetic after submission.

Introduce scripted interactions before mixing them randomly. For a $14.25 sale, a customer hands over $20, then offers another quarter. The correct change goes from $5.75 to $6.00. Show the quarter arriving on the customer side, pause any clock, and require acknowledgement. Keep staged cash editable. Never change a completed sale. Include underpayment as a separate exercise with a request for the balance.

**Ready to move on when** tests cover exact payment, underpayment, an extra coin with cash already staged, undo after a payment change, and a double tap on Hand over.

## 4. Shift Mode · first playable version

Start with ten customers and a finite opening drawer. Keep the customer's payment separate until the handover succeeds. Then add the tender and subtract the returned pieces exactly once. Undo, retries and abandoned transactions must leave the committed drawer unchanged.

For each sale, compute the best payout from the actual available counts. Use bounded dynamic programming in cents. Rank exact payouts by fewest pieces, then by how well they preserve low-stock denominations. Accept ties. Recompute after tender changes. If no payout exists, offer a change request without penalizing the player.

**Why inventory matters** · For 30¢ with one quarter, three dimes, zero nickels and four pennies, taking the quarter first leaves an impossible 5¢. Three dimes is the best payout. Include this as a regression test.

Keep rewards separate. Every correct payout earns credit. Award an efficiency star for the minimum piece count and recognize good stock management at shift end. Never penalize a player for an unseen future sale. Explain a missed star with an available alternative, such as “One five would have saved four pieces and kept five singles in the drawer.”

End with a receipt showing first-try accuracy, efficient payouts, hints, and restocks. Reconcile closing cash against opening cash plus completed sales. Offer a retry of the same customer sequence for a fair comparison.

## 5. Progression · after the core game feels good

Award ranks from Trainee through Shift Supervisor to Register Legend for demonstrated mastery. Unlock cosmetic register finishes and optional supermarket, coffee shop and airport challenges. Keep Quick Play immediately accessible. Defer a career story and additional currencies until the core loop earns repeat play.

## Platform and artwork review

Compare the current stylized bills with more realistic training art in a labels-off test. Check whether players can identify each denomination at phone size, especially the dime and nickel. Keep slot positions stable in normal play. Shuffle only in a dedicated recognition drill. Validate on iOS with a Mac and Xcode once the Android and web interaction is settled.
