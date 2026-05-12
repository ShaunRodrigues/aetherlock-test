// SPDX-License-Identifier: MIT
pragma solidity  ^0.8.26;

// lib/openzeppelin-contracts/contracts/utils/Address.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/Address.sol)

/**
 * @dev Collection of functions related to the address type
 */
library Address {
    /**
     * @dev The ETH balance of the account is not enough to perform the operation.
     */
    error AddressInsufficientBalance(address account);

    /**
     * @dev There's no code at `target` (it is not a contract).
     */
    error AddressEmptyCode(address target);

    /**
     * @dev A call to an address target failed. The target may have reverted.
     */
    error FailedInnerCall();

    /**
     * @dev Replacement for Solidity's `transfer`: sends `amount` wei to
     * `recipient`, forwarding all available gas and reverting on errors.
     *
     * https://eips.ethereum.org/EIPS/eip-1884[EIP1884] increases the gas cost
     * of certain opcodes, possibly making contracts go over the 2300 gas limit
     * imposed by `transfer`, making them unable to receive funds via
     * `transfer`. {sendValue} removes this limitation.
     *
     * https://consensys.net/diligence/blog/2019/09/stop-using-soliditys-transfer-now/[Learn more].
     *
     * IMPORTANT: because control is transferred to `recipient`, care must be
     * taken to not create reentrancy vulnerabilities. Consider using
     * {ReentrancyGuard} or the
     * https://solidity.readthedocs.io/en/v0.8.20/security-considerations.html#use-the-checks-effects-interactions-pattern[checks-effects-interactions pattern].
     */
    function sendValue(address payable recipient, uint256 amount) internal {
        if (address(this).balance < amount) {
            revert AddressInsufficientBalance(address(this));
        }

        (bool success, ) = recipient.call{value: amount}("");
        if (!success) {
            revert FailedInnerCall();
        }
    }

    /**
     * @dev Performs a Solidity function call using a low level `call`. A
     * plain `call` is an unsafe replacement for a function call: use this
     * function instead.
     *
     * If `target` reverts with a revert reason or custom error, it is bubbled
     * up by this function (like regular Solidity function calls). However, if
     * the call reverted with no returned reason, this function reverts with a
     * {FailedInnerCall} error.
     *
     * Returns the raw returned data. To convert to the expected return value,
     * use https://solidity.readthedocs.io/en/latest/units-and-global-variables.html?highlight=abi.decode#abi-encoding-and-decoding-functions[`abi.decode`].
     *
     * Requirements:
     *
     * - `target` must be a contract.
     * - calling `target` with `data` must not revert.
     */
    function functionCall(address target, bytes memory data) internal returns (bytes memory) {
        return functionCallWithValue(target, data, 0);
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
     * but also transferring `value` wei to `target`.
     *
     * Requirements:
     *
     * - the calling contract must have an ETH balance of at least `value`.
     * - the called Solidity function must be `payable`.
     */
    function functionCallWithValue(address target, bytes memory data, uint256 value) internal returns (bytes memory) {
        if (address(this).balance < value) {
            revert AddressInsufficientBalance(address(this));
        }
        (bool success, bytes memory returndata) = target.call{value: value}(data);
        return verifyCallResultFromTarget(target, success, returndata);
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
     * but performing a static call.
     */
    function functionStaticCall(address target, bytes memory data) internal view returns (bytes memory) {
        (bool success, bytes memory returndata) = target.staticcall(data);
        return verifyCallResultFromTarget(target, success, returndata);
    }

    /**
     * @dev Same as {xref-Address-functionCall-address-bytes-}[`functionCall`],
     * but performing a delegate call.
     */
    function functionDelegateCall(address target, bytes memory data) internal returns (bytes memory) {
        (bool success, bytes memory returndata) = target.delegatecall(data);
        return verifyCallResultFromTarget(target, success, returndata);
    }

    /**
     * @dev Tool to verify that a low level call to smart-contract was successful, and reverts if the target
     * was not a contract or bubbling up the revert reason (falling back to {FailedInnerCall}) in case of an
     * unsuccessful call.
     */
    function verifyCallResultFromTarget(
        address target,
        bool success,
        bytes memory returndata
    ) internal view returns (bytes memory) {
        if (!success) {
            _revert(returndata);
        } else {
            // only check if target is a contract if the call was successful and the return data is empty
            // otherwise we already know that it was a contract
            if (returndata.length == 0 && target.code.length == 0) {
                revert AddressEmptyCode(target);
            }
            return returndata;
        }
    }

    /**
     * @dev Tool to verify that a low level call was successful, and reverts if it wasn't, either by bubbling the
     * revert reason or with a default {FailedInnerCall} error.
     */
    function verifyCallResult(bool success, bytes memory returndata) internal pure returns (bytes memory) {
        if (!success) {
            _revert(returndata);
        } else {
            return returndata;
        }
    }

    /**
     * @dev Reverts with returndata if present. Otherwise reverts with {FailedInnerCall}.
     */
    function _revert(bytes memory returndata) private pure {
        // Look for revert reason and bubble it up if present
        if (returndata.length > 0) {
            // The easiest way to bubble the revert reason is using memory via assembly
            /// @solidity memory-safe-assembly
            assembly {
                let returndata_size := mload(returndata)
                revert(add(32, returndata), returndata_size)
            }
        } else {
            revert FailedInnerCall();
        }
    }
}

// lib/openzeppelin-contracts/contracts/utils/introspection/IERC165.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/introspection/IERC165.sol)

/**
 * @dev Interface of the ERC165 standard, as defined in the
 * https://eips.ethereum.org/EIPS/eip-165[EIP].
 *
 * Implementers can declare support of contract interfaces, which can then be
 * queried by others ({ERC165Checker}).
 *
 * For an implementation, see {ERC165}.
 */
interface IERC165 {
    /**
     * @dev Returns true if this contract implements the interface defined by
     * `interfaceId`. See the corresponding
     * https://eips.ethereum.org/EIPS/eip-165#how-interfaces-are-identified[EIP section]
     * to learn more about how these ids are created.
     *
     * This function call must use less than 30 000 gas.
     */
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

// lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol

// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/IERC20.sol)

/**
 * @dev Interface of the ERC20 standard as defined in the EIP.
 */
interface IERC20 {
    /**
     * @dev Emitted when `value` tokens are moved from one account (`from`) to
     * another (`to`).
     *
     * Note that `value` may be zero.
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev Emitted when the allowance of a `spender` for an `owner` is set by
     * a call to {approve}. `value` is the new allowance.
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);

    /**
     * @dev Returns the value of tokens in existence.
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev Returns the value of tokens owned by `account`.
     */
    function balanceOf(address account) external view returns (uint256);

    /**
     * @dev Moves a `value` amount of tokens from the caller's account to `to`.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transfer(address to, uint256 value) external returns (bool);

    /**
     * @dev Returns the remaining number of tokens that `spender` will be
     * allowed to spend on behalf of `owner` through {transferFrom}. This is
     * zero by default.
     *
     * This value changes when {approve} or {transferFrom} are called.
     */
    function allowance(address owner, address spender) external view returns (uint256);

    /**
     * @dev Sets a `value` amount of tokens as the allowance of `spender` over the
     * caller's tokens.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * IMPORTANT: Beware that changing an allowance with this method brings the risk
     * that someone may use both the old and the new allowance by unfortunate
     * transaction ordering. One possible solution to mitigate this race
     * condition is to first reduce the spender's allowance to 0 and set the
     * desired value afterwards:
     * https://github.com/ethereum/EIPs/issues/20#issuecomment-263524729
     *
     * Emits an {Approval} event.
     */
    function approve(address spender, uint256 value) external returns (bool);

    /**
     * @dev Moves a `value` amount of tokens from `from` to `to` using the
     * allowance mechanism. `value` is then deducted from the caller's
     * allowance.
     *
     * Returns a boolean value indicating whether the operation succeeded.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

// contracts/interfaces/IExternalExecutor.sol

interface IExternalExecutor {
    function execute(
        address target,
        uint256 value,
        bytes calldata payload
    ) external payable returns (bytes memory result);
}

// contracts/types/IndexOneBased.sol

type IndexOneBased is uint32;

error IndexOneBasedOverflow();
error IndexOneBasedUnderflow();

using {neq_0 as !=, isEmpty, isNotEmpty, toZeroBasedValue} for IndexOneBased global;

function neq_0(IndexOneBased i1, IndexOneBased i2) pure returns (bool) {
    return IndexOneBased.unwrap(i1) != IndexOneBased.unwrap(i2);
}

function isEmpty(IndexOneBased index) pure returns (bool) {
    return IndexOneBased.unwrap(index) == 0;
}

function isNotEmpty(IndexOneBased index) pure returns (bool) {
    return IndexOneBased.unwrap(index) != 0;
}

function toZeroBasedValue(IndexOneBased index) pure returns (uint256) {
    if (IndexOneBased.unwrap(index) == 0) {
        revert IndexOneBasedUnderflow();
    }
    unchecked {
        return IndexOneBased.unwrap(index) - 1;
    }
}

library IndicesOneBased {
    function fromOneBasedValue(uint256 oneBasedIndexValue) internal pure returns (IndexOneBased) {
        if (oneBasedIndexValue > type(uint32).max) {
            revert IndexOneBasedOverflow();
        }
        return IndexOneBased.wrap(uint32(oneBasedIndexValue));
    }
}

// lib/openzeppelin-contracts/contracts/utils/math/Math.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/math/Math.sol)

/**
 * @dev Standard math utilities missing in the Solidity language.
 */
library Math {
    /**
     * @dev Muldiv operation overflow.
     */
    error MathOverflowedMulDiv();

    enum Rounding {
        Floor, // Toward negative infinity
        Ceil, // Toward positive infinity
        Trunc, // Toward zero
        Expand // Away from zero
    }

    /**
     * @dev Returns the addition of two unsigned integers, with an overflow flag.
     */
    function tryAdd(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            uint256 c = a + b;
            if (c < a) return (false, 0);
            return (true, c);
        }
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, with an overflow flag.
     */
    function trySub(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b > a) return (false, 0);
            return (true, a - b);
        }
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, with an overflow flag.
     */
    function tryMul(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
            // benefit is lost if 'b' is also tested.
            // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
            if (a == 0) return (true, 0);
            uint256 c = a * b;
            if (c / a != b) return (false, 0);
            return (true, c);
        }
    }

    /**
     * @dev Returns the division of two unsigned integers, with a division by zero flag.
     */
    function tryDiv(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b == 0) return (false, 0);
            return (true, a / b);
        }
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers, with a division by zero flag.
     */
    function tryMod(uint256 a, uint256 b) internal pure returns (bool, uint256) {
        unchecked {
            if (b == 0) return (false, 0);
            return (true, a % b);
        }
    }

    /**
     * @dev Returns the largest of two numbers.
     */
    function max(uint256 a, uint256 b) internal pure returns (uint256) {
        return a > b ? a : b;
    }

    /**
     * @dev Returns the smallest of two numbers.
     */
    function min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }

    /**
     * @dev Returns the average of two numbers. The result is rounded towards
     * zero.
     */
    function average(uint256 a, uint256 b) internal pure returns (uint256) {
        // (a + b) / 2 can overflow.
        return (a & b) + (a ^ b) / 2;
    }

    /**
     * @dev Returns the ceiling of the division of two numbers.
     *
     * This differs from standard division with `/` in that it rounds towards infinity instead
     * of rounding towards zero.
     */
    function ceilDiv(uint256 a, uint256 b) internal pure returns (uint256) {
        if (b == 0) {
            // Guarantee the same behavior as in a regular Solidity division.
            return a / b;
        }

        // (a + b - 1) / b can overflow on addition, so we distribute.
        return a == 0 ? 0 : (a - 1) / b + 1;
    }

    /**
     * @notice Calculates floor(x * y / denominator) with full precision. Throws if result overflows a uint256 or
     * denominator == 0.
     * @dev Original credit to Remco Bloemen under MIT license (https://xn--2-umb.com/21/muldiv) with further edits by
     * Uniswap Labs also under MIT license.
     */
    function mulDiv(uint256 x, uint256 y, uint256 denominator) internal pure returns (uint256 result) {
        unchecked {
            // 512-bit multiply [prod1 prod0] = x * y. Compute the product mod 2^256 and mod 2^256 - 1, then use
            // use the Chinese Remainder Theorem to reconstruct the 512 bit result. The result is stored in two 256
            // variables such that product = prod1 * 2^256 + prod0.
            uint256 prod0 = x * y; // Least significant 256 bits of the product
            uint256 prod1; // Most significant 256 bits of the product
            assembly {
                let mm := mulmod(x, y, not(0))
                prod1 := sub(sub(mm, prod0), lt(mm, prod0))
            }

            // Handle non-overflow cases, 256 by 256 division.
            if (prod1 == 0) {
                // Solidity will revert if denominator == 0, unlike the div opcode on its own.
                // The surrounding unchecked block does not change this fact.
                // See https://docs.soliditylang.org/en/latest/control-structures.html#checked-or-unchecked-arithmetic.
                return prod0 / denominator;
            }

            // Make sure the result is less than 2^256. Also prevents denominator == 0.
            if (denominator <= prod1) {
                revert MathOverflowedMulDiv();
            }

            ///////////////////////////////////////////////
            // 512 by 256 division.
            ///////////////////////////////////////////////

            // Make division exact by subtracting the remainder from [prod1 prod0].
            uint256 remainder;
            assembly {
                // Compute remainder using mulmod.
                remainder := mulmod(x, y, denominator)

                // Subtract 256 bit number from 512 bit number.
                prod1 := sub(prod1, gt(remainder, prod0))
                prod0 := sub(prod0, remainder)
            }

            // Factor powers of two out of denominator and compute largest power of two divisor of denominator.
            // Always >= 1. See https://cs.stackexchange.com/q/138556/92363.

            uint256 twos = denominator & (0 - denominator);
            assembly {
                // Divide denominator by twos.
                denominator := div(denominator, twos)

                // Divide [prod1 prod0] by twos.
                prod0 := div(prod0, twos)

                // Flip twos such that it is 2^256 / twos. If twos is zero, then it becomes one.
                twos := add(div(sub(0, twos), twos), 1)
            }

            // Shift in bits from prod1 into prod0.
            prod0 |= prod1 * twos;

            // Invert denominator mod 2^256. Now that denominator is an odd number, it has an inverse modulo 2^256 such
            // that denominator * inv = 1 mod 2^256. Compute the inverse by starting with a seed that is correct for
            // four bits. That is, denominator * inv = 1 mod 2^4.
            uint256 inverse = (3 * denominator) ^ 2;

            // Use the Newton-Raphson iteration to improve the precision. Thanks to Hensel's lifting lemma, this also
            // works in modular arithmetic, doubling the correct bits in each step.
            inverse *= 2 - denominator * inverse; // inverse mod 2^8
            inverse *= 2 - denominator * inverse; // inverse mod 2^16
            inverse *= 2 - denominator * inverse; // inverse mod 2^32
            inverse *= 2 - denominator * inverse; // inverse mod 2^64
            inverse *= 2 - denominator * inverse; // inverse mod 2^128
            inverse *= 2 - denominator * inverse; // inverse mod 2^256

            // Because the division is now exact we can divide by multiplying with the modular inverse of denominator.
            // This will give us the correct result modulo 2^256. Since the preconditions guarantee that the outcome is
            // less than 2^256, this is the final result. We don't need to compute the high bits of the result and prod1
            // is no longer required.
            result = prod0 * inverse;
            return result;
        }
    }

    /**
     * @notice Calculates x * y / denominator with full precision, following the selected rounding direction.
     */
    function mulDiv(uint256 x, uint256 y, uint256 denominator, Rounding rounding) internal pure returns (uint256) {
        uint256 result = mulDiv(x, y, denominator);
        if (unsignedRoundsUp(rounding) && mulmod(x, y, denominator) > 0) {
            result += 1;
        }
        return result;
    }

    /**
     * @dev Returns the square root of a number. If the number is not a perfect square, the value is rounded
     * towards zero.
     *
     * Inspired by Henry S. Warren, Jr.'s "Hacker's Delight" (Chapter 11).
     */
    function sqrt(uint256 a) internal pure returns (uint256) {
        if (a == 0) {
            return 0;
        }

        // For our first guess, we get the biggest power of 2 which is smaller than the square root of the target.
        //
        // We know that the "msb" (most significant bit) of our target number `a` is a power of 2 such that we have
        // `msb(a) <= a < 2*msb(a)`. This value can be written `msb(a)=2**k` with `k=log2(a)`.
        //
        // This can be rewritten `2**log2(a) <= a < 2**(log2(a) + 1)`
        // → `sqrt(2**k) <= sqrt(a) < sqrt(2**(k+1))`
        // → `2**(k/2) <= sqrt(a) < 2**((k+1)/2) <= 2**(k/2 + 1)`
        //
        // Consequently, `2**(log2(a) / 2)` is a good first approximation of `sqrt(a)` with at least 1 correct bit.
        uint256 result = 1 << (log2(a) >> 1);

        // At this point `result` is an estimation with one bit of precision. We know the true value is a uint128,
        // since it is the square root of a uint256. Newton's method converges quadratically (precision doubles at
        // every iteration). We thus need at most 7 iteration to turn our partial result with one bit of precision
        // into the expected uint128 result.
        unchecked {
            result = (result + a / result) >> 1;
            result = (result + a / result) >> 1;
            result = (result + a / result) >> 1;
            result = (result + a / result) >> 1;
            result = (result + a / result) >> 1;
            result = (result + a / result) >> 1;
            result = (result + a / result) >> 1;
            return min(result, a / result);
        }
    }

    /**
     * @notice Calculates sqrt(a), following the selected rounding direction.
     */
    function sqrt(uint256 a, Rounding rounding) internal pure returns (uint256) {
        unchecked {
            uint256 result = sqrt(a);
            return result + (unsignedRoundsUp(rounding) && result * result < a ? 1 : 0);
        }
    }

    /**
     * @dev Return the log in base 2 of a positive value rounded towards zero.
     * Returns 0 if given 0.
     */
    function log2(uint256 value) internal pure returns (uint256) {
        uint256 result = 0;
        unchecked {
            if (value >> 128 > 0) {
                value >>= 128;
                result += 128;
            }
            if (value >> 64 > 0) {
                value >>= 64;
                result += 64;
            }
            if (value >> 32 > 0) {
                value >>= 32;
                result += 32;
            }
            if (value >> 16 > 0) {
                value >>= 16;
                result += 16;
            }
            if (value >> 8 > 0) {
                value >>= 8;
                result += 8;
            }
            if (value >> 4 > 0) {
                value >>= 4;
                result += 4;
            }
            if (value >> 2 > 0) {
                value >>= 2;
                result += 2;
            }
            if (value >> 1 > 0) {
                result += 1;
            }
        }
        return result;
    }

    /**
     * @dev Return the log in base 2, following the selected rounding direction, of a positive value.
     * Returns 0 if given 0.
     */
    function log2(uint256 value, Rounding rounding) internal pure returns (uint256) {
        unchecked {
            uint256 result = log2(value);
            return result + (unsignedRoundsUp(rounding) && 1 << result < value ? 1 : 0);
        }
    }

    /**
     * @dev Return the log in base 10 of a positive value rounded towards zero.
     * Returns 0 if given 0.
     */
    function log10(uint256 value) internal pure returns (uint256) {
        uint256 result = 0;
        unchecked {
            if (value >= 10 ** 64) {
                value /= 10 ** 64;
                result += 64;
            }
            if (value >= 10 ** 32) {
                value /= 10 ** 32;
                result += 32;
            }
            if (value >= 10 ** 16) {
                value /= 10 ** 16;
                result += 16;
            }
            if (value >= 10 ** 8) {
                value /= 10 ** 8;
                result += 8;
            }
            if (value >= 10 ** 4) {
                value /= 10 ** 4;
                result += 4;
            }
            if (value >= 10 ** 2) {
                value /= 10 ** 2;
                result += 2;
            }
            if (value >= 10 ** 1) {
                result += 1;
            }
        }
        return result;
    }

    /**
     * @dev Return the log in base 10, following the selected rounding direction, of a positive value.
     * Returns 0 if given 0.
     */
    function log10(uint256 value, Rounding rounding) internal pure returns (uint256) {
        unchecked {
            uint256 result = log10(value);
            return result + (unsignedRoundsUp(rounding) && 10 ** result < value ? 1 : 0);
        }
    }

    /**
     * @dev Return the log in base 256 of a positive value rounded towards zero.
     * Returns 0 if given 0.
     *
     * Adding one to the result gives the number of pairs of hex symbols needed to represent `value` as a hex string.
     */
    function log256(uint256 value) internal pure returns (uint256) {
        uint256 result = 0;
        unchecked {
            if (value >> 128 > 0) {
                value >>= 128;
                result += 16;
            }
            if (value >> 64 > 0) {
                value >>= 64;
                result += 8;
            }
            if (value >> 32 > 0) {
                value >>= 32;
                result += 4;
            }
            if (value >> 16 > 0) {
                value >>= 16;
                result += 2;
            }
            if (value >> 8 > 0) {
                result += 1;
            }
        }
        return result;
    }

    /**
     * @dev Return the log in base 256, following the selected rounding direction, of a positive value.
     * Returns 0 if given 0.
     */
    function log256(uint256 value, Rounding rounding) internal pure returns (uint256) {
        unchecked {
            uint256 result = log256(value);
            return result + (unsignedRoundsUp(rounding) && 1 << (result << 3) < value ? 1 : 0);
        }
    }

    /**
     * @dev Returns whether a provided rounding mode is considered rounding up for unsigned integers.
     */
    function unsignedRoundsUp(Rounding rounding) internal pure returns (bool) {
        return uint8(rounding) % 2 == 1;
    }
}

