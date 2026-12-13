import { test, expect } from "./fixtures";

test("Crisis Resolve: Divert moves committed stack to Diverted Pool and allocates it to defense", async ({
  loadedPage,
}) => {
  // 1. Select Vallhach and plan Melt Weapon (Cost 2) targeting Wolf
  await loadedPage.getByTestId("select-actor-Vallhach").click();

  const cardNames = loadedPage.getByTestId("name");
  await expect(cardNames).toHaveCount(4);

  await cardNames.filter({ hasText: "Melt Weapon" }).click();
  await cardNames.filter({ hasText: "Overheated" }).click();
  await cardNames.filter({ hasText: "Chain Lightning" }).click();

  await loadedPage.getByTestId("target-option-Wolf").click();
  await loadedPage.getByTestId("staging-commit").click();
  await expect(loadedPage.getByTestId("planned-action-card")).toBeVisible();

  // 2. GM clicks Start Resolution -> enters Divert phase (both Vallhach & Wolf have attacks)
  await loadedPage.getByRole("button", { name: "Start Resolution" }).click();
  await expect(loadedPage.getByTestId("divert-decision-panel")).toBeVisible();
  await expect(loadedPage.getByTestId("finish-divert-btn")).toBeVisible();

  // 3. Vallhach chooses Divert to Defense, then GM clicks Resolve Diverts
  await loadedPage.getByTestId("divert-action-btn").click();
  await expect(loadedPage.getByText("Decision: Divert to Defense")).toBeVisible();

  await loadedPage.getByTestId("finish-divert-btn").click();

  // 4. Phase transitions to Resolution:
  //    - Diverted Pool strip appears with the 3 diverted cards (Melt Weapon + Overheated + Chain Lightning)
  //    - Vallhach's attack in the Game Log is marked "Diverted (Canceled)"
  const divertedStrip = loadedPage.getByTestId("diverted-pool-strip");
  await expect(divertedStrip).toBeVisible();
  await expect(loadedPage.getByTestId("diverted-pool-card")).toHaveCount(3);
  await expect(loadedPage.getByText("Diverted (Canceled)")).toBeVisible();

  // 5. Click Wolf's active challenge in the Game Log to open Defense Resolution
  const wolfChallenge = loadedPage
    .getByTestId("challenge-log-item")
    .filter({ hasText: "By: Wolf" });
  await expect(wolfChallenge).toBeVisible();
  await wolfChallenge.click();

  await expect(loadedPage.getByTestId("defense-from-hand")).toBeVisible();
  await expect(loadedPage.getByText("From Hand & Diverted")).toBeVisible();

  // 6. Stage a card from the Diverted Pool into defense and verify the staged chip appears
  await loadedPage.getByTestId("diverted-pool-card").first().click();
  await expect(loadedPage.getByTestId("defense-staged-hand-card")).toHaveCount(1);

  // 7. Rewind phase transitions back to Planning and revise Vallhach's plan so shared server stays clean
  await loadedPage.getByTestId("undo-phase-btn").click();
  await expect(loadedPage.getByTestId("finish-divert-btn")).toBeVisible();
  await loadedPage.getByTestId("undo-phase-btn").click();
  await expect(loadedPage.getByRole("button", { name: "Start Resolution" })).toBeVisible();
  await loadedPage.getByTestId("revise-action").click();
  await expect(loadedPage.getByTestId("revise-action")).not.toBeVisible();
});
