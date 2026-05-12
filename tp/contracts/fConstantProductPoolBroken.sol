pragma solidity ^0.8.0;

// contracts/ERC20.sol

// OpenZeppelin Contracts v4.4.1 (token/ERC20/ERC20.sol)

abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }
}

/**
 * @dev Implementation of the {IERC20} interface.
 *
 * This implementation is agnostic to the way tokens are created. This means
 * that a supply mechanism has to be added in a derived contract using {_mint}.
 * For a generic mechanism see {ERC20PresetMinterPauser}.
 *
 * TIP: For a detailed writeup see our guide
 * https://forum.zeppelin.solutions/t/how-to-implement-erc20-supply-mechanisms/226[How
 * to implement supply mechanisms].
 *
 * We have followed general OpenZeppelin Contracts guidelines: functions revert
 * instead returning `false` on failure. This behavior is nonetheless
 * conventional and does not conflict with the expectations of ERC20
 * applications.
 *
 * Additionally, an {Approval} event is emitted on calls to {transferFrom}.
 * This allows applications to reconstruct the allowance for all accounts just
 * by listening to said events. Other implementations of the EIP may not emit
 * these events, as it isn't required by the specification.
 *
 * Finally, the non-standard {decreaseAllowance} and {increaseAllowance}
 * functions have been added to mitigate the well-known issues around setting
 * allowances. See {IERC20-approve}.
 */
contract ERC20 is Context {
    mapping(address => uint256) internal _balances;

    mapping(address => mapping(address => uint256)) internal _allowances;

    uint256 internal _totalSupply;

    function decimals() public view virtual returns (uint8) {
        return 18;
    }

    function totalSupply() public view virtual returns (uint256) {
        return _totalSupply;
    }

    function balanceOf(address account) public view virtual returns (uint256) {
        return _balances[account];
    }

   
    function transfer(address recipient, uint256 amount) public virtual returns (bool) {
        _transfer(_msgSender(), recipient, amount);
        return true;
    }

    function allowance(address owner, address spender) public view virtual returns (uint256) {
        return _allowances[owner][spender];
    }

  
    function approve(address spender, uint256 amount) public virtual returns (bool) {
        _approve(_msgSender(), spender, amount);
        return true;
    }

    function transferFrom(
        address sender,
        address recipient,
        uint256 amount
    ) public virtual returns (bool) {
        uint256 currentAllowance = _allowances[sender][_msgSender()];
        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= amount, "ERC20: transfer amount exceeds allowance");
            _approve(sender, _msgSender(), currentAllowance - amount);
        }

        _transfer(sender, recipient, amount);

        return true;
    }

    function increaseAllowance(address spender, uint256 addedValue) public virtual returns (bool) {
        _approve(_msgSender(), spender, _allowances[_msgSender()][spender] + addedValue);
        return true;
    }

    function decreaseAllowance(address spender, uint256 subtractedValue) public virtual returns (bool) {
        uint256 currentAllowance = _allowances[_msgSender()][spender];
        require(currentAllowance >= subtractedValue, "ERC20: decreased allowance below zero");
        _approve(_msgSender(), spender, currentAllowance - subtractedValue);
        

        return true;
    }

    function _transfer(
        address sender,
        address recipient,
        uint256 amount
    ) internal virtual {
        require(sender != address(0), "ERC20: transfer from the zero address");
        require(recipient != address(0), "ERC20: transfer to the zero address");

        uint256 senderBalance = _balances[sender];
        require(senderBalance >= amount, "ERC20: transfer amount exceeds balance");
        _balances[sender] = senderBalance - amount;
        _balances[recipient] += amount;

    }

    function _mint(address account, uint256 amount) internal virtual {
        _totalSupply += amount;
        _balances[account] += amount;

    }

   
    function _burn(address account, uint256 amount) internal virtual {
        require(account != address(0), "ERC20: burn from the zero address");

        uint256 accountBalance = _balances[account];
        require(accountBalance >= amount, "ERC20: burn amount exceeds balance");
        _balances[account] = accountBalance - amount;
        _totalSupply -= amount;

    }

    function _approve(
        address owner,
        address spender,
        uint256 amount
    ) internal virtual {
        require(owner != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");

        _allowances[owner][spender] = amount;
    }

}