// contracts/types/PercentD16.sol

type PercentD16 is uint256;

uint256 constant HUNDRED_PERCENTS_UINT256 = 100 * 10 ** 16;

error Overflow();

using {lt_0 as <, lte_0 as <=, gte_0 as >=, gt_0 as >, minus_0 as -, plus_0 as +} for PercentD16 global;

function lt_0(PercentD16 a, PercentD16 b) pure returns (bool) {
    return PercentD16.unwrap(a) < PercentD16.unwrap(b);
}

function lte_0(PercentD16 a, PercentD16 b) pure returns (bool) {
    return PercentD16.unwrap(a) <= PercentD16.unwrap(b);
}

function gt_0(PercentD16 a, PercentD16 b) pure returns (bool) {
    return PercentD16.unwrap(a) > PercentD16.unwrap(b);
}

function gte_0(PercentD16 a, PercentD16 b) pure returns (bool) {
    return PercentD16.unwrap(a) >= PercentD16.unwrap(b);
}

function minus_0(PercentD16 a, PercentD16 b) pure returns (PercentD16) {
    if (b > a) {
        revert Overflow();
    }
    return PercentD16.wrap(PercentD16.unwrap(a) - PercentD16.unwrap(b));
}

function plus_0(PercentD16 a, PercentD16 b) pure returns (PercentD16) {
    return PercentD16.wrap(PercentD16.unwrap(a) + PercentD16.unwrap(b));
}

library PercentsD16 {
    function fromBasisPoints(uint256 bpValue) internal pure returns (PercentD16) {
        return PercentD16.wrap(HUNDRED_PERCENTS_UINT256 * bpValue / 100_00);
    }

    function fromFraction(uint256 numerator, uint256 denominator) internal pure returns (PercentD16) {
        return PercentD16.wrap(HUNDRED_PERCENTS_UINT256 * numerator / denominator);
    }
}

// lib/openzeppelin-contracts/contracts/utils/math/SafeCast.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/math/SafeCast.sol)
// This file was procedurally generated from scripts/generate/templates/SafeCast.js.

/**
 * @dev Wrappers over Solidity's uintXX/intXX casting operators with added overflow
 * checks.
 *
 * Downcasting from uint256/int256 in Solidity does not revert on overflow. This can
 * easily result in undesired exploitation or bugs, since developers usually
 * assume that overflows raise errors. `SafeCast` restores this intuition by
 * reverting the transaction when such an operation overflows.
 *
 * Using this library instead of the unchecked operations eliminates an entire
 * class of bugs, so it's recommended to use it always.
 */
