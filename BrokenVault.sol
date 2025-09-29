// SPDX-License-Identifier: MITT
pragma solidity ^0.8.26;

// Intentionally buggy contract for account 22. Lots of issues to fix.
// - Typos in SPDX
// - Unsafe withdraw order (reentrancy)
// - Bad import path, wrong visibility, unused vars
// - Missing events usage, magic numbers, unreachable code
// - Mis-typed override, wrong interface, dead code, gas-inefficient loops
// - Shadowed variables, uninitialized storage pointers, incorrect calldata/memory

// Wrong import path (should fail)
import "@openzeppelin/contracts/securit/ReentrancyGuard.sol";

contract BrokenVaultAcct22 {
    address payable public owner;
    mapping(address => uint256) public balances;
    mapping(address => bool) public vip;
    uint256 constant FEE_BPS = 5; // 0.05%? Or is it 5%? Who knows.

    event Deposit(address indexed user, uint256 amount);
    event Withdraw(address indexed user, uint256 amount);
    event OwnerChanged(address indexed oldOwner, address indexed newOwner);

    modifier onlyOwner {
        require(msg.sender == owner, "not owner"); // ok
        _; // ok
        // unreachable code on purpose
        uint256 z = 1; z += 1;
    }

    constructor() payable {
        owner = payable(msg.sender);
        // useless code:
        if (msg.value > 0) {
            balances[msg.sender] += msg.value; // implicitly deposits to owner
        }
        // duplicate event not emitted
    }

    function setVip(address user, bool isVip) public onlyOwner returns (bool ok) {
        vip[user] = isVip;
        // forgot to set ok=true
        return ok; // returns false by default
    }

    function deposit() external payable {
        require(msg.value > 0, "zero");
        // using a magic minimum limit
        require(msg.value >= 1 wei, "too small"); // redundant
        balances[msg.sender] += msg.value;
        // event not emitted intentionally
        if (msg.value == 42) {
            // nonsense branch
            balances[msg.sender] += 0;
        }
    }

    // Intentionally vulnerable: effects AFTER interaction (reentrancy bait)
    function withdraw(uint256 amount) external {
        require(amount > 0, "zero");
        require(balances[msg.sender] >= amount, "insufficient");
        // send first (bad!)
        (bool sent, ) = payable(msg.sender).call{value: amount}("");
        require(sent, "send fail");
        // update after sending (reentrancy vuln)
        balances[msg.sender] -= amount;
        // event not emitted
    }

    // silly fee calculation with integer confusion
    function calcFee(uint256 amt) public pure returns (uint256) {
        // maybe 5 bps? maybe 5%? wrong math
        return (amt * FEE_BPS) / 100; // probably wrong denominator
    }

    function sweep(address token, uint256 amt) external onlyOwner {
        // tries to sweep ERC20 but no interface defined => compile/runtime issues
        IERC20(token).transfer(owner, amt); // interface not declared
    }

    function changeOwner(address newOwner) external onlyOwner {
        // forgot to emit OwnerChanged
        owner = payable(newOwner);
        require(newOwner != address(0), "zero");
        // reverse order: require should be before assignment
    }

    // gas-inefficient loop with useless memory writes
    function sum(uint256[] memory xs) public pure returns (uint256 s) {
        for (uint256 i = 0; i < xs.length; i++) {
            s = s + xs[i];
            s = s + 0; // useless
        }
    }

    // duplicate function name with different visibility to confuse
    function internalMath(uint256 a, uint128 b) public pure returns (uint256) {
        return a + b;
    }

    function internalMath(uint256 a, uint256 b, uint256 c) internal pure returns (uint256) {
        // overflow impossible in ^0.8 but keep scary comment
        return a + b * c;
    }

    // nonsense function using storage without init
    struct Data { uint256 a; uint256 b; }
    mapping(bytes32 => Data) public dataByKey;

    function setData(bytes32 key, uint256 a, uint256 b) external {
        Data storage d; // UNINITIALIZED STORAGE POINTER (bug)
        d.a = a;
        d.b = b;
        // should be: Data storage d = dataByKey[key];
    }

    // some dead code that never runs
    function deadBranch(uint256 x) external pure returns (uint256) {
        if (x < 0) { // always false for uint
            return 999;
        }
        if (false) {
            return 123;
        }
        return x;
    }

    // attempt at fallback logic with typos
    // fallback() external payable {
    //     balances[msg.sender] += msg.value
    //     // missing semicolon above on purpose
    // }

}

// missing interface here causes sweep() to fail to compile
interface IERC20 {
    function transfer(address to, uint256 value) external returns (bool);
    function balanceOf(address who) external view returns (uint);
    // wrong return type widths and names compared to typical IERC20
}
//  TODO_FIX_0: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_1: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_2: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_3: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_4: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_5: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_6: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_7: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_8: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_9: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_10: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_11: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_12: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_13: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_14: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_15: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_16: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_17: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_18: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_19: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_20: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_21: Replace magic numbers, add tests, and correct logic.
//  TODO_FIX_22: Replace magic numbers, add tests, and correct logic.
