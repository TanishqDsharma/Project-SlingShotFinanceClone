# Local walkthrough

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

## Interface notes

@notice The same adapter interface handles native ETH and ERC-20 markets from both FluidSwap builds. The caller chooses two venues and the amount sent to each. Settlement uses the measured output balance change.
@notice Local demonstration asset. Anyone can mint, so never use it as live collateral.
contract DemoAsset is ERC20 {
@notice Create test balances in base units.

- function faucet(address to, uint256 n) external {
@notice A constant product market. Address zero denotes native ETH, only as asset A.
contract Market is ERC20Permit, ReentrancyGuard {

- function _sync(uint256 u, uint256 v) private {

- function _pull(address asset, uint256 n) private {

- function _take(address asset, uint256 n) private {

- function _pay(address asset, address to, uint256 n) private {
@notice Supply both sides at the reserve ratio. The first provider sets the initial price.

- function join(uint256 u, uint256 v, uint256 minimum) external payable nonReentrant returns (uint256 shares) {
@notice Burn shares for a pro rata withdrawal rounded down in both assets.

- function leave(uint256 shares, uint256 minA, uint256 minB) external nonReentrant {
@notice Quote net output for a gross input in base units.

- function quote(bool forward, uint256 n) public view returns (uint256) {
@notice Set exactOut to request n output and cap input at limit. Otherwise limit is minimum output.

- function trade(bool forward, bool exactOut, uint256 n, uint256 limit, address to, uint256 expiry)

- function a() external view returns (address);

- function b() external view returns (address);

- function quote(bool forward, uint256 amount) external view returns (uint256);

- function trade(bool forward, bool exactOut, uint256 amount, uint256 limit, address to, uint256 expiry)
@notice Settle two identical asset pairs. Both legs must have positive size.
contract SplitRoute is ReentrancyGuard {
@notice Indicate aggregate output using each venue's current reserves.

- function preview(IVenue one, IVenue two, bool forward, uint256 u, uint256 v) external view returns (uint256) {

- function _balance(address asset) internal view returns (uint256) {

- function _leg(IVenue market, bool forward, address input, uint256 n, uint256 expiry) private {
@notice Pull exact input, execute both legs and send net proceeds to the caller.

- function split(IVenue one, IVenue two, bool forward, uint256 u, uint256 v, uint256 minimum, uint256 expiry)

## Reproduce measurements

Run forge snapshot to refresh .gas-snapshot. Compare numbers only with the same compiler, optimizer and test inputs. Use forge test -vvvv for per-call event and balance traces.