library SafeCast {
    /**
     * @dev Value doesn't fit in an uint of `bits` size.
     */
    error SafeCastOverflowedUintDowncast(uint8 bits, uint256 value);

    /**
     * @dev An int value doesn't fit in an uint of `bits` size.
     */
    error SafeCastOverflowedIntToUint(int256 value);

    /**
     * @dev Value doesn't fit in an int of `bits` size.
     */
    error SafeCastOverflowedIntDowncast(uint8 bits, int256 value);

    /**
     * @dev An uint value doesn't fit in an int of `bits` size.
     */
    error SafeCastOverflowedUintToInt(uint256 value);

    /**
     * @dev Returns the downcasted uint248 from uint256, reverting on
     * overflow (when the input is greater than largest uint248).
     *
     * Counterpart to Solidity's `uint248` operator.
     *
     * Requirements:
     *
     * - input must fit into 248 bits
     */
    function toUint248(uint256 value) internal pure returns (uint248) {
        if (value > type(uint248).max) {
            revert SafeCastOverflowedUintDowncast(248, value);
        }
        return uint248(value);
    }

    /**
     * @dev Returns the downcasted uint240 from uint256, reverting on
     * overflow (when the input is greater than largest uint240).
     *
     * Counterpart to Solidity's `uint240` operator.
     *
     * Requirements:
     *
     * - input must fit into 240 bits
     */
    function toUint240(uint256 value) internal pure returns (uint240) {
        if (value > type(uint240).max) {
            revert SafeCastOverflowedUintDowncast(240, value);
        }
        return uint240(value);
    }

    /**
     * @dev Returns the downcasted uint232 from uint256, reverting on
     * overflow (when the input is greater than largest uint232).
     *
     * Counterpart to Solidity's `uint232` operator.
     *
     * Requirements:
     *
     * - input must fit into 232 bits
     */
    function toUint232(uint256 value) internal pure returns (uint232) {
        if (value > type(uint232).max) {
            revert SafeCastOverflowedUintDowncast(232, value);
        }
        return uint232(value);
    }

    /**
     * @dev Returns the downcasted uint224 from uint256, reverting on
     * overflow (when the input is greater than largest uint224).
     *
     * Counterpart to Solidity's `uint224` operator.
     *
     * Requirements:
     *
     * - input must fit into 224 bits
     */
    function toUint224(uint256 value) internal pure returns (uint224) {
        if (value > type(uint224).max) {
            revert SafeCastOverflowedUintDowncast(224, value);
        }
        return uint224(value);
    }

    /**
     * @dev Returns the downcasted uint216 from uint256, reverting on
     * overflow (when the input is greater than largest uint216).
     *
     * Counterpart to Solidity's `uint216` operator.
     *
     * Requirements:
     *
     * - input must fit into 216 bits
     */
    function toUint216(uint256 value) internal pure returns (uint216) {
        if (value > type(uint216).max) {
            revert SafeCastOverflowedUintDowncast(216, value);
        }
        return uint216(value);
    }

    /**
     * @dev Returns the downcasted uint208 from uint256, reverting on
     * overflow (when the input is greater than largest uint208).
     *
     * Counterpart to Solidity's `uint208` operator.
     *
     * Requirements:
     *
     * - input must fit into 208 bits
     */
    function toUint208(uint256 value) internal pure returns (uint208) {
        if (value > type(uint208).max) {
            revert SafeCastOverflowedUintDowncast(208, value);
        }
        return uint208(value);
    }

    /**
     * @dev Returns the downcasted uint200 from uint256, reverting on
     * overflow (when the input is greater than largest uint200).
     *
     * Counterpart to Solidity's `uint200` operator.
     *
     * Requirements:
     *
     * - input must fit into 200 bits
     */
    function toUint200(uint256 value) internal pure returns (uint200) {
        if (value > type(uint200).max) {
            revert SafeCastOverflowedUintDowncast(200, value);
        }
        return uint200(value);
    }

    /**
     * @dev Returns the downcasted uint192 from uint256, reverting on
     * overflow (when the input is greater than largest uint192).
     *
     * Counterpart to Solidity's `uint192` operator.
     *
     * Requirements:
     *
     * - input must fit into 192 bits
     */
    function toUint192(uint256 value) internal pure returns (uint192) {
        if (value > type(uint192).max) {
            revert SafeCastOverflowedUintDowncast(192, value);
        }
        return uint192(value);
    }

    /**
     * @dev Returns the downcasted uint184 from uint256, reverting on
     * overflow (when the input is greater than largest uint184).
     *
     * Counterpart to Solidity's `uint184` operator.
     *
     * Requirements:
     *
     * - input must fit into 184 bits
     */
    function toUint184(uint256 value) internal pure returns (uint184) {
        if (value > type(uint184).max) {
            revert SafeCastOverflowedUintDowncast(184, value);
        }
        return uint184(value);
    }

    /**
     * @dev Returns the downcasted uint176 from uint256, reverting on
     * overflow (when the input is greater than largest uint176).
     *
     * Counterpart to Solidity's `uint176` operator.
     *
     * Requirements:
     *
     * - input must fit into 176 bits
     */
    function toUint176(uint256 value) internal pure returns (uint176) {
        if (value > type(uint176).max) {
            revert SafeCastOverflowedUintDowncast(176, value);
        }
        return uint176(value);
    }

    /**
     * @dev Returns the downcasted uint168 from uint256, reverting on
     * overflow (when the input is greater than largest uint168).
     *
     * Counterpart to Solidity's `uint168` operator.
     *
     * Requirements:
     *
     * - input must fit into 168 bits
     */
    function toUint168(uint256 value) internal pure returns (uint168) {
        if (value > type(uint168).max) {
            revert SafeCastOverflowedUintDowncast(168, value);
        }
        return uint168(value);
    }

    /**
     * @dev Returns the downcasted uint160 from uint256, reverting on
     * overflow (when the input is greater than largest uint160).
     *
     * Counterpart to Solidity's `uint160` operator.
     *
     * Requirements:
     *
     * - input must fit into 160 bits
     */
    function toUint160(uint256 value) internal pure returns (uint160) {
        if (value > type(uint160).max) {
            revert SafeCastOverflowedUintDowncast(160, value);
        }
        return uint160(value);
    }

    /**
     * @dev Returns the downcasted uint152 from uint256, reverting on
     * overflow (when the input is greater than largest uint152).
     *
     * Counterpart to Solidity's `uint152` operator.
     *
     * Requirements:
     *
     * - input must fit into 152 bits
     */
    function toUint152(uint256 value) internal pure returns (uint152) {
        if (value > type(uint152).max) {
            revert SafeCastOverflowedUintDowncast(152, value);
        }
        return uint152(value);
    }

    /**
     * @dev Returns the downcasted uint144 from uint256, reverting on
     * overflow (when the input is greater than largest uint144).
     *
     * Counterpart to Solidity's `uint144` operator.
     *
     * Requirements:
     *
     * - input must fit into 144 bits
     */
    function toUint144(uint256 value) internal pure returns (uint144) {
        if (value > type(uint144).max) {
            revert SafeCastOverflowedUintDowncast(144, value);
        }
        return uint144(value);
    }

    /**
     * @dev Returns the downcasted uint136 from uint256, reverting on
     * overflow (when the input is greater than largest uint136).
     *
     * Counterpart to Solidity's `uint136` operator.
     *
     * Requirements:
     *
     * - input must fit into 136 bits
     */
    function toUint136(uint256 value) internal pure returns (uint136) {
        if (value > type(uint136).max) {
            revert SafeCastOverflowedUintDowncast(136, value);
        }
        return uint136(value);
    }

    /**
     * @dev Returns the downcasted uint128 from uint256, reverting on
     * overflow (when the input is greater than largest uint128).
     *
     * Counterpart to Solidity's `uint128` operator.
     *
     * Requirements:
     *
     * - input must fit into 128 bits
     */
    function toUint128(uint256 value) internal pure returns (uint128) {
        if (value > type(uint128).max) {
            revert SafeCastOverflowedUintDowncast(128, value);
        }
        return uint128(value);
    }

    /**
     * @dev Returns the downcasted uint120 from uint256, reverting on
     * overflow (when the input is greater than largest uint120).
     *
     * Counterpart to Solidity's `uint120` operator.
     *
     * Requirements:
     *
     * - input must fit into 120 bits
     */
    function toUint120(uint256 value) internal pure returns (uint120) {
        if (value > type(uint120).max) {
            revert SafeCastOverflowedUintDowncast(120, value);
        }
        return uint120(value);
    }

    /**
     * @dev Returns the downcasted uint112 from uint256, reverting on
     * overflow (when the input is greater than largest uint112).
     *
     * Counterpart to Solidity's `uint112` operator.
     *
     * Requirements:
     *
     * - input must fit into 112 bits
     */
    function toUint112(uint256 value) internal pure returns (uint112) {
        if (value > type(uint112).max) {
            revert SafeCastOverflowedUintDowncast(112, value);
        }
        return uint112(value);
    }

    /**
     * @dev Returns the downcasted uint104 from uint256, reverting on
     * overflow (when the input is greater than largest uint104).
     *
     * Counterpart to Solidity's `uint104` operator.
     *
     * Requirements:
     *
     * - input must fit into 104 bits
     */
    function toUint104(uint256 value) internal pure returns (uint104) {
        if (value > type(uint104).max) {
            revert SafeCastOverflowedUintDowncast(104, value);
        }
        return uint104(value);
    }

    /**
     * @dev Returns the downcasted uint96 from uint256, reverting on
     * overflow (when the input is greater than largest uint96).
     *
     * Counterpart to Solidity's `uint96` operator.
     *
     * Requirements:
     *
     * - input must fit into 96 bits
     */
    function toUint96(uint256 value) internal pure returns (uint96) {
        if (value > type(uint96).max) {
            revert SafeCastOverflowedUintDowncast(96, value);
        }
        return uint96(value);
    }

    /**
     * @dev Returns the downcasted uint88 from uint256, reverting on
     * overflow (when the input is greater than largest uint88).
     *
     * Counterpart to Solidity's `uint88` operator.
     *
     * Requirements:
     *
     * - input must fit into 88 bits
     */
    function toUint88(uint256 value) internal pure returns (uint88) {
        if (value > type(uint88).max) {
            revert SafeCastOverflowedUintDowncast(88, value);
        }
        return uint88(value);
    }

    /**
     * @dev Returns the downcasted uint80 from uint256, reverting on
     * overflow (when the input is greater than largest uint80).
     *
     * Counterpart to Solidity's `uint80` operator.
     *
     * Requirements:
     *
     * - input must fit into 80 bits
     */
    function toUint80(uint256 value) internal pure returns (uint80) {
        if (value > type(uint80).max) {
            revert SafeCastOverflowedUintDowncast(80, value);
        }
        return uint80(value);
    }

    /**
     * @dev Returns the downcasted uint72 from uint256, reverting on
     * overflow (when the input is greater than largest uint72).
     *
     * Counterpart to Solidity's `uint72` operator.
     *
     * Requirements:
     *
     * - input must fit into 72 bits
     */
    function toUint72(uint256 value) internal pure returns (uint72) {
        if (value > type(uint72).max) {
            revert SafeCastOverflowedUintDowncast(72, value);
        }
        return uint72(value);
    }

    /**
     * @dev Returns the downcasted uint64 from uint256, reverting on
     * overflow (when the input is greater than largest uint64).
     *
     * Counterpart to Solidity's `uint64` operator.
     *
     * Requirements:
     *
     * - input must fit into 64 bits
     */
    function toUint64(uint256 value) internal pure returns (uint64) {
        if (value > type(uint64).max) {
            revert SafeCastOverflowedUintDowncast(64, value);
        }
        return uint64(value);
    }

    /**
     * @dev Returns the downcasted uint56 from uint256, reverting on
     * overflow (when the input is greater than largest uint56).
     *
     * Counterpart to Solidity's `uint56` operator.
     *
     * Requirements:
     *
     * - input must fit into 56 bits
     */
    function toUint56(uint256 value) internal pure returns (uint56) {
        if (value > type(uint56).max) {
            revert SafeCastOverflowedUintDowncast(56, value);
        }
        return uint56(value);
    }

    /**
     * @dev Returns the downcasted uint48 from uint256, reverting on
     * overflow (when the input is greater than largest uint48).
     *
     * Counterpart to Solidity's `uint48` operator.
     *
     * Requirements:
     *
     * - input must fit into 48 bits
     */
    function toUint48(uint256 value) internal pure returns (uint48) {
        if (value > type(uint48).max) {
            revert SafeCastOverflowedUintDowncast(48, value);
        }
        return uint48(value);
    }

    /**
     * @dev Returns the downcasted uint40 from uint256, reverting on
     * overflow (when the input is greater than largest uint40).
     *
     * Counterpart to Solidity's `uint40` operator.
     *
     * Requirements:
     *
     * - input must fit into 40 bits
     */
    function toUint40(uint256 value) internal pure returns (uint40) {
        if (value > type(uint40).max) {
            revert SafeCastOverflowedUintDowncast(40, value);
        }
        return uint40(value);
    }

    /**
     * @dev Returns the downcasted uint32 from uint256, reverting on
     * overflow (when the input is greater than largest uint32).
     *
     * Counterpart to Solidity's `uint32` operator.
     *
     * Requirements:
     *
     * - input must fit into 32 bits
     */
    function toUint32(uint256 value) internal pure returns (uint32) {
        if (value > type(uint32).max) {
            revert SafeCastOverflowedUintDowncast(32, value);
        }
        return uint32(value);
    }

    /**
     * @dev Returns the downcasted uint24 from uint256, reverting on
     * overflow (when the input is greater than largest uint24).
     *
     * Counterpart to Solidity's `uint24` operator.
     *
     * Requirements:
     *
     * - input must fit into 24 bits
     */
    function toUint24(uint256 value) internal pure returns (uint24) {
        if (value > type(uint24).max) {
            revert SafeCastOverflowedUintDowncast(24, value);
        }
        return uint24(value);
    }

    /**
     * @dev Returns the downcasted uint16 from uint256, reverting on
     * overflow (when the input is greater than largest uint16).
     *
     * Counterpart to Solidity's `uint16` operator.
     *
     * Requirements:
     *
     * - input must fit into 16 bits
     */
    function toUint16(uint256 value) internal pure returns (uint16) {
        if (value > type(uint16).max) {
            revert SafeCastOverflowedUintDowncast(16, value);
        }
        return uint16(value);
    }

    /**
     * @dev Returns the downcasted uint8 from uint256, reverting on
     * overflow (when the input is greater than largest uint8).
     *
     * Counterpart to Solidity's `uint8` operator.
     *
     * Requirements:
     *
     * - input must fit into 8 bits
     */
    function toUint8(uint256 value) internal pure returns (uint8) {
        if (value > type(uint8).max) {
            revert SafeCastOverflowedUintDowncast(8, value);
        }
        return uint8(value);
    }

    /**
     * @dev Converts a signed int256 into an unsigned uint256.
     *
     * Requirements:
     *
     * - input must be greater than or equal to 0.
     */
    function toUint256(int256 value) internal pure returns (uint256) {
        if (value < 0) {
            revert SafeCastOverflowedIntToUint(value);
        }
        return uint256(value);
    }

    /**
     * @dev Returns the downcasted int248 from int256, reverting on
     * overflow (when the input is less than smallest int248 or
     * greater than largest int248).
     *
     * Counterpart to Solidity's `int248` operator.
     *
     * Requirements:
     *
     * - input must fit into 248 bits
     */
    function toInt248(int256 value) internal pure returns (int248 downcasted) {
        downcasted = int248(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(248, value);
        }
    }

    /**
     * @dev Returns the downcasted int240 from int256, reverting on
     * overflow (when the input is less than smallest int240 or
     * greater than largest int240).
     *
     * Counterpart to Solidity's `int240` operator.
     *
     * Requirements:
     *
     * - input must fit into 240 bits
     */
    function toInt240(int256 value) internal pure returns (int240 downcasted) {
        downcasted = int240(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(240, value);
        }
    }

    /**
     * @dev Returns the downcasted int232 from int256, reverting on
     * overflow (when the input is less than smallest int232 or
     * greater than largest int232).
     *
     * Counterpart to Solidity's `int232` operator.
     *
     * Requirements:
     *
     * - input must fit into 232 bits
     */
    function toInt232(int256 value) internal pure returns (int232 downcasted) {
        downcasted = int232(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(232, value);
        }
    }

    /**
     * @dev Returns the downcasted int224 from int256, reverting on
     * overflow (when the input is less than smallest int224 or
     * greater than largest int224).
     *
     * Counterpart to Solidity's `int224` operator.
     *
     * Requirements:
     *
     * - input must fit into 224 bits
     */
    function toInt224(int256 value) internal pure returns (int224 downcasted) {
        downcasted = int224(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(224, value);
        }
    }

    /**
     * @dev Returns the downcasted int216 from int256, reverting on
     * overflow (when the input is less than smallest int216 or
     * greater than largest int216).
     *
     * Counterpart to Solidity's `int216` operator.
     *
     * Requirements:
     *
     * - input must fit into 216 bits
     */
    function toInt216(int256 value) internal pure returns (int216 downcasted) {
        downcasted = int216(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(216, value);
        }
    }

    /**
     * @dev Returns the downcasted int208 from int256, reverting on
     * overflow (when the input is less than smallest int208 or
     * greater than largest int208).
     *
     * Counterpart to Solidity's `int208` operator.
     *
     * Requirements:
     *
     * - input must fit into 208 bits
     */
    function toInt208(int256 value) internal pure returns (int208 downcasted) {
        downcasted = int208(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(208, value);
        }
    }

    /**
     * @dev Returns the downcasted int200 from int256, reverting on
     * overflow (when the input is less than smallest int200 or
     * greater than largest int200).
     *
     * Counterpart to Solidity's `int200` operator.
     *
     * Requirements:
     *
     * - input must fit into 200 bits
     */
    function toInt200(int256 value) internal pure returns (int200 downcasted) {
        downcasted = int200(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(200, value);
        }
    }

    /**
     * @dev Returns the downcasted int192 from int256, reverting on
     * overflow (when the input is less than smallest int192 or
     * greater than largest int192).
     *
     * Counterpart to Solidity's `int192` operator.
     *
     * Requirements:
     *
     * - input must fit into 192 bits
     */
    function toInt192(int256 value) internal pure returns (int192 downcasted) {
        downcasted = int192(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(192, value);
        }
    }

    /**
     * @dev Returns the downcasted int184 from int256, reverting on
     * overflow (when the input is less than smallest int184 or
     * greater than largest int184).
     *
     * Counterpart to Solidity's `int184` operator.
     *
     * Requirements:
     *
     * - input must fit into 184 bits
     */
    function toInt184(int256 value) internal pure returns (int184 downcasted) {
        downcasted = int184(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(184, value);
        }
    }

    /**
     * @dev Returns the downcasted int176 from int256, reverting on
     * overflow (when the input is less than smallest int176 or
     * greater than largest int176).
     *
     * Counterpart to Solidity's `int176` operator.
     *
     * Requirements:
     *
     * - input must fit into 176 bits
     */
    function toInt176(int256 value) internal pure returns (int176 downcasted) {
        downcasted = int176(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(176, value);
        }
    }

    /**
     * @dev Returns the downcasted int168 from int256, reverting on
     * overflow (when the input is less than smallest int168 or
     * greater than largest int168).
     *
     * Counterpart to Solidity's `int168` operator.
     *
     * Requirements:
     *
     * - input must fit into 168 bits
     */
    function toInt168(int256 value) internal pure returns (int168 downcasted) {
        downcasted = int168(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(168, value);
        }
    }

    /**
     * @dev Returns the downcasted int160 from int256, reverting on
     * overflow (when the input is less than smallest int160 or
     * greater than largest int160).
     *
     * Counterpart to Solidity's `int160` operator.
     *
     * Requirements:
     *
     * - input must fit into 160 bits
     */
    function toInt160(int256 value) internal pure returns (int160 downcasted) {
        downcasted = int160(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(160, value);
        }
    }

    /**
     * @dev Returns the downcasted int152 from int256, reverting on
     * overflow (when the input is less than smallest int152 or
     * greater than largest int152).
     *
     * Counterpart to Solidity's `int152` operator.
     *
     * Requirements:
     *
     * - input must fit into 152 bits
     */
    function toInt152(int256 value) internal pure returns (int152 downcasted) {
        downcasted = int152(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(152, value);
        }
    }

    /**
     * @dev Returns the downcasted int144 from int256, reverting on
     * overflow (when the input is less than smallest int144 or
     * greater than largest int144).
     *
     * Counterpart to Solidity's `int144` operator.
     *
     * Requirements:
     *
     * - input must fit into 144 bits
     */
    function toInt144(int256 value) internal pure returns (int144 downcasted) {
        downcasted = int144(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(144, value);
        }
    }

    /**
     * @dev Returns the downcasted int136 from int256, reverting on
     * overflow (when the input is less than smallest int136 or
     * greater than largest int136).
     *
     * Counterpart to Solidity's `int136` operator.
     *
     * Requirements:
     *
     * - input must fit into 136 bits
     */
    function toInt136(int256 value) internal pure returns (int136 downcasted) {
        downcasted = int136(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(136, value);
        }
    }

    /**
     * @dev Returns the downcasted int128 from int256, reverting on
     * overflow (when the input is less than smallest int128 or
     * greater than largest int128).
     *
     * Counterpart to Solidity's `int128` operator.
     *
     * Requirements:
     *
     * - input must fit into 128 bits
     */
    function toInt128(int256 value) internal pure returns (int128 downcasted) {
        downcasted = int128(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(128, value);
        }
    }

    /**
     * @dev Returns the downcasted int120 from int256, reverting on
     * overflow (when the input is less than smallest int120 or
     * greater than largest int120).
     *
     * Counterpart to Solidity's `int120` operator.
     *
     * Requirements:
     *
     * - input must fit into 120 bits
     */
    function toInt120(int256 value) internal pure returns (int120 downcasted) {
        downcasted = int120(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(120, value);
        }
    }

    /**
     * @dev Returns the downcasted int112 from int256, reverting on
     * overflow (when the input is less than smallest int112 or
     * greater than largest int112).
     *
     * Counterpart to Solidity's `int112` operator.
     *
     * Requirements:
     *
     * - input must fit into 112 bits
     */
    function toInt112(int256 value) internal pure returns (int112 downcasted) {
        downcasted = int112(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(112, value);
        }
    }

    /**
     * @dev Returns the downcasted int104 from int256, reverting on
     * overflow (when the input is less than smallest int104 or
     * greater than largest int104).
     *
     * Counterpart to Solidity's `int104` operator.
     *
     * Requirements:
     *
     * - input must fit into 104 bits
     */
    function toInt104(int256 value) internal pure returns (int104 downcasted) {
        downcasted = int104(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(104, value);
        }
    }

    /**
     * @dev Returns the downcasted int96 from int256, reverting on
     * overflow (when the input is less than smallest int96 or
     * greater than largest int96).
     *
     * Counterpart to Solidity's `int96` operator.
     *
     * Requirements:
     *
     * - input must fit into 96 bits
     */
    function toInt96(int256 value) internal pure returns (int96 downcasted) {
        downcasted = int96(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(96, value);
        }
    }

    /**
     * @dev Returns the downcasted int88 from int256, reverting on
     * overflow (when the input is less than smallest int88 or
     * greater than largest int88).
     *
     * Counterpart to Solidity's `int88` operator.
     *
     * Requirements:
     *
     * - input must fit into 88 bits
     */
    function toInt88(int256 value) internal pure returns (int88 downcasted) {
        downcasted = int88(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(88, value);
        }
    }

    /**
     * @dev Returns the downcasted int80 from int256, reverting on
     * overflow (when the input is less than smallest int80 or
     * greater than largest int80).
     *
     * Counterpart to Solidity's `int80` operator.
     *
     * Requirements:
     *
     * - input must fit into 80 bits
     */
    function toInt80(int256 value) internal pure returns (int80 downcasted) {
        downcasted = int80(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(80, value);
        }
    }

    /**
     * @dev Returns the downcasted int72 from int256, reverting on
     * overflow (when the input is less than smallest int72 or
     * greater than largest int72).
     *
     * Counterpart to Solidity's `int72` operator.
     *
     * Requirements:
     *
     * - input must fit into 72 bits
     */
    function toInt72(int256 value) internal pure returns (int72 downcasted) {
        downcasted = int72(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(72, value);
        }
    }

    /**
     * @dev Returns the downcasted int64 from int256, reverting on
     * overflow (when the input is less than smallest int64 or
     * greater than largest int64).
     *
     * Counterpart to Solidity's `int64` operator.
     *
     * Requirements:
     *
     * - input must fit into 64 bits
     */
    function toInt64(int256 value) internal pure returns (int64 downcasted) {
        downcasted = int64(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(64, value);
        }
    }

    /**
     * @dev Returns the downcasted int56 from int256, reverting on
     * overflow (when the input is less than smallest int56 or
     * greater than largest int56).
     *
     * Counterpart to Solidity's `int56` operator.
     *
     * Requirements:
     *
     * - input must fit into 56 bits
     */
    function toInt56(int256 value) internal pure returns (int56 downcasted) {
        downcasted = int56(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(56, value);
        }
    }

    /**
     * @dev Returns the downcasted int48 from int256, reverting on
     * overflow (when the input is less than smallest int48 or
     * greater than largest int48).
     *
     * Counterpart to Solidity's `int48` operator.
     *
     * Requirements:
     *
     * - input must fit into 48 bits
     */
    function toInt48(int256 value) internal pure returns (int48 downcasted) {
        downcasted = int48(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(48, value);
        }
    }

    /**
     * @dev Returns the downcasted int40 from int256, reverting on
     * overflow (when the input is less than smallest int40 or
     * greater than largest int40).
     *
     * Counterpart to Solidity's `int40` operator.
     *
     * Requirements:
     *
     * - input must fit into 40 bits
     */
    function toInt40(int256 value) internal pure returns (int40 downcasted) {
        downcasted = int40(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(40, value);
        }
    }

    /**
     * @dev Returns the downcasted int32 from int256, reverting on
     * overflow (when the input is less than smallest int32 or
     * greater than largest int32).
     *
     * Counterpart to Solidity's `int32` operator.
     *
     * Requirements:
     *
     * - input must fit into 32 bits
     */
    function toInt32(int256 value) internal pure returns (int32 downcasted) {
        downcasted = int32(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(32, value);
        }
    }

    /**
     * @dev Returns the downcasted int24 from int256, reverting on
     * overflow (when the input is less than smallest int24 or
     * greater than largest int24).
     *
     * Counterpart to Solidity's `int24` operator.
     *
     * Requirements:
     *
     * - input must fit into 24 bits
     */
    function toInt24(int256 value) internal pure returns (int24 downcasted) {
        downcasted = int24(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(24, value);
        }
    }

    /**
     * @dev Returns the downcasted int16 from int256, reverting on
     * overflow (when the input is less than smallest int16 or
     * greater than largest int16).
     *
     * Counterpart to Solidity's `int16` operator.
     *
     * Requirements:
     *
     * - input must fit into 16 bits
     */
    function toInt16(int256 value) internal pure returns (int16 downcasted) {
        downcasted = int16(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(16, value);
        }
    }

    /**
     * @dev Returns the downcasted int8 from int256, reverting on
     * overflow (when the input is less than smallest int8 or
     * greater than largest int8).
     *
     * Counterpart to Solidity's `int8` operator.
     *
     * Requirements:
     *
     * - input must fit into 8 bits
     */
    function toInt8(int256 value) internal pure returns (int8 downcasted) {
        downcasted = int8(value);
        if (downcasted != value) {
            revert SafeCastOverflowedIntDowncast(8, value);
        }
    }

    /**
     * @dev Converts an unsigned uint256 into a signed int256.
     *
     * Requirements:
     *
     * - input must be less than or equal to maxInt256.
     */
    function toInt256(uint256 value) internal pure returns (int256) {
        // Note: Unsafe cast below is okay because `type(int256).max` is guaranteed to be positive
        if (value > uint256(type(int256).max)) {
            revert SafeCastOverflowedUintToInt(value);
        }
        return int256(value);
    }
}

