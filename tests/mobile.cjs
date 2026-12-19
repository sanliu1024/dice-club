const { chromium } = require("playwright-core");
const assert = require("node:assert/strict");
const url =
  process.argv[2] ||
  require("node:url").pathToFileURL(
    require("node:path").resolve("web/index.html"),
  ).href;
(async () => {
  const browser = await chromium.launch({ channel: "chrome", headless: true });
  try {
    const page = await browser.newPage({
      viewport: { width: 390, height: 844 },
      isMobile: true,
      hasTouch: true,
    });
    const errors = [];
    page.on("pageerror", (e) => errors.push(e.message));
    await page.goto(url);
    const visible = () => page.locator(".die").count();
    const faces = () =>
      page
        .locator(".die")
        .evaluateAll((ds) => ds.map((d) => d.childElementCount));
    await page.screenshot({ path: "build/home.png" });
    await page.tap("#action");
    await page.waitForTimeout(900);
    assert.equal(await visible(), 0);
    const client = await page.context().newCDPSession(page);
    const press = (type, x = 100, y = 780) =>
      client.send("Input.dispatchTouchEvent", {
        type,
        touchPoints: type === "touchEnd" ? [] : [{ x, y }],
      });
    await press("touchStart");
    assert.equal(await visible(), 5);
    const first = await faces();
    await page.screenshot({ path: "build/peek.png" });
    await press("touchMove", 100, 500);
    assert.equal(await visible(), 0);
    await press("touchEnd");
    await press("touchStart");
    await press("touchEnd");
    assert.equal(await visible(), 0);
    await press("touchStart");
    await page.evaluate(() => window.dispatchEvent(new Event("blur")));
    assert.equal(await visible(), 0);
    await press("touchEnd");
    await page.reload();
    assert.equal(await visible(), 0);
    await page.tap("#action");
    await page.tap("#cancel");
    assert.equal(await visible(), 0);
    await page.tap("#action");
    await page.tap("#show");
    assert.deepEqual(await faces(), first);
    await page.tap("#action");
    await page.waitForTimeout(900);
    assert.equal(await visible(), 0);
    await page.tap("#settings");
    await page.tap("#done");
    for (const [width, height] of [
      [320, 568],
      [360, 740],
      [430, 932],
    ]) {
      await page.setViewportSize({ width, height });
      assert.ok(
        await page.evaluate(
          () =>
            document.body.scrollHeight <= innerHeight &&
            document.body.scrollWidth <= innerWidth,
        ),
      );
    }
    assert.deepEqual(errors, []);
    console.log("Mobile flows passed");
  } finally {
    await browser.close();
  }
})();
