const { test } = require("node:test");
const assert = require("node:assert/strict");
const { rollFive, validRound } = require("../web/game");
test("reject biased bytes and return five faces", () => {
  const input = [252, 253, 254, 255, 0, 1, 2, 3, 251];
  assert.deepEqual(
    rollFive(() => input.shift()),
    [1, 2, 3, 4, 6],
  );
});
test("every face has equal weight", () => {
  const totals = Array(6).fill(0);
  for (let i = 0; i < 252; i++) totals[rollFive(() => i)[0] - 1]++;
  assert.deepEqual(totals, Array(6).fill(42));
});
test("validate persisted rounds", () => {
  const state = { round: 1, dice: rollFive(), open: false };
  assert.ok(validRound(state));
  for (const dice of [[], null, [0, 1, 2, 3, 4], [1, 1, 1, 1, 7]])
    assert.ok(!validRound({ ...state, dice }));
});