// contracts/types/Timestamp.sol

type Timestamp is uint40;

error TimestampOverflow();
error TimestampUnderflow();

uint256 constant MAX_TIMESTAMP_VALUE = type(uint40).max;

using {lt_1 as <} for Timestamp global;
using {gt_1 as >} for Timestamp global;
using {gte_1 as >=} for Timestamp global;
using {lte_1 as <=} for Timestamp global;
using {eq_0 as ==} for Timestamp global;
using {notEq_0 as !=} for Timestamp global;

using {isZero} for Timestamp global;
using {isNotZero} for Timestamp global;
using {toSeconds_0} for Timestamp global;

// ---
// Comparison Ops
// ---

function lt_1(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) < Timestamp.unwrap(t2);
}

function gt_1(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) > Timestamp.unwrap(t2);
}

function gte_1(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) >= Timestamp.unwrap(t2);
}

function lte_1(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) <= Timestamp.unwrap(t2);
}

function eq_0(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) == Timestamp.unwrap(t2);
}

function notEq_0(Timestamp t1, Timestamp t2) pure returns (bool) {
    return !(t1 == t2);
}

function isZero(Timestamp t) pure returns (bool) {
    return Timestamp.unwrap(t) == 0;
}

function isNotZero(Timestamp t) pure returns (bool) {
    return Timestamp.unwrap(t) != 0;
}

// ---
// Conversion Ops
// ---

function toSeconds_0(Timestamp t) pure returns (uint256) {
    return Timestamp.unwrap(t);
}

uint256 constant MAX_VALUE_0 = type(uint40).max;

library Timestamps {
    Timestamp internal constant ZERO = Timestamp.wrap(0);

    Timestamp internal constant MIN = ZERO;
    Timestamp internal constant MAX = Timestamp.wrap(uint40(MAX_TIMESTAMP_VALUE));

    function max(Timestamp t1, Timestamp t2) internal pure returns (Timestamp) {
        return t1 > t2 ? t1 : t2;
    }

    function now() internal view returns (Timestamp res) {
        res = Timestamp.wrap(uint40(block.timestamp));
    }

    function from(uint256 value) internal pure returns (Timestamp res) {
        if (value > MAX_TIMESTAMP_VALUE) {
            revert TimestampOverflow();
        }
        return Timestamp.wrap(uint40(value));
    }
}

// contracts/types/Duration.sol

type Duration is uint32;

error DurationOverflow();
error DurationUnderflow();

// the max possible duration is ~ 106 years
uint256 constant MAX_VALUE_1 = type(uint32).max;

using {lt_2 as <} for Duration global;
using {lte_2 as <=} for Duration global;
using {gt_2 as >} for Duration global;
using {eq_1 as ==} for Duration global;
using {notEq_1 as !=} for Duration global;

using {plus_1 as +} for Duration global;
using {minus_1 as -} for Duration global;

using {addTo} for Duration global;
using {plusSeconds} for Duration global;
using {minusSeconds} for Duration global;
using {multipliedBy} for Duration global;
using {dividedBy} for Duration global;
using {toSeconds_1} for Duration global;

// ---
// Comparison Ops
// ---

function lt_2(Duration d1, Duration d2) pure returns (bool) {
    return Duration.unwrap(d1) < Duration.unwrap(d2);
}

function lte_2(Duration d1, Duration d2) pure returns (bool) {
    return Duration.unwrap(d1) <= Duration.unwrap(d2);
}

function gt_2(Duration d1, Duration d2) pure returns (bool) {
    return Duration.unwrap(d1) > Duration.unwrap(d2);
}

function eq_1(Duration d1, Duration d2) pure returns (bool) {
    return Duration.unwrap(d1) == Duration.unwrap(d2);
}

function notEq_1(Duration d1, Duration d2) pure returns (bool) {
    return !(d1 == d2);
}

// ---
// Arithmetic Operations
// ---

function plus_1(Duration d1, Duration d2) pure returns (Duration) {
    return toDuration(Duration.unwrap(d1) + Duration.unwrap(d2));
}

function minus_1(Duration d1, Duration d2) pure returns (Duration) {
    if (d1 < d2) {
        revert DurationUnderflow();
    }
    return Duration.wrap(Duration.unwrap(d1) - Duration.unwrap(d2));
}

function plusSeconds(Duration d, uint256 seconds_) pure returns (Duration) {
    return toDuration(Duration.unwrap(d) + seconds_);
}

function minusSeconds(Duration d, uint256 seconds_) pure returns (Duration) {
    uint256 durationValue = Duration.unwrap(d);
    if (durationValue < seconds_) {
        revert DurationUnderflow();
    }
    return Duration.wrap(uint32(durationValue - seconds_));
}

function dividedBy(Duration d, uint256 divisor) pure returns (Duration) {
    return Duration.wrap(uint32(Duration.unwrap(d) / divisor));
}

function multipliedBy(Duration d, uint256 multiplicand) pure returns (Duration) {
    return toDuration(Duration.unwrap(d) * multiplicand);
}

function addTo(Duration d, Timestamp t) pure returns (Timestamp) {
    return Timestamps.from(t.toSeconds_0() + d.toSeconds_1());
}

// ---
// Conversion Ops
// ---

function toDuration(uint256 value) pure returns (Duration) {
    if (value > MAX_VALUE_1) {
        revert DurationOverflow();
    }
    return Duration.wrap(uint32(value));
}

function toSeconds_1(Duration d) pure returns (uint256) {
    return Duration.unwrap(d);
}

library Durations {
    Duration internal constant ZERO = Duration.wrap(0);

    Duration internal constant MIN = ZERO;
    Duration internal constant MAX = Duration.wrap(uint32(MAX_VALUE_1));

    function from(uint256 seconds_) internal pure returns (Duration res) {
        res = toDuration(seconds_);
    }

    function between(Timestamp t1, Timestamp t2) internal pure returns (Duration res) {
        res = toDuration(t1.toSeconds_0() - t2.toSeconds_0());
    }
}

// contracts/types/ETHValue.sol

type ETHValue is uint128;

error ETHValueOverflow();
error ETHValueUnderflow();

using {plus_2 as +, minus_2 as -, lt_3 as <, gt_3 as >, eq_2 as ==, neq_1 as !=} for ETHValue global;
using {toUint256_0} for ETHValue global;
using {sendTo} for ETHValue global;

function sendTo(ETHValue value, address payable recipient) {
    Address.sendValue(recipient, value.toUint256_0());
}

function plus_2(ETHValue v1, ETHValue v2) pure returns (ETHValue) {
    return ETHValues.from(ETHValue.unwrap(v1) + ETHValue.unwrap(v2));
}

function minus_2(ETHValue v1, ETHValue v2) pure returns (ETHValue) {
    if (v1 < v2) {
        revert ETHValueUnderflow();
    }
    return ETHValues.from(ETHValue.unwrap(v1) - ETHValue.unwrap(v2));
}

function lt_3(ETHValue v1, ETHValue v2) pure returns (bool) {
    return ETHValue.unwrap(v1) < ETHValue.unwrap(v2);
}

function gt_3(ETHValue v1, ETHValue v2) pure returns (bool) {
    return ETHValue.unwrap(v1) > ETHValue.unwrap(v2);
}

function eq_2(ETHValue v1, ETHValue v2) pure returns (bool) {
    return ETHValue.unwrap(v1) == ETHValue.unwrap(v2);
}

function neq_1(ETHValue v1, ETHValue v2) pure returns (bool) {
    return ETHValue.unwrap(v1) != ETHValue.unwrap(v2);
}

function toUint256_0(ETHValue value) pure returns (uint256) {
    return ETHValue.unwrap(value);
}

library ETHValues {
    ETHValue internal constant ZERO = ETHValue.wrap(0);

    function from(uint256 value) internal pure returns (ETHValue) {
        if (value > type(uint128).max) {
            revert ETHValueOverflow();
        }
        return ETHValue.wrap(uint128(value));
    }

    function fromAddressBalance(address account) internal view returns (ETHValue) {
        return from(account.balance);
    }
}

// contracts/libraries/ExternalCalls.sol

struct ExternalCall {
    address target;
    uint96 value; // ~ 7.9 billion ETH
    bytes payload;
}

library ExternalCalls {
    function execute(
        ExternalCall[] memory calls,
        IExternalExecutor executor
    ) internal returns (bytes[] memory results) {
        uint256 callsCount = calls.length;
        results = new bytes[](callsCount);
        for (uint256 i = 0; i < callsCount; ++i) {
            results[i] = executor.execute(calls[i].target, calls[i].value, calls[i].payload);
        }
    }
}

// lib/openzeppelin-contracts/contracts/token/ERC721/IERC721.sol

// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC721/IERC721.sol)

/**
 * @dev Required interface of an ERC721 compliant contract.
 */
