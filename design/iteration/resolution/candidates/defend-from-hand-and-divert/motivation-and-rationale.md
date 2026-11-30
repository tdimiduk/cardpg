# Motivation & Structural Rationale: Defend from Hand + Divert

This document records the background motivation and structural rationale for reopening **Defend-from-Hand + Divert** as an active resolution candidate. For the active design specification, constraints, and open exploration tracks, see [README.md](README.md).

---

## 1. The Double-Hit Problem in Pure Flip-from-Deck

In real swordplay, boffer sparring, and high-stakes close combat, a ~2-second phrase of action rarely resolves as two combatants ignoring each other's blades and trading clean, uncontested blows ("double-hits"). Instead, combatants constantly balance offense against self-preservation: warding while striking, diverting a committed attack to parry an incoming threat, or parrying and riposting in tempo.

Under pure flip-from-deck defense, committing to an `Attack` carries **zero defensive cost**—your deck flips identically whether you threw an all-out cleave or held back cautiously. Because attacking is defensively free, both sides attack every round, making mutual double-hits the default outcome unless a player happens to hold a specialized `Defend` or hybrid card.

---

## 2. Why Partial Fixes Fail (The Attack-Only Defense Paradox)

Before reopening general Defend-from-Hand, we evaluated two lighter-weight ways to curb double-hits while keeping pure flip-from-deck intact. Both hit a structural paradox:

1. **Divert-to-Defend Without General Defend-from-Hand:**
   - If diverting a committed `Attack` lets you redirect those cards into defense, _but_ taking a cautious `Pass` leaves you unable to defend from hand (unless holding a dedicated `Defend` card), then **declaring a bluff Attack becomes strictly safer than Passing defensively**.
   - Players end up in an artificial guessing game—trying to predict which round a big-hand enemy will strike so they can declare an attack just to unlock defensive hand use, while cautious passing leaves them exposed.
2. **Direct Clash (Opposing Attacks Interfere):**
   - If the higher-Strength attack completely beats the lower-Strength attack aside, throwing a smaller attack into a larger one becomes a brutal guessing-game blowout (cards spent for zero effect while still taking full damage).
   - If the lower-Strength attack instead subtracts from or softens the higher-Strength attack, the **Attack-Only Defense Paradox** returns immediately: declaring an attack becomes the only way to spend hand cards to soften an incoming blow.

**Structural Conclusion:** Any system where diverting an attack meaningfully improves your defense must sit on top of a baseline where **cards in hand can already be used to defend relatively freely**.

---

## 3. Secondary Convergence: General Actions vs. Combat Defense

In current canon rules, General Actions allow sliding cards from a committed Vigilance hand into the flipped stack (still counting as 1 `Impact`), whereas Combat Defense does not allow using arbitrary hand cards. Reopening Defend-from-Hand creates an opportunity to unify how cards in hand interact with threats across Combat and General Actions.