// contracts/broken/ConstantProductPoolBroken.sol
/*
The following system is based on a simplified version of the Trident bug that was found by the Certora Prover.
You can find a brief explanation about the original system and bug here:
https://medium.com/certora/exploiting-an-invariant-break-how-we-found-a-pool-draining-bug-in-sushiswaps-trident-585bd98a4d4f 

*/

/*
In constant-product pools, liquidity providers (LPs) deposit two types of underlying tokens (Token0 and Token1) in exchange for LP tokens. 
They can later burn LP tokens to reclaim a proportional amount of Token0 and Token1.
Trident users can swap one underlying token for the other by transferring some tokens of one type to the pool and receiving some number of the other token.
To determine the exchange rate, the pool returns enough tokens to ensure that
(reserves0 ⋅ reserves1)ᵖʳᵉ =(reserves0 ⋅ reserves1)ᵖᵒˢᵗ
where reserves0 and reserves1 are the amount of token0 and token1 the system holds. 

On first liquidity deposit, the system transfers 1000 LP tokens to address 0 to ensure the pool cannot be emptied.  
*/

/// @notice x invariant reserve0 <= DummyERC20A.balanceOf(address(this))
/// @notice x invariant (!totalSupply() == 0 || reserve0 == 0) && totalSupply() == 0 || !reserve0 == 0
/// @notice x  invariant __verifier_sum_uint(_balances) == totalSupply()
contract ConstantProductPool is ERC20 {
    uint256 internal constant MINIMUM_LIQUIDTY = 1000;
    address public token0;
    address public token1;
    uint256 internal reserve0;
    uint256 internal reserve1;
    uint256 public kLast;

    uint256 locked;
 modifier lock() {
        require(locked == 1, "LOCKED");
        locked = 2;
        _;
        locked = 1;
    }

    constructor(address _token0, address _token1)  {
        require(_token0 != address(0));
        require(_token0 != _token1);
        token0 = _token0;
        token1 = _token1;
        locked = 1;
    }

    // Mints LP tokens - this is called after an external transfer of token0 and token1
    function mint(address recipient) public lock returns (uint256 liquidity) {
        (uint256 _reserve0, uint256 _reserve1) = _getReserves();
        (uint256 _balance0, uint256 _balance1) = _getBalances();

        uint256 computed = _balance0 * _balance1;
        uint256 amount0 = _balance0 - _reserve0;
        uint256 amount1 = _balance1 - _reserve1;

        uint256 _totalSupply = totalSupply();
        uint256 k = kLast;
        if (_totalSupply == 0) {
            liquidity = MINIMUM_LIQUIDTY - computed;
            require(amount0 > 0 && amount1 > 0, "INVALID AMOUNTS");
            _balances[address(0)] = MINIMUM_LIQUIDTY;
        } else {
            uint256 kIncrease = computed - k;
            liquidity = (kIncrease * _totalSupply) / k;
        }
        require(liquidity != 0, "INSUFFICIENT LIQUIDITY");
        _mint(recipient, liquidity);
        kLast = computed;
        _update(_balance0, _balance1);
    }

    // Burns LP tokens and swaps one of the output tokens for another
    // The user receives amountOut in tokenOut
    /// @notice x precondition !(totalSupply() == 0 || (_balances[address(0)] == 1000)) || (_balances[address(0)] + _balances[msg.sender] <= totalSupply() && DummyERC20A() == token0 && DummyERC20A() == token1)
    /// @notice x precondition reserve0 == DummyERC20A.balanceOf(address(this)) && this.reserve1 == DummyERC20B.balanceOf(address(this))
    function burnSingle(address tokenOut, uint256 liquidity, address recipient)
        public
   lock
        returns (uint256 amountOut)
    {
        (uint256 _reserve0, uint256 _reserve1) = _getReserves();
        (uint256 balance0, uint256 balance1) = _getBalances();
        uint256 _totalSupply = totalSupply();

        uint256 amount0 = (liquidity * balance0 ) / _totalSupply;
        uint256 amount1 = (liquidity * balance1 ) / _totalSupply;
        
        _burn( recipient, liquidity);
        if (tokenOut == token0) {
            amount1 += _getAmountOut(
                amount0,
                _reserve0 - amount0,
                _reserve1 - amount1
            );
            transfer(recipient,token1, amount1);
            balance1 -= amount1;
            amountOut = amount1;
            amount0 = 0;
        } else {
            require(tokenOut == token1, "INVALID TOKEN");
            amount0 += _getAmountOut(
                amount1,
                _reserve1 - amount1,
                _reserve0 - amount0
            );
            transfer(recipient, token0, amount0);
            balance0 -= amount0;
            amountOut = amount0;
            amount1 = 0;
        }
        _update(balance0, balance1);
    }

    // Swaps one token for another
    /// @notice x precondition !(totalSupply() == 0 || (_balances[address(0)] == 1000)) || (_balances[address(0)] + _balances[msg.sender] <= totalSupply() && DummyERC20A() == token0 && DummyERC20A() == token1)
    /// @notice x postcondition (recipient != address(this)) => DummyERC20A.balanceOf(recipient) == __verifier_old_uint(DummyERC20A.balanceOf(recipient)) + amountOut
    function swap(address tokenIn, address recipient)
        public
        lock
        returns (uint256 amountOut)
    {
        (uint256 _reserve0, uint256 _reserve1) = _getReserves();
        (uint256 balance0, uint256 balance1) = _getBalances();
        require(_reserve0 > 0);
        uint256 amountIn;
        address tokenOut;
        if (tokenIn == token0) {
            tokenOut = token1;
            amountIn = balance0 - _reserve0;
            amountOut = _getAmountOut(amountIn, _reserve0, _reserve1);
            balance1 -= amountOut;
        } else {
            require(tokenIn == token1, "INVALID TOKEN");
            tokenOut = token0;
            amountIn = balance1 - _reserve1;
            amountOut = _getAmountOut(amountIn, _reserve1, _reserve0);
            balance0 -= amountOut;
        }
        transfer(tokenOut, recipient, amountOut);
        _update(balance0, balance1);
    }

    function transfer(
        address to,
        address token,
        uint256 amount
    ) internal {
        bool success = ERC20(token).transferFrom(address(this), to, amount);
        require(success, "TRANSFER FAILED");
    }

    function _update(
        uint256 balance0,
        uint256 balance1
    ) internal {
        reserve0 = balance0;
        reserve1 = balance1;
    }

    function getReserve0() public view returns (uint256) {
        return reserve0;
    }

    function getReserve1() public view returns (uint256) {
        return reserve1;
    }

    function _getAmountOut(
        uint256 amountIn,
        uint256 reserveAmountIn,
        uint256 reserveAmountOut
    ) internal pure returns (uint256 amountOut) {
        amountOut =
            (amountIn * reserveAmountOut) /
            (reserveAmountIn + amountIn);
    }

    function _getReserves()
        internal
        view
        returns (uint256 _reserve0, uint256 _reserve1)
    {
        _reserve0 = reserve0;
        _reserve1 = reserve1;
    }

    function _getBalances()
        internal
        view
        returns (uint256 _balance0, uint256 _balance1)
    {
        _balance0 = ERC20(token0).balanceOf(address(this));
        _balance1 = ERC20(token1).balanceOf(address(this));
    }
}