interface IERC721 is IERC165 {
    /**
     * @dev Emitted when `tokenId` token is transferred from `from` to `to`.
     */
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);

    /**
     * @dev Emitted when `owner` enables `approved` to manage the `tokenId` token.
     */
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);

    /**
     * @dev Emitted when `owner` enables or disables (`approved`) `operator` to manage all of its assets.
     */
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    /**
     * @dev Returns the number of tokens in ``owner``'s account.
     */
    function balanceOf(address owner) external view returns (uint256 balance);

    /**
     * @dev Returns the owner of the `tokenId` token.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function ownerOf(uint256 tokenId) external view returns (address owner);

    /**
     * @dev Safely transfers `tokenId` token from `from` to `to`.
     *
     * Requirements:
     *
     * - `from` cannot be the zero address.
     * - `to` cannot be the zero address.
     * - `tokenId` token must exist and be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this token by either {approve} or {setApprovalForAll}.
     * - If `to` refers to a smart contract, it must implement {IERC721Receiver-onERC721Received}, which is called upon
     *   a safe transfer.
     *
     * Emits a {Transfer} event.
     */
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes calldata data) external;

    /**
     * @dev Safely transfers `tokenId` token from `from` to `to`, checking first that contract recipients
     * are aware of the ERC721 protocol to prevent tokens from being forever locked.
     *
     * Requirements:
     *
     * - `from` cannot be the zero address.
     * - `to` cannot be the zero address.
     * - `tokenId` token must exist and be owned by `from`.
     * - If the caller is not `from`, it must have been allowed to move this token by either {approve} or
     *   {setApprovalForAll}.
     * - If `to` refers to a smart contract, it must implement {IERC721Receiver-onERC721Received}, which is called upon
     *   a safe transfer.
     *
     * Emits a {Transfer} event.
     */
    function safeTransferFrom(address from, address to, uint256 tokenId) external;

    /**
     * @dev Transfers `tokenId` token from `from` to `to`.
     *
     * WARNING: Note that the caller is responsible to confirm that the recipient is capable of receiving ERC721
     * or else they may be permanently lost. Usage of {safeTransferFrom} prevents loss, though the caller must
     * understand this adds an external call which potentially creates a reentrancy vulnerability.
     *
     * Requirements:
     *
     * - `from` cannot be the zero address.
     * - `to` cannot be the zero address.
     * - `tokenId` token must be owned by `from`.
     * - If the caller is not `from`, it must be approved to move this token by either {approve} or {setApprovalForAll}.
     *
     * Emits a {Transfer} event.
     */
    function transferFrom(address from, address to, uint256 tokenId) external;

    /**
     * @dev Gives permission to `to` to transfer `tokenId` token to another account.
     * The approval is cleared when the token is transferred.
     *
     * Only a single account can be approved at a time, so approving the zero address clears previous approvals.
     *
     * Requirements:
     *
     * - The caller must own the token or be an approved operator.
     * - `tokenId` must exist.
     *
     * Emits an {Approval} event.
     */
    function approve(address to, uint256 tokenId) external;

    /**
     * @dev Approve or remove `operator` as an operator for the caller.
     * Operators can call {transferFrom} or {safeTransferFrom} for any token owned by the caller.
     *
     * Requirements:
     *
     * - The `operator` cannot be the address zero.
     *
     * Emits an {ApprovalForAll} event.
     */
    function setApprovalForAll(address operator, bool approved) external;

    /**
     * @dev Returns the account approved for `tokenId` token.
     *
     * Requirements:
     *
     * - `tokenId` must exist.
     */
    function getApproved(uint256 tokenId) external view returns (address operator);

    /**
     * @dev Returns if the `operator` is allowed to manage all of the assets of `owner`.
     *
     * See {setApprovalForAll}
     */
    function isApprovedForAll(address owner, address operator) external view returns (bool);
}

// contracts/interfaces/IStETH.sol

interface IStETH is IERC20 {
    function getSharesByPooledEth(uint256 ethAmount) external view returns (uint256);

    function getPooledEthByShares(uint256 sharesAmount) external view returns (uint256);

    function transferShares(address to, uint256 amount) external;
    function transferSharesFrom(
        address _sender,
        address _recipient,
        uint256 _sharesAmount
    ) external returns (uint256);
}

// contracts/interfaces/IWstETH.sol

interface IWstETH is IERC20 {
    function wrap(uint256 stETHAmount) external returns (uint256);
    function unwrap(uint256 wstETHAmount) external returns (uint256);
    function getStETHByWstETH(uint256 wstethAmount) external view returns (uint256);
}

// contracts/libraries/EscrowState.sol

/// @notice The state of Escrow representing the current set of actions allowed to be called
///         on the Escrow instance.
/// @param NotInitialized The default (uninitialized) state of the Escrow contract. Only the master
///        copy of the Escrow contract is expected to be in this state.
/// @param SignallingEscrow In this state, the Escrow contract functions as an on-chain oracle for measuring stakers' disagreement
///        with DAO decisions. Users are allowed to lock and unlock funds in the Escrow contract in this state.
/// @param RageQuitEscrow The final state of the Escrow contract. In this state, the Escrow instance acts as an accumulator
///        for withdrawn funds locked during the VetoSignalling phase.
enum EState {
    NotInitialized,
    SignallingEscrow,
    RageQuitEscrow
}

/// @notice Represents the logic to manipulate the state of the Escrow
library EscrowState {
    // ---
    // Errors
    // ---

    error ClaimingIsFinished();
    error UnexpectedState(EState value);
    error RageQuitExtraTimelockNotStarted();
    error WithdrawalsTimelockNotPassed();
    error BatchesCreationNotInProgress();

    // ---
    // Events
    // ---

    event RageQuitTimelockStarted();
    event EscrowStateChanged(EState from, EState to);
    event RageQuitStarted(Duration rageQuitExtensionDelay, Duration rageQuitWithdrawalsTimelock);
    event MinAssetsLockDurationSet(Duration newAssetsLockDuration);

    /// @notice Stores the context of the state of the Escrow instance
    /// @param state The current state of the Escrow instance
    /// @param minAssetsLockDuration The minimum time required to pass before tokens can be unlocked from the Escrow
    ///        contract instance
    /// @param rageQuitExtensionDelay The period of time that starts after all withdrawal batches are formed, which delays
    ///        the exit from the RageQuit state of the DualGovernance. The main purpose of the rage quit extension delay is to provide
    ///        enough time for users who locked their unstETH to claim it.
    struct Context {
        /// @dev slot0: [0..7]
        EState state;
        /// @dev slot0: [8..39]
        Duration minAssetsLockDuration;
        /// @dev slot0: [40..71]
        Duration rageQuitExtensionDelay;
        /// @dev slot0: [72..111]
        Timestamp rageQuitExtensionDelayStartedAt;
        /// @dev slot0: [112..143]
        Duration rageQuitWithdrawalsTimelock;
    }

    function initialize(Context storage self, Duration minAssetsLockDuration) internal {
        _checkState(self, EState.NotInitialized);
        _setState(self, EState.SignallingEscrow);
        _setMinAssetsLockDuration(self, minAssetsLockDuration);
    }

    function startRageQuit(
        Context storage self,
        Duration rageQuitExtensionDelay,
        Duration rageQuitWithdrawalsTimelock
    ) internal {
        _checkState(self, EState.SignallingEscrow);
        _setState(self, EState.RageQuitEscrow);
        self.rageQuitExtensionDelay = rageQuitExtensionDelay;
        self.rageQuitWithdrawalsTimelock = rageQuitWithdrawalsTimelock;
        emit RageQuitStarted(rageQuitExtensionDelay, rageQuitWithdrawalsTimelock);
    }

    function startRageQuitExtensionDelay(Context storage self) internal {
        self.rageQuitExtensionDelayStartedAt = Timestamps.now();
        emit RageQuitTimelockStarted();
    }

    function setMinAssetsLockDuration(Context storage self, Duration newMinAssetsLockDuration) internal {
        if (self.minAssetsLockDuration == newMinAssetsLockDuration) {
            return;
        }
        _setMinAssetsLockDuration(self, newMinAssetsLockDuration);
    }

    // ---
    // Checks
    // ---

    function checkSignallingEscrow(Context storage self) internal view {
        _checkState(self, EState.SignallingEscrow);
    }

    function checkRageQuitEscrow(Context storage self) internal view {
        _checkState(self, EState.RageQuitEscrow);
    }

    function checkBatchesClaimingInProgress(Context storage self) internal view {
        if (!self.rageQuitExtensionDelayStartedAt.isZero()) {
            revert ClaimingIsFinished();
        }
    }

    function checkWithdrawalsTimelockPassed(Context storage self) internal view {
        if (self.rageQuitExtensionDelayStartedAt.isZero()) {
            revert RageQuitExtraTimelockNotStarted();
        }
        Duration withdrawalsTimelock = self.rageQuitExtensionDelay + self.rageQuitWithdrawalsTimelock;
        if (Timestamps.now() <= withdrawalsTimelock.addTo(self.rageQuitExtensionDelayStartedAt)) {
            revert WithdrawalsTimelockNotPassed();
        }
    }

    // ---
    // Getters
    // ---
    function isRageQuitExtensionDelayStarted(Context storage self) internal view returns (bool) {
        return self.rageQuitExtensionDelayStartedAt.isNotZero();
    }

    function isRageQuitExtensionDelayPassed(Context storage self) internal view returns (bool) {
        Timestamp rageQuitExtensionDelayStartedAt = self.rageQuitExtensionDelayStartedAt;
        return rageQuitExtensionDelayStartedAt.isNotZero()
            && Timestamps.now() > self.rageQuitExtensionDelay.addTo(rageQuitExtensionDelayStartedAt);
    }

    function isRageQuitEscrow(Context storage self) internal view returns (bool) {
        return self.state == EState.RageQuitEscrow;
    }

    // ---
    // Private Methods
    // ---

    function _checkState(Context storage self, EState state) private view {
        if (self.state != state) {
            revert UnexpectedState(state);
        }
    }

    function _setState(Context storage self, EState newState) private {
        EState prevState = self.state;
        self.state = newState;
        emit EscrowStateChanged(prevState, newState);
    }

    function _setMinAssetsLockDuration(Context storage self, Duration newMinAssetsLockDuration) private {
        self.minAssetsLockDuration = newMinAssetsLockDuration;
        emit MinAssetsLockDurationSet(newMinAssetsLockDuration);
    }
}

// lib/openzeppelin-contracts/contracts/interfaces/IERC721.sol

// OpenZeppelin Contracts (last updated v5.0.0) (interfaces/IERC721.sol)

// contracts/interfaces/IGovernance.sol

interface IGovernance {
    function submitProposal(ExternalCall[] calldata calls) external returns (uint256 proposalId);
    function scheduleProposal(uint256 proposalId) external;
    function cancelAllPendingProposals() external;

    function canScheduleProposal(uint256 proposalId) external view returns (bool);
}

// contracts/types/SharesValue.sol

type SharesValue is uint128;

error SharesValueOverflow();

using {plus_3 as +, minus_3 as -, eq_3 as ==, lt_4 as <} for SharesValue global;
using {toUint256_1} for SharesValue global;

function plus_3(SharesValue v1, SharesValue v2) pure returns (SharesValue) {
    return SharesValue.wrap(SharesValue.unwrap(v1) + SharesValue.unwrap(v2));
}

function minus_3(SharesValue v1, SharesValue v2) pure returns (SharesValue) {
    return SharesValue.wrap(SharesValue.unwrap(v1) - SharesValue.unwrap(v2));
}

function lt_4(SharesValue v1, SharesValue v2) pure returns (bool) {
    return SharesValue.unwrap(v1) < SharesValue.unwrap(v2);
}

function eq_3(SharesValue v1, SharesValue v2) pure returns (bool) {
    return SharesValue.unwrap(v1) == SharesValue.unwrap(v2);
}

function toUint256_1(SharesValue v) pure returns (uint256) {
    return SharesValue.unwrap(v);
}

library SharesValues {
    SharesValue internal constant ZERO = SharesValue.wrap(0);

    function from(uint256 value) internal pure returns (SharesValue) {
        if (value > type(uint128).max) {
            revert SharesValueOverflow();
        }
        return SharesValue.wrap(uint128(value));
    }

    function calcETHValue(
        ETHValue totalPooled,
        SharesValue share,
        SharesValue total
    ) internal pure returns (ETHValue) {
        return ETHValues.from(totalPooled.toUint256_0() * share.toUint256_1() / total.toUint256_1());
    }
}

// contracts/libraries/WithdrawalBatchesQueue.sol

/// @notice The state of the WithdrawalBatchesQueue
/// @param Empty The initial (uninitialized) state of the WithdrawalBatchesQueue
/// @param Opened In this state, the WithdrawalBatchesQueue allows the addition of new batches of unstETH ids
/// @param Closed The terminal state of the queue. In this state, the addition of new batches is forbidden
enum WBState {
    Absent,
    Opened,
    Closed
}

