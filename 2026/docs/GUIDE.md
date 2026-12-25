# Two-venue settlement

Set the direction using the venues’ common a and b addresses. Fund the exact sum of both legs. For native input send that sum as ETH. For tokens approve the router. The caller chooses the split and trusts both venues.

The preview adds independent spot quotes. Reserve changes can invalidate that estimate. Execution records output balance before the first call and checks the combined delta after the second. The local demo uses two independent markets with the common FluidSwap interface.

## Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        DemoAsset first = new DemoAsset();
        DemoAsset last = new DemoAsset();
        Market left = new Market(address(first), address(last), actor);
        Market right = new Market(address(first), address(last), actor);
        SplitRoute route = new SplitRoute();
        IVenue one = IVenue(address(left));
        IVenue two = IVenue(address(right));
        first.faucet(actor, 300 ether);
        last.faucet(actor, 200 ether);
        first.approve(address(left), 100 ether);
        first.approve(address(right), 100 ether);
        last.approve(address(left), 100 ether);
        last.approve(address(right), 100 ether);
        left.join(100 ether, 100 ether, 1);
        right.join(100 ether, 100 ether, 1);
        first.approve(address(route), 100 ether);
        uint256 expected = route.preview(one, two, true, 1 ether, 1 ether);
        route.split(one, two, true, 1 ether, 1 ether, expected, block.timestamp + 1 hours);

~~~

## Contract reference

### `faucet`

Create test balances in base units.

~~~solidity
function faucet(address to, uint256 n) external
~~~

### `join`

Supply both sides at the reserve ratio. The first provider sets the initial price.

~~~solidity
function join(uint256 u, uint256 v, uint256 minimum) external payable nonReentrant returns (uint256 shares)
~~~

### `leave`

Burn shares for a pro rata withdrawal rounded down in both assets.

~~~solidity
function leave(uint256 shares, uint256 minA, uint256 minB) external nonReentrant
~~~

### `quote`

Quote net output for a gross input in base units.

~~~solidity
function quote(bool forward, uint256 n) public view returns (uint256)
~~~

### `trade`

Set exactOut to request n output and cap input at limit. Otherwise limit is minimum output.

~~~solidity
function trade(bool forward, bool exactOut, uint256 n, uint256 limit, address to, uint256 expiry)
        external
        payable
        nonReentrant
        returns (uint256 spent, uint256 received)
~~~

### `preview`

Indicate aggregate output using each venue's current reserves.

~~~solidity
function preview(IVenue one, IVenue two, bool forward, uint256 u, uint256 v) external view returns (uint256)
~~~

### `split`

Pull exact input, execute both legs and send net proceeds to the caller.

~~~solidity
function split(IVenue one, IVenue two, bool forward, uint256 u, uint256 v, uint256 minimum, uint256 expiry)
        external
        payable
        nonReentrant
        returns (uint256 amount)
~~~

## Reproduce verification

Use `forge test --match-contract Boundaries -vvvv` for edge cases and `forge test --match-contract Suite` for the complete workflow, fuzz cases and invariants. Run `forge coverage` and inspect the row for `src/SplitRoute.sol`. The combined total also includes dependency code. A passing invariant only checks the property written in the test over the generated calls.

Local verification used Forge 1.3.5 and Solidity 0.8.30 with the Cancun EVM and 200 optimizer runs. The configuration targets Solidity 0.8.39. Regenerate gas measurements with `forge snapshot` when changing the compiler.

## Continuous integration configuration

The following workflow is provided for review. It is inactive until installed at `.github/workflows/portfolio.yml` in the repository root.

~~~yaml
name: Portfolio checks
on: [push, pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: false
      - uses: foundry-rs/foundry-toolchain@v1
        with:
          version: v1.11.0
      - run: |
          if [ -d 2026 ]; then cd 2026; fi
          make deps check demo
          forge test --gas-report
          forge coverage
~~~
