import { test, expect } from "@playwright/test";

test("role selection and switching workflow", async ({ page }) => {
  page.on("console", (msg) => console.log(`[E2E Browser Console] [${msg.type()}] ${msg.text()}`));
  page.on("pageerror", (err) => console.error(`[E2E Browser Error] ${err.message}`));

  // 1. Navigate to the app with clear session storage
  await page.goto("/");

  // 2. Verify setup overlay is visible on startup
  const setupOverlay = page.getByTestId("setup-overlay");
  await expect(setupOverlay).toBeVisible();

  // 3. Click "Game Master" role card to enter immediately
  const gmCard = page.getByText("Game Master");
  await gmCard.click();

  // 4. Verify setup overlay disappears and main app loads
  await expect(setupOverlay).not.toBeVisible();
  const appContainer = page.getByTestId("app-container");
  await expect(appContainer).toBeVisible();

  // 5. Verify role is shown in the sidebar header
  await expect(page.getByText("Game Master")).toBeVisible();

  // 6. Reload and verify tab-scoped sessionStorage preserves the role
  await page.reload();
  await expect(appContainer).toBeVisible();
  await expect(page.getByText("Game Master")).toBeVisible();

  // 7. Click "Switch Role"
  const switchBtn = page.getByRole("button", { name: "Switch Role" });
  await expect(switchBtn).toBeVisible();
  await switchBtn.click();

  // 8. Verify we are returned to the setup overlay
  await expect(setupOverlay).toBeVisible();
});