/// @title WithdrawalsBatchesQueue
/// @dev A library for managing a queue of withdrawal batches.
library WithdrawalsBatchesQueue {
    // ---
    // Errors
    // ---

    error EmptyBatch();
    error InvalidUnstETHIdsSequence();
    error NotAllBatchesClaimed(uint256 total, uint256 claimed);
    error InvalidWithdrawalsBatchesQueueState(WBState actual);
    error WithdrawalBatchesQueueIsInAbsentState();
    error WithdrawalBatchesQueueIsNotInOpenedState();
    error WithdrawalBatchesQueueIsNotInAbsentState();

    // ---
    // Events
    // ---

    event WithdrawalBatchesQueueClosed();
    event UnstETHIdsAdded(uint256[] unstETHIds);
    event UnstETHIdsClaimed(uint256[] unstETHIds);
    event WithdrawalBatchesQueueOpened(uint256 boundaryUnstETHId);

    // ---
    // Data types
    // ---

    /// @notice Represents a sequential batch of unstETH ids
    /// @param firstUnstETHId The id of the first unstETH in the batch
    /// @param lastUnstETHId The id of the last unstETH in the batch
    /// @dev If the batch contains only one item, firstUnstETHId == lastUnstETHId
    struct SequentialBatch {
        /// @dev slot0: [0..255]
        uint256 firstUnstETHId;
        /// @dev slot1: [0..255]
        uint256 lastUnstETHId;
    }

    /// @notice Holds the meta-information about the queue and the claiming process
    /// @param state The current state of the WithdrawalQueue
    /// @param lastClaimedBatchIndex The index of the batch containing the id of the last claimed unstETH NFT
    /// @param lastClaimedUnstETHIdIndex The index of the last claimed unstETH id in the batch with index `lastClaimedBatchIndex`
    /// @param totalUnstETHCount The total number of unstETH ids in the batches
    /// @param totalUnstETHClaimed The total number of unstETH ids that have been marked as claimed
    struct QueueInfo {
        /// @dev slot0: [0..7]
        WBState state;
        /// @dev slot0: [8..63]
        uint56 lastClaimedBatchIndex;
        /// @dev slot0: [64..127]
        uint64 lastClaimedUnstETHIdIndex;
        /// @dev slot0: [128..191]
        uint64 totalUnstETHIdsCount;
        /// @dev slot0: [192..255]
        uint64 totalUnstETHIdsClaimed;
    }

    /// @notice The context of the WithdrawalsBatchesQueue library
    /// @param info The meta info of the queue
    /// @param batches The list of the withdrawal batches
    struct Context {
        /// @dev slot0: [0..255]
        QueueInfo info;
        /// @dev slot1: [0..255] - array length + 2 slots for each item
        SequentialBatch[] batches;
    }

    // ---
    // Main Functionality
    // ---

    /// @notice Opens the WithdrawalsBatchesQueue, allowing batches to be added. Adds an empty batch as a stub.
    /// @param self The context of the WithdrawalsBatchesQueue
    /// @param boundaryUnstETHId The id of the unstETH NFT which is used as the boundary value for the withdrawal queue.
    /// `boundaryUnstETHId` value is used as a lower bound for the adding unstETH ids
    function open(Context storage self, uint256 boundaryUnstETHId) internal {
        if (self.info.state != WBState.Absent) {
            revert WithdrawalBatchesQueueIsNotInAbsentState();
        }

        self.info.state = WBState.Opened;

        /// @dev add the boundary UnstETH element into the queue, which will be used as the last unstETH id
        /// when the queue is empty. This element doesn't used during the claiming of the batches created
        /// via addUnstETHIds() method and always allocates single batch
        self.batches.push(SequentialBatch({firstUnstETHId: boundaryUnstETHId, lastUnstETHId: boundaryUnstETHId}));
        emit WithdrawalBatchesQueueOpened(boundaryUnstETHId);
    }

    /// @dev Adds new unstETHIds to the WithdrawalsBatchesQueue.
    /// @param self The WithdrawalsBatchesQueue context.
    /// @param unstETHIds The array of unstETH that have been added.
    function addUnstETHIds(Context storage self, uint256[] memory unstETHIds) internal {
        _checkInOpenedState(self);

        uint256 unstETHIdsCount = unstETHIds.length;

        if (unstETHIdsCount == 0) {
            revert EmptyBatch();
        }

        // before creating the batch, assert that the unstETHIds is sequential
        for (uint256 i = 0; i < unstETHIdsCount - 1; ++i) {
            assert(unstETHIds[i + 1] == unstETHIds[i] + 1);
        }

        uint256 firstAddingUnstETHId = unstETHIds[0];
        uint256 lastAddingUnstETHId = unstETHIds[unstETHIdsCount - 1];

        uint256 lastBatchIndex = self.batches.length - 1;
        SequentialBatch memory lastWithdrawalsBatch = self.batches[lastBatchIndex];

        if (firstAddingUnstETHId <= lastWithdrawalsBatch.lastUnstETHId) {
            revert InvalidUnstETHIdsSequence();
        } else if (firstAddingUnstETHId == lastWithdrawalsBatch.lastUnstETHId + 1 && lastBatchIndex != 0) {
            /// @dev this option is allowed only when used not the seed batch id
            self.batches[lastBatchIndex].lastUnstETHId = lastAddingUnstETHId;
        } else {
            self.batches.push(
                SequentialBatch({firstUnstETHId: firstAddingUnstETHId, lastUnstETHId: lastAddingUnstETHId})
            );
        }

        /// @dev theoretically here may happen math overflow, when the total unstETH count exceeds the capacity of
        /// the uint64 type, BUT in reality it's not possible if the system works properly
        self.info.totalUnstETHIdsCount += SafeCast.toUint64(unstETHIdsCount);
        emit UnstETHIdsAdded(unstETHIds);
    }

    /// @dev Forms the next batch of unstETHs for claiming.
    /// @param self The WithdrawalsBatchesQueue context.
    /// @param maxUnstETHIdsCount The maximum number of unstETHIds to be claimed.
    /// @return unstETHIds The array of claimed unstETHIds.
    function claimNextBatch(
        Context storage self,
        uint256 maxUnstETHIdsCount
    ) internal returns (uint256[] memory unstETHIds) {
        if (self.info.totalUnstETHIdsClaimed == self.info.totalUnstETHIdsCount) {
            revert EmptyBatch();
        }
        (unstETHIds, self.info) = _getNextClaimableUnstETHIds(self, maxUnstETHIdsCount);
        emit UnstETHIdsClaimed(unstETHIds);
    }

    /// @notice Closes the WithdrawalsBatchesQueue, preventing further batch additions
    /// @param self The context of the WithdrawalsBatchesQueue
    function close(Context storage self) internal {
        _checkInOpenedState(self);
        self.info.state = WBState.Closed;
        emit WithdrawalBatchesQueueClosed();
    }

    // ---
    // Getters
    // ---

    /// @dev Calculates the request amounts based on the given parameters.
    /// @param minRequestAmount The minimum request amount.
    /// @param maxRequestAmount The maximum request amount.
    /// @param remainingAmount The remaining amount to be requested.
    /// @return requestAmounts An array of request amounts.
    function calcRequestAmounts(
        uint256 minRequestAmount,
        uint256 maxRequestAmount,
        uint256 remainingAmount
    ) internal pure returns (uint256[] memory requestAmounts) {
        uint256 requestsCount = remainingAmount / maxRequestAmount;
        // last request amount will be equal to zero when it's multiple requestAmount
        // when it's in the range [0, minRequestAmount) - it will not be included in the result
        uint256 lastRequestAmount = remainingAmount - requestsCount * maxRequestAmount;
        if (lastRequestAmount >= minRequestAmount) {
            requestsCount += 1;
        }

        requestAmounts = new uint256[](requestsCount);
        for (uint256 i = 0; i < requestsCount; ++i) {
            requestAmounts[i] = maxRequestAmount;
        }

        if (lastRequestAmount >= minRequestAmount) {
            requestAmounts[requestsCount - 1] = lastRequestAmount;
        }
    }

    /// @dev Retrieves the next batch of unstETHIds that can be claimed from the WithdrawalsBatchesQueue.
    /// @param self The WithdrawalsBatchesQueue context.
    /// @param limit The maximum number of unstETHIds to be retrieved.
    /// @return unstETHIds The array of next claimable unstETHIds.
    function getNextWithdrawalsBatches(
        Context storage self,
        uint256 limit
    ) internal view returns (uint256[] memory unstETHIds) {
        (unstETHIds,) = _getNextClaimableUnstETHIds(self, limit);
    }

    /// @dev Retrieves the id of the boundary unstETH id. Reverts when the queue is in Absent context.
    /// @param self The WithdrawalsBatchesQueue context.
    /// @return boundaryUnstETHId The id of the boundary unstETH.
    function getBoundaryUnstETHId(Context storage self) internal view returns (uint256) {
        _checkNotInAbsentState(self);
        return self.batches[0].firstUnstETHId;
    }

    /// @dev Retrieves the total count of the unstETH ids added in the queue.
    /// @param self The WithdrawalsBatchesQueue context.
    /// @return totalUnstETHIdsCount The total count of the unstETH ids.
    function getTotalUnstETHIdsCount(Context storage self) internal view returns (uint256) {
        return self.info.totalUnstETHIdsCount;
    }

    /// @dev Retrieves the total unclaimed unstETH ids count.
    /// @param self The WithdrawalsBatchesQueue context.
    /// @return totalUnclaimedUnstETHIdsCount The total count of unclaimed unstETH ids
    function getTotalUnclaimedUnstETHIdsCount(Context storage self) internal view returns (uint256) {
        return self.info.totalUnstETHIdsCount - self.info.totalUnstETHIdsClaimed;
    }

    /// @dev Returns the id of the last claimed UnstETH. When the queue is empty, returns 0
    /// @param self The WithdrawalsBatchesQueue context.
    /// @return lastClaimedUnstETHId The id of the lastClaimedUnstETHId or 0 when the queue is empty
    function getLastClaimedOrBoundaryUnstETHId(Context storage self) internal view returns (uint256) {
        _checkNotInAbsentState(self);
        QueueInfo memory info = self.info;
        return self.batches[info.lastClaimedBatchIndex].firstUnstETHId + info.lastClaimedUnstETHIdIndex;
    }

    /// @dev Returns if all unstETH ids in the queue have been claimed
    /// @param self The WithdrawalsBatchesQueue context.
    /// @return isAllBatchesClaimed Equals true if all unstETHs have been claimed, false otherwise.
    function isAllBatchesClaimed(Context storage self) internal view returns (bool) {
        QueueInfo memory info = self.info;
        return info.totalUnstETHIdsClaimed == info.totalUnstETHIdsCount;
    }

    /// @dev Checks if the WithdrawalsBatchesQueue is closed.
    /// @param self The WithdrawalsBatchesQueue context.
    /// @return isClosed_ True if the WithdrawalsBatchesQueue is closed, false otherwise.
    function isClosed(Context storage self) internal view returns (bool isClosed_) {
        isClosed_ = self.info.state == WBState.Closed;
    }

    // ---
    // Helper Methods
    // ---

    /// @dev Retrieves the next claimable unstETHIds from the WithdrawalsBatchesQueue.
    /// @param self The WithdrawalsBatchesQueue context.
    /// @param maxUnstETHIdsCount The maximum number of unstETHIds to be retrieved.
    /// @return unstETHIds The array of next claimable unstETHIds.
    /// @return info The updated QueueIndex of the last claimed unstETHId.
    function _getNextClaimableUnstETHIds(
        Context storage self,
        uint256 maxUnstETHIdsCount
    ) private view returns (uint256[] memory unstETHIds, QueueInfo memory info) {
        info = self.info;
        uint256 unstETHIdsCount = Math.min(info.totalUnstETHIdsCount - info.totalUnstETHIdsClaimed, maxUnstETHIdsCount);

        unstETHIds = new uint256[](unstETHIdsCount);
        SequentialBatch memory currentBatch = self.batches[info.lastClaimedBatchIndex];

        for (uint256 i = 0; i < unstETHIdsCount; ++i) {
            info.lastClaimedUnstETHIdIndex += 1;
            uint256 unstETHIdsCountInTheBatch = currentBatch.lastUnstETHId - currentBatch.firstUnstETHId + 1;
            if (unstETHIdsCountInTheBatch == info.lastClaimedUnstETHIdIndex) {
                info.lastClaimedBatchIndex += 1;
                info.lastClaimedUnstETHIdIndex = 0;
                currentBatch = self.batches[info.lastClaimedBatchIndex];
            }
            unstETHIds[i] = currentBatch.firstUnstETHId + info.lastClaimedUnstETHIdIndex;
        }
        info.totalUnstETHIdsClaimed += SafeCast.toUint64(unstETHIdsCount);
    }

    /// @dev Checks the queue not in the Absent state.
    /// @param self The WithdrawalsBatchesQueue context.
    function _checkNotInAbsentState(Context storage self) private view {
        if (self.info.state == WBState.Absent) {
            revert WithdrawalBatchesQueueIsInAbsentState();
        }
    }

    /// @dev Checks the queue in the Opened state.
    /// @param self The WithdrawalsBatchesQueue context.
    function _checkInOpenedState(Context storage self) private view {
        if (self.info.state != WBState.Opened) {
            revert WithdrawalBatchesQueueIsNotInOpenedState();
        }
    }
}

// contracts/interfaces/IDualGovernance.sol

interface IDualGovernance is IGovernance {
    function activateNextState() external;

    function resealSealable(address sealables) external;

    function tiebreakerScheduleProposal(uint256 proposalId) external;
    function tiebreakerResumeSealable(address sealable) external;
}

// contracts/interfaces/IEscrow.sol

interface IEscrow {
    function initialize(Duration minAssetsLockDuration) external;

    function startRageQuit(Duration rageQuitExtraTimelock, Duration rageQuitWithdrawalsTimelock) external;

    function isRageQuitFinalized() external view returns (bool);
    function getRageQuitSupport() external view returns (PercentD16 rageQuitSupport);
    function setMinAssetsLockDuration(Duration newMinAssetsLockDuration) external;
}

// contracts/interfaces/IWithdrawalQueue.sol

struct WithdrawalRequestStatus {
    uint256 amountOfStETH;
    uint256 amountOfShares;
    address owner;
    uint256 timestamp;
    bool isFinalized;
    bool isClaimed;
}

interface IWithdrawalQueue is IERC721 {
    function MIN_STETH_WITHDRAWAL_AMOUNT() external view returns (uint256);
    function MAX_STETH_WITHDRAWAL_AMOUNT() external view returns (uint256);

    function claimWithdrawals(uint256[] calldata requestIds, uint256[] calldata hints) external;

    function transferFrom(address from, address to, uint256 requestId) external;

    function getLastRequestId() external view returns (uint256);
    function getLastFinalizedRequestId() external view returns (uint256);

    function getWithdrawalStatus(uint256[] calldata _requestIds)
        external
        view
        returns (WithdrawalRequestStatus[] memory statuses);

    /// @notice Returns amount of ether available for claim for each provided request id
    /// @param _requestIds array of request ids
    /// @param _hints checkpoint hints. can be found with `findCheckpointHints(_requestIds, 1, getLastCheckpointIndex())`
    /// @return claimableEthValues amount of claimable ether for each request, amount is equal to 0 if request
    ///  is not finalized or already claimed
    function getClaimableEther(
        uint256[] calldata _requestIds,
        uint256[] calldata _hints
    ) external view returns (uint256[] memory claimableEthValues);

    function findCheckpointHints(
        uint256[] calldata _requestIds,
        uint256 _firstIndex,
        uint256 _lastIndex
    ) external view returns (uint256[] memory hintIds);
    function getLastCheckpointIndex() external view returns (uint256);

    function requestWithdrawals(
        uint256[] calldata _amounts,
        address _owner
    ) external returns (uint256[] memory requestIds);
}

// contracts/libraries/AssetsAccounting.sol

/// @notice Tracks the stETH and unstETH tokens associated with users
/// @param stETHLockedShares Total number of stETH shares held by the user
/// @param unstETHLockedShares Total number of shares contained in the unstETH NFTs held by the user
/// @param lastAssetsLockTimestamp Timestamp of the most recent lock of stETH shares or unstETH NFTs
/// @param unstETHIds List of unstETH ids locked by the user
struct HolderAssets {
    /// @dev slot0: [0..39]
    Timestamp lastAssetsLockTimestamp;
    /// @dev slot0: [40..167]
    SharesValue stETHLockedShares;
    /// @dev slot1: [0..127]
    SharesValue unstETHLockedShares;
    /// @dev slot2: [0..255] - the length of the array + each item occupies 1 slot
    uint256[] unstETHIds;
}

/// @notice Tracks the unfinalized shares and finalized ETH amount of unstETH NFTs
/// @param unfinalizedShares Total number of unfinalized unstETH shares
/// @param finalizedETH Total amount of ETH claimable from finalized unstETH
struct UnstETHAccounting {
    /// @dev slot0: [0..127]
    SharesValue unfinalizedShares;
    /// @dev slot1: [128..255]
    ETHValue finalizedETH;
}

/// @notice Tracks the locked shares and claimed ETH amounts
/// @param lockedShares Total number of accounted stETH shares
/// @param claimedETH Total amount of ETH received from claiming the locked stETH shares
struct StETHAccounting {
    /// @dev slot0: [0..127]
    SharesValue lockedShares;
    /// @dev slot0: [128..255]
    ETHValue claimedETH;
}

/// @notice Represents the state of an accounted WithdrawalRequest
/// @param NotLocked Indicates the default value of the unstETH record, meaning it was not accounted as locked or
///        was unlocked by the account that previously locked it
/// @param Locked Indicates the unstETH record was accounted as locked
/// @param Finalized Indicates the unstETH record was marked as finalized
/// @param Claimed Indicates the unstETH record was claimed
/// @param Withdrawn Indicates the unstETH record was withdrawn after a successful claim
enum UnstETHRecordStatus {
    NotLocked,
    Locked,
    Finalized,
    Claimed,
    Withdrawn
}

/// @notice Stores information about an accounted unstETH NFT
/// @param state The current state of the unstETH record. Refer to `UnstETHRecordStatus` for details.
/// @param index The one-based index of the unstETH record in the `UnstETHAccounting.unstETHIds` array
/// @param lockedBy The address of the account that locked the unstETH
/// @param shares The amount of shares contained in the unstETH
/// @param claimableAmount The amount of claimable ETH contained in the unstETH. This value is 0
///        until the NFT is marked as finalized or claimed.
struct UnstETHRecord {
    /// @dev slot 0: [0..7]
    UnstETHRecordStatus status;
    /// @dev slot 0: [8..39]
    IndexOneBased index;
    /// @dev slot 0: [40..199]
    address lockedBy;
    /// @dev slot 1: [0..127]
    SharesValue shares;
    /// @dev slot 1: [128..255]
    ETHValue claimableAmount;
}

/// @notice Provides functionality for accounting user stETH and unstETH tokens
///         locked in the Escrow contract
library AssetsAccounting {
    /// @notice The context of the AssetsAccounting library
    /// @param stETHTotals The total number of shares and the amount of stETH locked by users
    /// @param unstETHTotals The total number of shares and the amount of unstETH locked by users
    /// @param assets Mapping to store information about the assets locked by each user
    /// @param unstETHRecords Mapping to track the state of the locked unstETH ids
    struct Context {
        /// @dev slot0: [0..255]
        StETHAccounting stETHTotals;
        /// @dev slot1: [0..255]
        UnstETHAccounting unstETHTotals;
        /// @dev slot2: [0..255] empty slot for mapping track in the storage
        mapping(address account => HolderAssets) assets;
        /// @dev slot3: [0..255] empty slot for mapping track in the storage
        mapping(uint256 unstETHId => UnstETHRecord) unstETHRecords;
    }

    // ---
    // Events
    // ---

    event ETHWithdrawn(address indexed holder, SharesValue shares, ETHValue value);
    event StETHSharesLocked(address indexed holder, SharesValue shares);
    event StETHSharesUnlocked(address indexed holder, SharesValue shares);
    event UnstETHFinalized(uint256[] ids, SharesValue finalizedSharesIncrement, ETHValue finalizedAmountIncrement);
    event UnstETHUnlocked(
        address indexed holder, uint256[] ids, SharesValue finalizedSharesIncrement, ETHValue finalizedAmountIncrement
    );
    event UnstETHLocked(address indexed holder, uint256[] ids, SharesValue shares);
    event UnstETHClaimed(uint256[] unstETHIds, ETHValue totalAmountClaimed);
    event UnstETHWithdrawn(uint256[] unstETHIds, ETHValue amountWithdrawn);

    event ETHClaimed(ETHValue amount);

    // ---
    // Errors
    // ---

    error InvalidSharesValue(SharesValue value);
    error InvalidUnstETHStatus(uint256 unstETHId, UnstETHRecordStatus status);
    error InvalidUnstETHHolder(uint256 unstETHId, address actual, address expected);
    error MinAssetsLockDurationNotPassed(Timestamp unlockTimelockExpiresAt);
    error InvalidClaimableAmount(uint256 unstETHId, ETHValue expected, ETHValue actual);

    // ---
    // stETH shares operations accounting
    // ---

    function accountStETHSharesLock(Context storage self, address holder, SharesValue shares) internal {
        _checkNonZeroShares(shares);
        self.stETHTotals.lockedShares = self.stETHTotals.lockedShares + shares;
        HolderAssets storage assets = self.assets[holder];
        assets.stETHLockedShares = assets.stETHLockedShares + shares;
        assets.lastAssetsLockTimestamp = Timestamps.now();
        emit StETHSharesLocked(holder, shares);
    }

    function accountStETHSharesUnlock(Context storage self, address holder) internal returns (SharesValue shares) {
        shares = self.assets[holder].stETHLockedShares;
        accountStETHSharesUnlock(self, holder, shares);
    }

    function accountStETHSharesUnlock(Context storage self, address holder, SharesValue shares) internal {
        _checkNonZeroShares(shares);

        HolderAssets storage assets = self.assets[holder];
        if (assets.stETHLockedShares < shares) {
            revert InvalidSharesValue(shares);
        }

        self.stETHTotals.lockedShares = self.stETHTotals.lockedShares - shares;
        assets.stETHLockedShares = assets.stETHLockedShares - shares;
        emit StETHSharesUnlocked(holder, shares);
    }

    function accountStETHSharesWithdraw(
        Context storage self,
        address holder
    ) internal returns (ETHValue ethWithdrawn) {
        HolderAssets storage assets = self.assets[holder];
        SharesValue stETHSharesToWithdraw = assets.stETHLockedShares;

        _checkNonZeroShares(stETHSharesToWithdraw);

        assets.stETHLockedShares = SharesValues.ZERO;
        ethWithdrawn =
            SharesValues.calcETHValue(self.stETHTotals.claimedETH, stETHSharesToWithdraw, self.stETHTotals.lockedShares);

        emit ETHWithdrawn(holder, stETHSharesToWithdraw, ethWithdrawn);
    }

    function accountClaimedStETH(Context storage self, ETHValue amount) internal {
        self.stETHTotals.claimedETH = self.stETHTotals.claimedETH + amount;
        emit ETHClaimed(amount);
    }

    // ---
    // unstETH operations accounting
    // ---

    function accountUnstETHLock(
        Context storage self,
        address holder,
        uint256[] memory unstETHIds,
        WithdrawalRequestStatus[] memory statuses
    ) internal {
        assert(unstETHIds.length == statuses.length);

        SharesValue totalUnstETHLocked;
        uint256 unstETHcount = unstETHIds.length;
        for (uint256 i = 0; i < unstETHcount; ++i) {
            totalUnstETHLocked = totalUnstETHLocked + _addUnstETHRecord(self, holder, unstETHIds[i], statuses[i]);
        }
        self.assets[holder].lastAssetsLockTimestamp = Timestamps.now();
        self.assets[holder].unstETHLockedShares = self.assets[holder].unstETHLockedShares + totalUnstETHLocked;
        self.unstETHTotals.unfinalizedShares = self.unstETHTotals.unfinalizedShares + totalUnstETHLocked;

        emit UnstETHLocked(holder, unstETHIds, totalUnstETHLocked);
    }

    function accountUnstETHUnlock(Context storage self, address holder, uint256[] memory unstETHIds) internal {
        SharesValue totalSharesUnlocked;
        SharesValue totalFinalizedSharesUnlocked;
        ETHValue totalFinalizedAmountUnlocked;

        uint256 unstETHIdsCount = unstETHIds.length;
        for (uint256 i = 0; i < unstETHIdsCount; ++i) {
            (SharesValue sharesUnlocked, ETHValue finalizedAmountUnlocked) =
                _removeUnstETHRecord(self, holder, unstETHIds[i]);
            if (finalizedAmountUnlocked > ETHValues.ZERO) {
                totalFinalizedAmountUnlocked = totalFinalizedAmountUnlocked + finalizedAmountUnlocked;
                totalFinalizedSharesUnlocked = totalFinalizedSharesUnlocked + sharesUnlocked;
            }
            totalSharesUnlocked = totalSharesUnlocked + sharesUnlocked;
        }
        self.assets[holder].unstETHLockedShares = self.assets[holder].unstETHLockedShares - totalSharesUnlocked;
        self.unstETHTotals.finalizedETH = self.unstETHTotals.finalizedETH - totalFinalizedAmountUnlocked;
        self.unstETHTotals.unfinalizedShares =
            self.unstETHTotals.unfinalizedShares - (totalSharesUnlocked - totalFinalizedSharesUnlocked);

        emit UnstETHUnlocked(holder, unstETHIds, totalSharesUnlocked, totalFinalizedAmountUnlocked);
    }

    function accountUnstETHFinalized(
        Context storage self,
        uint256[] memory unstETHIds,
        uint256[] memory claimableAmounts
    ) internal {
        assert(claimableAmounts.length == unstETHIds.length);

        ETHValue totalAmountFinalized;
        SharesValue totalSharesFinalized;

        uint256 unstETHIdsCount = unstETHIds.length;
        for (uint256 i = 0; i < unstETHIdsCount; ++i) {
            (SharesValue sharesFinalized, ETHValue amountFinalized) =
                _finalizeUnstETHRecord(self, unstETHIds[i], claimableAmounts[i]);
            totalSharesFinalized = totalSharesFinalized + sharesFinalized;
            totalAmountFinalized = totalAmountFinalized + amountFinalized;
        }

        self.unstETHTotals.finalizedETH = self.unstETHTotals.finalizedETH + totalAmountFinalized;
        self.unstETHTotals.unfinalizedShares = self.unstETHTotals.unfinalizedShares - totalSharesFinalized;
        emit UnstETHFinalized(unstETHIds, totalSharesFinalized, totalAmountFinalized);
    }

    function accountUnstETHClaimed(
        Context storage self,
        uint256[] memory unstETHIds,
        uint256[] memory claimableAmounts
    ) internal returns (ETHValue totalAmountClaimed) {
        uint256 unstETHIdsCount = unstETHIds.length;
        for (uint256 i = 0; i < unstETHIdsCount; ++i) {
            ETHValue claimableAmount = ETHValues.from(claimableAmounts[i]);
            totalAmountClaimed = totalAmountClaimed + claimableAmount;
            _claimUnstETHRecord(self, unstETHIds[i], claimableAmount);
        }
        emit UnstETHClaimed(unstETHIds, totalAmountClaimed);
    }

    function accountUnstETHWithdraw(
        Context storage self,
        address holder,
        uint256[] memory unstETHIds
    ) internal returns (ETHValue amountWithdrawn) {
        uint256 unstETHIdsCount = unstETHIds.length;
        for (uint256 i = 0; i < unstETHIdsCount; ++i) {
            amountWithdrawn = amountWithdrawn + _withdrawUnstETHRecord(self, holder, unstETHIds[i]);
        }
        emit UnstETHWithdrawn(unstETHIds, amountWithdrawn);
    }

    // ---
    // Getters
    // ---

    function getLockedAssetsTotals(Context storage self)
        internal
        view
        returns (SharesValue unfinalizedShares, ETHValue finalizedETH)
    {
        finalizedETH = self.unstETHTotals.finalizedETH;
        unfinalizedShares = self.stETHTotals.lockedShares + self.unstETHTotals.unfinalizedShares;
    }

    function checkMinAssetsLockDurationPassed(
        Context storage self,
        address holder,
        Duration minAssetsLockDuration
    ) internal view {
        Timestamp assetsUnlockAllowedAfter = minAssetsLockDuration.addTo(self.assets[holder].lastAssetsLockTimestamp);
        if (Timestamps.now() <= assetsUnlockAllowedAfter) {
            revert MinAssetsLockDurationNotPassed(assetsUnlockAllowedAfter);
        }
    }

    // ---
    // Helper methods
    // ---

    function _addUnstETHRecord(
        Context storage self,
        address holder,
        uint256 unstETHId,
        WithdrawalRequestStatus memory status
    ) private returns (SharesValue shares) {
        if (status.isFinalized) {
            revert InvalidUnstETHStatus(unstETHId, UnstETHRecordStatus.Finalized);
        }
        // must never be true, for unfinalized requests
        assert(!status.isClaimed);

        if (self.unstETHRecords[unstETHId].status != UnstETHRecordStatus.NotLocked) {
            revert InvalidUnstETHStatus(unstETHId, self.unstETHRecords[unstETHId].status);
        }

        HolderAssets storage assets = self.assets[holder];
        assets.unstETHIds.push(unstETHId);

        shares = SharesValues.from(status.amountOfShares);
        self.unstETHRecords[unstETHId] = UnstETHRecord({
            lockedBy: holder,
            status: UnstETHRecordStatus.Locked,
            index: IndicesOneBased.fromOneBasedValue(assets.unstETHIds.length),
            shares: shares,
            claimableAmount: ETHValues.ZERO
        });
    }

    function _removeUnstETHRecord(
        Context storage self,
        address holder,
        uint256 unstETHId
    ) private returns (SharesValue sharesUnlocked, ETHValue finalizedAmountUnlocked) {
        UnstETHRecord storage unstETHRecord = self.unstETHRecords[unstETHId];

        if (unstETHRecord.lockedBy != holder) {
            revert InvalidUnstETHHolder(unstETHId, holder, unstETHRecord.lockedBy);
        }

        if (unstETHRecord.status == UnstETHRecordStatus.NotLocked) {
            revert InvalidUnstETHStatus(unstETHId, UnstETHRecordStatus.NotLocked);
        }

        sharesUnlocked = unstETHRecord.shares;
        if (unstETHRecord.status == UnstETHRecordStatus.Finalized) {
            finalizedAmountUnlocked = unstETHRecord.claimableAmount;
        }

        HolderAssets storage assets = self.assets[holder];
        IndexOneBased unstETHIdIndex = unstETHRecord.index;
        IndexOneBased lastUnstETHIdIndex = IndicesOneBased.fromOneBasedValue(assets.unstETHIds.length);

        if (lastUnstETHIdIndex != unstETHIdIndex) {
            uint256 lastUnstETHId = assets.unstETHIds[lastUnstETHIdIndex.toZeroBasedValue()];
            assets.unstETHIds[unstETHIdIndex.toZeroBasedValue()] = lastUnstETHId;
            self.unstETHRecords[lastUnstETHId].index = unstETHIdIndex;
        }
        assets.unstETHIds.pop();
        delete self.unstETHRecords[unstETHId];
    }

    function _finalizeUnstETHRecord(
        Context storage self,
        uint256 unstETHId,
        uint256 claimableAmount
    ) private returns (SharesValue sharesFinalized, ETHValue amountFinalized) {
        UnstETHRecord storage unstETHRecord = self.unstETHRecords[unstETHId];
        if (claimableAmount == 0 || unstETHRecord.status != UnstETHRecordStatus.Locked) {
            return (sharesFinalized, amountFinalized);
        }
        sharesFinalized = unstETHRecord.shares;
        amountFinalized = ETHValues.from(claimableAmount);

        unstETHRecord.status = UnstETHRecordStatus.Finalized;
        unstETHRecord.claimableAmount = amountFinalized;

        self.unstETHRecords[unstETHId] = unstETHRecord;
    }

    function _claimUnstETHRecord(Context storage self, uint256 unstETHId, ETHValue claimableAmount) private {
        UnstETHRecord storage unstETHRecord = self.unstETHRecords[unstETHId];
        if (unstETHRecord.status != UnstETHRecordStatus.Locked && unstETHRecord.status != UnstETHRecordStatus.Finalized)
        {
            revert InvalidUnstETHStatus(unstETHId, unstETHRecord.status);
        }
        if (unstETHRecord.status == UnstETHRecordStatus.Finalized) {
            // if the unstETH was marked finalized earlier, it's claimable amount must stay the same
            if (unstETHRecord.claimableAmount != claimableAmount) {
                revert InvalidClaimableAmount(unstETHId, claimableAmount, unstETHRecord.claimableAmount);
            }
        } else {
            unstETHRecord.claimableAmount = claimableAmount;
        }
        unstETHRecord.status = UnstETHRecordStatus.Claimed;
        self.unstETHRecords[unstETHId] = unstETHRecord;
    }

    function _withdrawUnstETHRecord(
        Context storage self,
        address holder,
        uint256 unstETHId
    ) private returns (ETHValue amountWithdrawn) {
        UnstETHRecord storage unstETHRecord = self.unstETHRecords[unstETHId];

        if (unstETHRecord.status != UnstETHRecordStatus.Claimed) {
            revert InvalidUnstETHStatus(unstETHId, unstETHRecord.status);
        }
        if (unstETHRecord.lockedBy != holder) {
            revert InvalidUnstETHHolder(unstETHId, holder, unstETHRecord.lockedBy);
        }
        unstETHRecord.status = UnstETHRecordStatus.Withdrawn;
        amountWithdrawn = unstETHRecord.claimableAmount;
    }

    function _checkNonZeroShares(SharesValue shares) private pure {
        if (shares == SharesValues.ZERO) {
            revert InvalidSharesValue(SharesValues.ZERO);
        }
    }
}

// contracts/Escrow.sol

/// @pnotice Summary of the total locked assets in the Escrow
/// @param stETHLockedShares Total number of stETH shares locked in the Escrow
/// @param stETHClaimedETH Total amount of ETH claimed from the stETH locked in the Escrow
/// @param unstETHUnfinalizedShares Total number of shares from unstETH NFTs that have not yet been
/// marked as finalized
/// @param unstETHFinalizedETH Total claimable amount of ETH from unstETH NFTs that have been marked
/// as finalized
struct LockedAssetsTotals {
    uint256 stETHLockedShares;
    uint256 stETHClaimedETH;
    uint256 unstETHUnfinalizedShares;
    uint256 unstETHFinalizedETH;
}

struct VetoerState {
    uint256 stETHLockedShares;
    uint256 unstETHLockedShares;
    uint256 unstETHIdsCount;
    uint256 lastAssetsLockTimestamp;
}

contract Escrow is IEscrow {
    using EscrowState for EscrowState.Context;
    using AssetsAccounting for AssetsAccounting.Context;
    using WithdrawalsBatchesQueue for WithdrawalsBatchesQueue.Context;

    // ---
    // Errors
    // ---

    error UnclaimedBatches();
    error UnexpectedUnstETHId();
    error UnfinalizedUnstETHIds();
    error NonProxyCallsForbidden();
    error BatchesQueueIsNotClosed();
    error InvalidBatchSize(uint256 size);
    error CallerIsNotDualGovernance(address caller);
    error InvalidHintsLength(uint256 actual, uint256 expected);
    error InvalidETHSender(address actual, address expected);

    // ---
    // Events
    // ---

    event ConfigProviderSet(address newConfigProvider);

    // ---
    // Sanity check params immutables
    // ---

    uint256 public immutable MIN_WITHDRAWALS_BATCH_SIZE;

    // ---
    // Dependencies immutables
    // ---

    IStETH public immutable ST_ETH;
    IWstETH public immutable WST_ETH;
    IWithdrawalQueue public immutable WITHDRAWAL_QUEUE;

    // ---
    // Implementation immutables

    address private immutable _SELF;
    IDualGovernance public immutable DUAL_GOVERNANCE;

    // ---
    // Aspects
    // ---

    EscrowState.Context internal _escrowState;
    AssetsAccounting.Context private _accounting;
    WithdrawalsBatchesQueue.Context private _batchesQueue;

    // ---
    // Construction & initializing
    // ---

    constructor(
        IStETH stETH,
        IWstETH wstETH,
        IWithdrawalQueue withdrawalQueue,
        IDualGovernance dualGovernance,
        uint256 minWithdrawalsBatchSize
    ) {
        _SELF = address(this);
        DUAL_GOVERNANCE = dualGovernance;

        ST_ETH = stETH;
        WST_ETH = wstETH;
        WITHDRAWAL_QUEUE = withdrawalQueue;

        MIN_WITHDRAWALS_BATCH_SIZE = minWithdrawalsBatchSize;
    }

    function initialize(Duration minAssetsLockDuration) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        if (address(this) == _SELF) {
            revert NonProxyCallsForbidden();
        }
        _checkCallerIsDualGovernance();

        _escrowState.initialize(minAssetsLockDuration);

        ST_ETH.approve(address(WST_ETH), type(uint256).max);
        ST_ETH.approve(address(WITHDRAWAL_QUEUE), type(uint256).max);
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Lock & unlock stETH
    // ---

    function lockStETH(uint256 amount) external returns (uint256 lockedStETHShares) {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkSignallingEscrow();
        DUAL_GOVERNANCE.activateNextState();

        lockedStETHShares = ST_ETH.getSharesByPooledEth(amount);
        _accounting.accountStETHSharesLock(msg.sender, SharesValues.from(lockedStETHShares));
        ST_ETH.transferSharesFrom(msg.sender, address(this), lockedStETHShares);

        DUAL_GOVERNANCE.activateNextState();
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    
    function unlockStETH() external returns (uint256 unlockedStETHShares) {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkSignallingEscrow();

        DUAL_GOVERNANCE.activateNextState();
        _accounting.checkMinAssetsLockDurationPassed(msg.sender, _escrowState.minAssetsLockDuration);
        unlockedStETHShares = _accounting.accountStETHSharesUnlock(msg.sender).toUint256_1();
        ST_ETH.transferShares(msg.sender, unlockedStETHShares);

        DUAL_GOVERNANCE.activateNextState();
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Lock & unlock wstETH
    // ---

    function lockWstETH(uint256 amount) external returns (uint256 lockedStETHShares) {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkSignallingEscrow();
        DUAL_GOVERNANCE.activateNextState();

        WST_ETH.transferFrom(msg.sender, address(this), amount);
        lockedStETHShares = ST_ETH.getSharesByPooledEth(WST_ETH.unwrap(amount));
        _accounting.accountStETHSharesLock(msg.sender, SharesValues.from(lockedStETHShares));

        DUAL_GOVERNANCE.activateNextState();
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    
    function unlockWstETH() external returns (uint256 unlockedStETHShares) {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkSignallingEscrow();
        DUAL_GOVERNANCE.activateNextState();

        _accounting.checkMinAssetsLockDurationPassed(msg.sender, _escrowState.minAssetsLockDuration);
        SharesValue wstETHUnlocked = _accounting.accountStETHSharesUnlock(msg.sender);
        unlockedStETHShares = WST_ETH.wrap(ST_ETH.getPooledEthByShares(wstETHUnlocked.toUint256_1()));
        WST_ETH.transfer(msg.sender, unlockedStETHShares);

        DUAL_GOVERNANCE.activateNextState();
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Lock & unlock unstETH
    // ---

    
    function lockUnstETH(uint256[] memory unstETHIds) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkSignallingEscrow();
        DUAL_GOVERNANCE.activateNextState();

        WithdrawalRequestStatus[] memory statuses = WITHDRAWAL_QUEUE.getWithdrawalStatus(unstETHIds);
        _accounting.accountUnstETHLock(msg.sender, unstETHIds, statuses);
        uint256 unstETHIdsCount = unstETHIds.length;
        for (uint256 i = 0; i < unstETHIdsCount; ++i) {
            WITHDRAWAL_QUEUE.transferFrom(msg.sender, address(this), unstETHIds[i]);
        }

        DUAL_GOVERNANCE.activateNextState();
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    function unlockUnstETH(uint256[] memory unstETHIds) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkSignallingEscrow();
        DUAL_GOVERNANCE.activateNextState();

        _accounting.checkMinAssetsLockDurationPassed(msg.sender, _escrowState.minAssetsLockDuration);
        _accounting.accountUnstETHUnlock(msg.sender, unstETHIds);
        uint256 unstETHIdsCount = unstETHIds.length;
        for (uint256 i = 0; i < unstETHIdsCount; ++i) {
            WITHDRAWAL_QUEUE.transferFrom(address(this), msg.sender, unstETHIds[i]);
        }

        DUAL_GOVERNANCE.activateNextState();
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    function markUnstETHFinalized(uint256[] memory unstETHIds, uint256[] calldata hints) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkSignallingEscrow();

        uint256[] memory claimableAmounts = WITHDRAWAL_QUEUE.getClaimableEther(unstETHIds, hints);
        _accounting.accountUnstETHFinalized(unstETHIds, claimableAmounts);
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Convert to NFT
    // ---

   
    function requestWithdrawals(uint256[] calldata stETHAmounts) external returns (uint256[] memory unstETHIds) {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkSignallingEscrow();

        unstETHIds = WITHDRAWAL_QUEUE.requestWithdrawals(stETHAmounts, address(this));
        WithdrawalRequestStatus[] memory statuses = WITHDRAWAL_QUEUE.getWithdrawalStatus(unstETHIds);

        uint256 sharesTotal = 0;
        for (uint256 i = 0; i < statuses.length; ++i) {
            sharesTotal += statuses[i].amountOfShares;
        }
        _accounting.accountStETHSharesUnlock(msg.sender, SharesValues.from(sharesTotal));
        _accounting.accountUnstETHLock(msg.sender, unstETHIds, statuses);
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Start rage quit
    // ---

   
    function startRageQuit(Duration rageQuitExtensionDelay, Duration rageQuitWithdrawalsTimelock) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _checkCallerIsDualGovernance();
        _escrowState.startRageQuit(rageQuitExtensionDelay, rageQuitWithdrawalsTimelock);
        _batchesQueue.open(WITHDRAWAL_QUEUE.getLastRequestId());
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Request withdrawal batches
    // ---


    function requestNextWithdrawalsBatch(uint256 batchSize) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkRageQuitEscrow();

        if (batchSize < MIN_WITHDRAWALS_BATCH_SIZE) {
            revert InvalidBatchSize(batchSize);
        }

        uint256 stETHRemaining = ST_ETH.balanceOf(address(this));
        uint256 minStETHWithdrawalRequestAmount = WITHDRAWAL_QUEUE.MIN_STETH_WITHDRAWAL_AMOUNT();
        uint256 maxStETHWithdrawalRequestAmount = WITHDRAWAL_QUEUE.MAX_STETH_WITHDRAWAL_AMOUNT();

        if (stETHRemaining < minStETHWithdrawalRequestAmount) {
            return _batchesQueue.close();
        }

        uint256[] memory requestAmounts = WithdrawalsBatchesQueue.calcRequestAmounts({
            minRequestAmount: minStETHWithdrawalRequestAmount,
            maxRequestAmount: maxStETHWithdrawalRequestAmount,
            remainingAmount: Math.min(stETHRemaining, maxStETHWithdrawalRequestAmount * batchSize)
        });

        _batchesQueue.addUnstETHIds(WITHDRAWAL_QUEUE.requestWithdrawals(requestAmounts, address(this)));
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Claim requested withdrawal batches
    // ---

   
    function claimNextWithdrawalsBatch(uint256 maxUnstETHIdsCount) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkRageQuitEscrow();
        _escrowState.checkBatchesClaimingInProgress();

        uint256[] memory unstETHIds = _batchesQueue.claimNextBatch(maxUnstETHIdsCount);

        _claimNextWithdrawalsBatch(
            unstETHIds[0],
            unstETHIds,
            WITHDRAWAL_QUEUE.findCheckpointHints(unstETHIds, 1, WITHDRAWAL_QUEUE.getLastCheckpointIndex())
        );
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

   
    function claimNextWithdrawalsBatch(uint256 fromUnstETHId, uint256[] calldata hints) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkRageQuitEscrow();
        _escrowState.checkBatchesClaimingInProgress();

        uint256[] memory unstETHIds = _batchesQueue.claimNextBatch(hints.length);

        _claimNextWithdrawalsBatch(fromUnstETHId, unstETHIds, hints);
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Start rage quit extension delay
    // ---

    
    function startRageQuitExtensionDelay() external {
        if (!_batchesQueue.isClosed()) {
            revert BatchesQueueIsNotClosed();
        }

        /// @dev This check is primarily required when only unstETH NFTs are locked in the Escrow
        /// and there are no WithdrawalBatches. In this scenario, the RageQuitExtensionDelay can only begin
        /// when the last locked unstETH id is finalized in the WithdrawalQueue.
        /// When the WithdrawalBatchesQueue is not empty, this invariant is maintained by the following:
        /// - Any locked unstETH during the VetoSignalling phase has an id less than any unstETH NFT created
        ///   during the request for withdrawal batches.
        /// - Claiming the withdrawal batches requires the finalization of the unstETH with the given id.
        /// - The finalization of unstETH NFTs occurs in FIFO order.
        if (_batchesQueue.getLastClaimedOrBoundaryUnstETHId() > WITHDRAWAL_QUEUE.getLastFinalizedRequestId()) {
            revert UnfinalizedUnstETHIds();
        }

        if (!_batchesQueue.isAllBatchesClaimed()) {
            revert UnclaimedBatches();
        }

        _escrowState.startRageQuitExtensionDelay();
    }

    // ---
    // Claim locked unstETH NFTs
    // ---


    function claimUnstETH(uint256[] calldata unstETHIds, uint256[] calldata hints) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkRageQuitEscrow();
        uint256[] memory claimableAmounts = WITHDRAWAL_QUEUE.getClaimableEther(unstETHIds, hints);

        ETHValue ethBalanceBefore = ETHValues.fromAddressBalance(address(this));
        WITHDRAWAL_QUEUE.claimWithdrawals(unstETHIds, hints);
        ETHValue ethBalanceAfter = ETHValues.fromAddressBalance(address(this));

        ETHValue totalAmountClaimed = _accounting.accountUnstETHClaimed(unstETHIds, claimableAmounts);
        assert(totalAmountClaimed == ethBalanceAfter - ethBalanceBefore);
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Escrow management
    // ---

    
    function setMinAssetsLockDuration(Duration newMinAssetsLockDuration) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _checkCallerIsDualGovernance();
        _escrowState.setMinAssetsLockDuration(newMinAssetsLockDuration);
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Withdraw logic
    // ---

    
    function withdrawETH() external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkRageQuitEscrow();
        _escrowState.checkWithdrawalsTimelockPassed();
        ETHValue ethToWithdraw = _accounting.accountStETHSharesWithdraw(msg.sender);
        ethToWithdraw.sendTo(payable(msg.sender));
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    
    function withdrawETH(uint256[] calldata unstETHIds) external {
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
        _escrowState.checkRageQuitEscrow();
        _escrowState.checkWithdrawalsTimelockPassed();
        ETHValue ethToWithdraw = _accounting.accountUnstETHWithdraw(msg.sender, unstETHIds);
        ethToWithdraw.sendTo(payable(msg.sender));
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
    }

    // ---
    // Getters
    // ---

    function getLockedAssetsTotals() external view returns (LockedAssetsTotals memory totals) {
        StETHAccounting memory stETHTotals = _accounting.stETHTotals;
        totals.stETHClaimedETH = stETHTotals.claimedETH.toUint256_0();
        totals.stETHLockedShares = stETHTotals.lockedShares.toUint256_1();

        UnstETHAccounting memory unstETHTotals = _accounting.unstETHTotals;
        totals.unstETHUnfinalizedShares = unstETHTotals.unfinalizedShares.toUint256_1();
        totals.unstETHFinalizedETH = unstETHTotals.finalizedETH.toUint256_0();
    }

    function getVetoerState(address vetoer) external view returns (VetoerState memory state) {
        HolderAssets storage assets = _accounting.assets[vetoer];

        state.unstETHIdsCount = assets.unstETHIds.length;
        state.stETHLockedShares = assets.stETHLockedShares.toUint256_1();
        state.unstETHLockedShares = assets.stETHLockedShares.toUint256_1();
        state.lastAssetsLockTimestamp = assets.lastAssetsLockTimestamp.toSeconds_0();
    }

    function getUnclaimedUnstETHIdsCount() external view returns (uint256) {
        return _batchesQueue.getTotalUnclaimedUnstETHIdsCount();
    }

    function getNextWithdrawalBatch(uint256 limit) external view returns (uint256[] memory unstETHIds) {
        return _batchesQueue.getNextWithdrawalsBatches(limit);
    }

    function isWithdrawalsBatchesFinalized() external view returns (bool) {
        return _batchesQueue.isClosed();
    }

    function isRageQuitExtensionDelayStarted() external view returns (bool) {
        return _escrowState.isRageQuitExtensionDelayStarted();
    }

    function getRageQuitExtensionDelayStartedAt() external view returns (Timestamp) {
        return _escrowState.rageQuitExtensionDelayStartedAt;
    }

    /// @notice postcondition pc == ((100 * 10 ** 16) *(ST_ETH.getPooledEthByShares( _accounting.stETHTotals.lockedShares + _accounting.unstETHTotals.unfinalizedShares ) + _accounting.unstETHTotals.finalizedETH) ) / ( ST_ETH.totalSupply()  +  _accounting.unstETHTotals.finalizedETH )
    function getRageQuitSupport() external view returns (PercentD16 pc) {
        StETHAccounting memory stETHTotals = _accounting.stETHTotals;
        UnstETHAccounting memory unstETHTotals = _accounting.unstETHTotals;

        uint256 finalizedETH = unstETHTotals.finalizedETH.toUint256_0();
        uint256 unfinalizedShares = (stETHTotals.lockedShares + unstETHTotals.unfinalizedShares).toUint256_1();

        return PercentsD16.fromFraction({
            numerator: ST_ETH.getPooledEthByShares(unfinalizedShares) + finalizedETH,
            denominator: ST_ETH.totalSupply() + finalizedETH
        });
    }

    function isRageQuitFinalized() external view returns (bool) {
        return _escrowState.isRageQuitEscrow() && _escrowState.isRageQuitExtensionDelayPassed();
    }

    // ---
    // Receive ETH
    // ---

    receive() external payable {
        if (msg.sender != address(WITHDRAWAL_QUEUE)) {
            revert InvalidETHSender(msg.sender, address(WITHDRAWAL_QUEUE));
        }
    }

    // ---
    // Internal methods
    // ---

    function _claimNextWithdrawalsBatch(
        uint256 fromUnstETHId,
        uint256[] memory unstETHIds,
        uint256[] memory hints
    ) internal {
        if (fromUnstETHId != unstETHIds[0]) {
            revert UnexpectedUnstETHId();
        }

        if (hints.length != unstETHIds.length) {
            revert InvalidHintsLength(hints.length, unstETHIds.length);
        }

        ETHValue ethBalanceBefore = ETHValues.fromAddressBalance(address(this));
        WITHDRAWAL_QUEUE.claimWithdrawals(unstETHIds, hints);
        ETHValue ethBalanceAfter = ETHValues.fromAddressBalance(address(this));

        _accounting.accountClaimedStETH(ethBalanceAfter - ethBalanceBefore);
    }

    function _checkCallerIsDualGovernance() internal view {
        if (msg.sender != address(DUAL_GOVERNANCE)) {
            revert CallerIsNotDualGovernance(msg.sender);
        }
    }
}
