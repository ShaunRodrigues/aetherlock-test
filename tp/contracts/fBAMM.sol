// SPDX-License-Identifier: BUSL-1.1
pragma solidity ^0.8.23;

// node_modules/@openzeppelin/contracts/utils/Address.sol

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



// node_modules/@openzeppelin/contracts/utils/Context.sol

// OpenZeppelin Contracts (last updated v5.0.1) (utils/Context.sol)

/**
 * @dev Provides information about the current execution context, including the
 * sender of the transaction and its data. While these are generally available
 * via msg.sender and msg.data, they should not be accessed in such a direct
 * manner, since when dealing with meta-transactions the account sending and
 * paying for execution may not be the actual sender (as far as an application
 * is concerned).
 *
 * This contract is only required for intermediate, library-like contracts.
 */
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }

    function _contextSuffixLength() internal view virtual returns (uint256) {
        return 0;
    }
}

library FullMath {
    /// @notice Calculates floor(a×b÷denominator) with full precision - throws if result overflows an uint256 or denominator == 0.
    /// @param a The multiplicand.
    /// @param b The multiplier.
    /// @param denominator The divisor.
    /// @return result The 256-bit result.
    /// @dev Credit to Remco Bloemen under MIT license https://xn--2-umb.com/21/muldiv.
    function mulDiv(uint256 a, uint256 b, uint256 denominator) internal pure returns (uint256 result) {
        unchecked {
            // 512-bit multiply [prod1 prod0] = a * b.
            // Compute the product mod 2**256 and mod 2**256 - 1,
            // then use the Chinese Remainder Theorem to reconstruct
            // the 512 bit result. The result is stored in two 256
            // variables such that product = prod1 * 2**256 + prod0.
            uint256 prod0; // Least significant 256 bits of the product.
            uint256 prod1; // Most significant 256 bits of the product.
            assembly {
                let mm := mulmod(a, b, not(0))
                prod0 := mul(a, b)
                prod1 := sub(sub(mm, prod0), lt(mm, prod0))
            }
            // Handle non-overflow cases, 256 by 256 division.
            if (prod1 == 0) {
                require(denominator > 0);
                assembly {
                    result := div(prod0, denominator)
                }
                return result;
            }
            // Make sure the result is less than 2**256 -
            // also prevents denominator == 0.
            require(denominator > prod1);
            ///////////////////////////////////////////////
            // 512 by 256 division.
            ///////////////////////////////////////////////
            // Make division exact by subtracting the remainder from [prod1 prod0] -
            // compute remainder using mulmod.
            uint256 remainder;
            assembly {
                remainder := mulmod(a, b, denominator)
            }
            // Subtract 256 bit number from 512 bit number.
            assembly {
                prod1 := sub(prod1, gt(remainder, prod0))
                prod0 := sub(prod0, remainder)
            }
            // Factor powers of two out of denominator -
            // compute largest power of two divisor of denominator
            // (always >= 1).
            uint256 twos = uint256(-int256(denominator)) & denominator;
            // Divide denominator by power of two.
            assembly {
                denominator := div(denominator, twos)
            }
            // Divide [prod1 prod0] by the factors of two.
            assembly {
                prod0 := div(prod0, twos)
            }
            // Shift in bits from prod1 into prod0. For this we need
            // to flip `twos` such that it is 2**256 / twos -
            // if twos is zero, then it becomes one.
            assembly {
                twos := add(div(sub(0, twos), twos), 1)
            }
            prod0 |= prod1 * twos;
            // Invert denominator mod 2**256 -
            // now that denominator is an odd number, it has an inverse
            // modulo 2**256 such that denominator * inv = 1 mod 2**256.
            // Compute the inverse by starting with a seed that is correct
            // for four bits. That is, denominator * inv = 1 mod 2**4.
            uint256 inv = (3 * denominator) ^ 2;
            // Now use Newton-Raphson iteration to improve the precision.
            // Thanks to Hensel's lifting lemma, this also works in modular
            // arithmetic, doubling the correct bits in each step.
            inv *= 2 - denominator * inv; // Inverse mod 2**8.
            inv *= 2 - denominator * inv; // Inverse mod 2**16.
            inv *= 2 - denominator * inv; // Inverse mod 2**32.
            inv *= 2 - denominator * inv; // Inverse mod 2**64.
            inv *= 2 - denominator * inv; // Inverse mod 2**128.
            inv *= 2 - denominator * inv; // Inverse mod 2**256.
            // Because the division is now exact we can divide by multiplying
            // with the modular inverse of denominator. This will give us the
            // correct result modulo 2**256. Since the precoditions guarantee
            // that the outcome is less than 2**256, this is the final result.
            // We don't need to compute the high bits of the result and prod1
            // is no longer required.
            result = prod0 * inv;
            return result;
        }
    }

    /// @notice Calculates ceil(a×b÷denominator) with full precision - throws if result overflows an uint256 or denominator == 0.
    /// @param a The multiplicand.
    /// @param b The multiplier.
    /// @param denominator The divisor.
    /// @return result The 256-bit result.
    function mulDivRoundingUp(uint256 a, uint256 b, uint256 denominator) internal pure returns (uint256 result) {
        result = mulDiv(a, b, denominator);
        unchecked {
            if (mulmod(a, b, denominator) != 0) {
                require(result < type(uint256).max);
                result++;
            }
        }
    }
}

// node_modules/@openzeppelin/contracts/utils/cryptography/ECDSA.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/cryptography/ECDSA.sol)

/**
 * @dev Elliptic Curve Digital Signature Algorithm (ECDSA) operations.
 *
 * These functions can be used to verify that a message was signed by the holder
 * of the private keys of a given address.
 */
library ECDSA {
    enum RecoverError {
        NoError,
        InvalidSignature,
        InvalidSignatureLength,
        InvalidSignatureS
    }

    /**
     * @dev The signature derives the `address(0)`.
     */
    error ECDSAInvalidSignature();

    /**
     * @dev The signature has an invalid length.
     */
    error ECDSAInvalidSignatureLength(uint256 length);

    /**
     * @dev The signature has an S value that is in the upper half order.
     */
    error ECDSAInvalidSignatureS(bytes32 s);

    /**
     * @dev Returns the address that signed a hashed message (`hash`) with `signature` or an error. This will not
     * return address(0) without also returning an error description. Errors are documented using an enum (error type)
     * and a bytes32 providing additional information about the error.
     *
     * If no error is returned, then the address can be used for verification purposes.
     *
     * The `ecrecover` EVM precompile allows for malleable (non-unique) signatures:
     * this function rejects them by requiring the `s` value to be in the lower
     * half order, and the `v` value to be either 27 or 28.
     *
     * IMPORTANT: `hash` _must_ be the result of a hash operation for the
     * verification to be secure: it is possible to craft signatures that
     * recover to arbitrary addresses for non-hashed data. A safe way to ensure
     * this is by receiving a hash of the original message (which may otherwise
     * be too long), and then calling {MessageHashUtils-toEthSignedMessageHash} on it.
     *
     * Documentation for signature generation:
     * - with https://web3js.readthedocs.io/en/v1.3.4/web3-eth-accounts.html#sign[Web3.js]
     * - with https://docs.ethers.io/v5/api/signer/#Signer-signMessage[ethers]
     */
    function tryRecover(bytes32 hash, bytes memory signature) internal pure returns (address, RecoverError, bytes32) {
        if (signature.length == 65) {
            bytes32 r;
            bytes32 s;
            uint8 v;
            // ecrecover takes the signature parameters, and the only way to get them
            // currently is to use assembly.
            /// @solidity memory-safe-assembly
            assembly {
                r := mload(add(signature, 0x20))
                s := mload(add(signature, 0x40))
                v := byte(0, mload(add(signature, 0x60)))
            }
            return tryRecover(hash, v, r, s);
        } else {
            return (address(0), RecoverError.InvalidSignatureLength, bytes32(signature.length));
        }
    }

    /**
     * @dev Returns the address that signed a hashed message (`hash`) with
     * `signature`. This address can then be used for verification purposes.
     *
     * The `ecrecover` EVM precompile allows for malleable (non-unique) signatures:
     * this function rejects them by requiring the `s` value to be in the lower
     * half order, and the `v` value to be either 27 or 28.
     *
     * IMPORTANT: `hash` _must_ be the result of a hash operation for the
     * verification to be secure: it is possible to craft signatures that
     * recover to arbitrary addresses for non-hashed data. A safe way to ensure
     * this is by receiving a hash of the original message (which may otherwise
     * be too long), and then calling {MessageHashUtils-toEthSignedMessageHash} on it.
     */
    function recover(bytes32 hash, bytes memory signature) internal pure returns (address) {
        (address recovered, RecoverError error, bytes32 errorArg) = tryRecover(hash, signature);
        _throwError(error, errorArg);
        return recovered;
    }

    /**
     * @dev Overload of {ECDSA-tryRecover} that receives the `r` and `vs` short-signature fields separately.
     *
     * See https://eips.ethereum.org/EIPS/eip-2098[EIP-2098 short signatures]
     */
    function tryRecover(bytes32 hash, bytes32 r, bytes32 vs) internal pure returns (address, RecoverError, bytes32) {
        unchecked {
            bytes32 s = vs & bytes32(0x7fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff);
            // We do not check for an overflow here since the shift operation results in 0 or 1.
            uint8 v = uint8((uint256(vs) >> 255) + 27);
            return tryRecover(hash, v, r, s);
        }
    }

    /**
     * @dev Overload of {ECDSA-recover} that receives the `r and `vs` short-signature fields separately.
     */
    function recover(bytes32 hash, bytes32 r, bytes32 vs) internal pure returns (address) {
        (address recovered, RecoverError error, bytes32 errorArg) = tryRecover(hash, r, vs);
        _throwError(error, errorArg);
        return recovered;
    }

    /**
     * @dev Overload of {ECDSA-tryRecover} that receives the `v`,
     * `r` and `s` signature fields separately.
     */
    function tryRecover(
        bytes32 hash,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) internal pure returns (address, RecoverError, bytes32) {
        // EIP-2 still allows signature malleability for ecrecover(). Remove this possibility and make the signature
        // unique. Appendix F in the Ethereum Yellow paper (https://ethereum.github.io/yellowpaper/paper.pdf), defines
        // the valid range for s in (301): 0 < s < secp256k1n ÷ 2 + 1, and for v in (302): v ∈ {27, 28}. Most
        // signatures from current libraries generate a unique signature with an s-value in the lower half order.
        //
        // If your library generates malleable signatures, such as s-values in the upper range, calculate a new s-value
        // with 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141 - s1 and flip v from 27 to 28 or
        // vice versa. If your library also generates signatures with 0/1 for v instead 27/28, add 27 to v to accept
        // these malleable signatures as well.
        if (uint256(s) > 0x7FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF5D576E7357A4501DDFE92F46681B20A0) {
            return (address(0), RecoverError.InvalidSignatureS, s);
        }

        // If the signature is valid (and not malleable), return the signer address
        address signer = ecrecover(hash, v, r, s);
        if (signer == address(0)) {
            return (address(0), RecoverError.InvalidSignature, bytes32(0));
        }

        return (signer, RecoverError.NoError, bytes32(0));
    }

    /**
     * @dev Overload of {ECDSA-recover} that receives the `v`,
     * `r` and `s` signature fields separately.
     */
    function recover(bytes32 hash, uint8 v, bytes32 r, bytes32 s) internal pure returns (address) {
        (address recovered, RecoverError error, bytes32 errorArg) = tryRecover(hash, v, r, s);
        _throwError(error, errorArg);
        return recovered;
    }

    /**
     * @dev Optionally reverts with the corresponding custom error according to the `error` argument provided.
     */
    function _throwError(RecoverError error, bytes32 errorArg) private pure {
        if (error == RecoverError.NoError) {
            return; // no error: do nothing
        } else if (error == RecoverError.InvalidSignature) {
            revert ECDSAInvalidSignature();
        } else if (error == RecoverError.InvalidSignatureLength) {
            revert ECDSAInvalidSignatureLength(uint256(errorArg));
        } else if (error == RecoverError.InvalidSignatureS) {
            revert ECDSAInvalidSignatureS(errorArg);
        }
    }
}

// node_modules/@openzeppelin/contracts/token/ERC20/IERC20.sol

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

// node_modules/@openzeppelin/contracts/token/ERC20/extensions/IERC20Permit.sol

// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/extensions/IERC20Permit.sol)

/**
 * @dev Interface of the ERC20 Permit extension allowing approvals to be made via signatures, as defined in
 * https://eips.ethereum.org/EIPS/eip-2612[EIP-2612].
 *
 * Adds the {permit} method, which can be used to change an account's ERC20 allowance (see {IERC20-allowance}) by
 * presenting a message signed by the account. By not relying on {IERC20-approve}, the token holder account doesn't
 * need to send a transaction, and thus is not required to hold Ether at all.
 *
 * ==== Security Considerations
 *
 * There are two important considerations concerning the use of `permit`. The first is that a valid permit signature
 * expresses an allowance, and it should not be assumed to convey additional meaning. In particular, it should not be
 * considered as an intention to spend the allowance in any specific way. The second is that because permits have
 * built-in replay protection and can be submitted by anyone, they can be frontrun. A protocol that uses permits should
 * take this into consideration and allow a `permit` call to fail. Combining these two aspects, a pattern that may be
 * generally recommended is:
 *
 * ```solidity
 * function doThingWithPermit(..., uint256 value, uint256 deadline, uint8 v, bytes32 r, bytes32 s) public {
 *     try token.permit(msg.sender, address(this), value, deadline, v, r, s) {} catch {}
 *     doThing(..., value);
 * }
 *
 * function doThing(..., uint256 value) public {
 *     token.safeTransferFrom(msg.sender, address(this), value);
 *     ...
 * }
 * ```
 *
 * Observe that: 1) `msg.sender` is used as the owner, leaving no ambiguity as to the signer intent, and 2) the use of
 * `try/catch` allows the permit to fail and makes the code tolerant to frontrunning. (See also
 * {SafeERC20-safeTransferFrom}).
 *
 * Additionally, note that smart contract wallets (such as Argent or Safe) are not able to produce permit signatures, so
 * contracts should have entry points that don't rely on permit.
 */
interface IERC20Permit {
    /**
     * @dev Sets `value` as the allowance of `spender` over ``owner``'s tokens,
     * given ``owner``'s signed approval.
     *
     * IMPORTANT: The same issues {IERC20-approve} has related to transaction
     * ordering also apply here.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero address.
     * - `deadline` must be a timestamp in the future.
     * - `v`, `r` and `s` must be a valid `secp256k1` signature from `owner`
     * over the EIP712-formatted function arguments.
     * - the signature must use ``owner``'s current nonce (see {nonces}).
     *
     * For more information on the signature format, see the
     * https://eips.ethereum.org/EIPS/eip-2612#specification[relevant EIP
     * section].
     *
     * CAUTION: See Security Considerations above.
     */
    function permit(
        address owner,
        address spender,
        uint256 value,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external;

    /**
     * @dev Returns the current nonce for `owner`. This value must be
     * included whenever a signature is generated for {permit}.
     *
     * Every successful call to {permit} increases ``owner``'s nonce by one. This
     * prevents a signature from being used multiple times.
     */
    function nonces(address owner) external view returns (uint256);

    /**
     * @dev Returns the domain separator used in the encoding of the signature for {permit}, as defined by {EIP712}.
     */
    // solhint-disable-next-line func-name-mixedcase
    function DOMAIN_SEPARATOR() external view returns (bytes32);
}

// node_modules/@openzeppelin/contracts/interfaces/IERC5267.sol

// OpenZeppelin Contracts (last updated v5.0.0) (interfaces/IERC5267.sol)

interface IERC5267 {
    /**
     * @dev MAY be emitted to signal that the domain could have changed.
     */
    event EIP712DomainChanged();

    /**
     * @dev returns the fields and values that describe the domain separator used by this contract for EIP-712
     * signature.
     */
    function eip712Domain()
        external
        view
        returns (
            bytes1 fields,
            string memory name,
            string memory version,
            uint256 chainId,
            address verifyingContract,
            bytes32 salt,
            uint256[] memory extensions
        );
}

// node_modules/dev-fraxswap/src/contracts/periphery/interfaces/IFraxswapRouterMultihop.sol

interface IFraxswapRouterMultihop {
    /// @notice Input to the swap function
    /// @dev contains the top level info for the swap
    /// @param tokenIn input token address
    /// @param amountIn input token amount
    /// @param tokenOut output token address
    /// @param amountOutMinimum output token minimum amount (reverts if lower)
    /// @param recipient recipient of the output token
    /// @param deadline deadline for this swap transaction (reverts if exceeded)
    /// @param v v value for permit signature if supported
    /// @param r r value for permit signature if supported
    /// @param s s value for permit signature if supported
    /// @param route byte encoded
    struct FraxswapParams {
        address tokenIn;
        uint256 amountIn;
        address tokenOut;
        uint256 amountOutMinimum;
        address recipient;
        uint256 deadline;
        bool approveMax;
        uint8 v;
        bytes32 r;
        bytes32 s;
        bytes route;
    }

    /// @notice A hop along the swap route
    /// @dev a series of swaps (steps) containing the same input token and output token
    /// @param tokenOut output token address
    /// @param amountOut output token amount
    /// @param percentOfHop amount of output tokens from the previous hop going into this hop
    /// @param steps list of swaps from the same input token to the same output token
    /// @param nextHops next hops from this one, the next hops' input token is the tokenOut
    struct FraxswapRoute {
        address tokenOut;
        uint256 amountOut;
        uint256 percentOfHop;
        bytes[] steps;
        bytes[] nextHops;
    }

    /// @notice A swap step in a specific route. routes can have multiple swap steps
    /// @dev a single swap to a token from the token of the previous hop in the route
    /// @param swapType type of the swap performed (Uniswap V2, Fraxswap,Curve, etc)
    /// @param directFundNextPool 0 = funds go via router, 1 = fund are sent directly to pool
    /// @param directFundThisPool 0 = funds go via router, 1 = fund are sent directly to pool
    /// @param tokenOut the target token of the step. output token address
    /// @param pool address of the pool to use in the step
    /// @param extraParam1 extra data used in the step
    /// @param extraParam2 extra data used in the step
    /// @param percentOfHop percentage of all of the steps in this route (hop)
    struct FraxswapStepData {
        uint8 swapType;
        uint8 directFundNextPool;
        uint8 directFundThisPool;
        address tokenOut;
        address pool;
        uint256 extraParam1;
        uint256 extraParam2;
        uint256 percentOfHop;
    }

    /// @notice struct for Uniswap V3 callback
    /// @param tokenIn address of input token
    /// @param directFundThisPool this pool already been funded
    struct SwapCallbackData {
        address tokenIn;
        bool directFundThisPool;
    }

    /// @notice Routing event emitted every swap
    /// @param tokenIn address of the original input token
    /// @param tokenOut address of the final output token
    /// @param amountIn input amount for original input token
    /// @param amountOut output amount for the final output token
    event Routed(address tokenIn, address tokenOut, uint256 amountIn, uint256 amountOut);

    function encodeRoute(
        address tokenOut,
        uint256 percentOfHop,
        bytes[] memory steps,
        bytes[] memory nextHops
    ) external pure returns (bytes memory out);
    function encodeStep(
        uint8 swapType,
        uint8 directFundNextPool,
        uint8 directFundThisPool,
        address tokenOut,
        address pool,
        uint256 extraParam1,
        uint256 extraParam2,
        uint256 percentOfHop
    ) external pure returns (bytes memory out);
    function swap(FraxswapParams memory params) external payable returns (uint256 amountOut);
    function uniswapV3SwapCallback(int256 amount0Delta, int256 amount1Delta, bytes memory _data) external;
}

// node_modules/@uniswap/v2-core/contracts/interfaces/IUniswapV2Factory.sol

interface IUniswapV2Factory {
    event PairCreated(address indexed token0, address indexed token1, address pair, uint);

    function feeTo() external view returns (address);
    function feeToSetter() external view returns (address);

    function getPair(address tokenA, address tokenB) external view returns (address pair);
    function allPairs(uint) external view returns (address pair);
    function allPairsLength() external view returns (uint);

    function createPair(address tokenA, address tokenB) external returns (address pair);

    function setFeeTo(address) external;
    function setFeeToSetter(address) external;
}

// node_modules/@uniswap/v2-core/contracts/interfaces/IUniswapV2Pair.sol

interface IUniswapV2Pair {
    event Approval(address indexed owner, address indexed spender, uint value);
    event Transfer(address indexed from, address indexed to, uint value);

    function name() external pure returns (string memory);
    function symbol() external pure returns (string memory);
    function decimals() external pure returns (uint8);
    function totalSupply() external view returns (uint);
    function balanceOf(address owner) external view returns (uint);
    function allowance(address owner, address spender) external view returns (uint);

    function approve(address spender, uint value) external returns (bool);
    function transfer(address to, uint value) external returns (bool);
    function transferFrom(address from, address to, uint value) external returns (bool);

    function DOMAIN_SEPARATOR() external view returns (bytes32);
    function PERMIT_TYPEHASH() external pure returns (bytes32);
    function nonces(address owner) external view returns (uint);

    function permit(address owner, address spender, uint value, uint deadline, uint8 v, bytes32 r, bytes32 s) external;

    event Mint(address indexed sender, uint amount0, uint amount1);
    event Burn(address indexed sender, uint amount0, uint amount1, address indexed to);
    event Swap(
        address indexed sender,
        uint amount0In,
        uint amount1In,
        uint amount0Out,
        uint amount1Out,
        address indexed to
    );
    event Sync(uint112 reserve0, uint112 reserve1);

    function MINIMUM_LIQUIDITY() external pure returns (uint);
    function factory() external view returns (address);
    function token0() external view returns (address);
    function token1() external view returns (address);
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);
    function price0CumulativeLast() external view returns (uint);
    function price1CumulativeLast() external view returns (uint);
    function kLast() external view returns (uint);

    function mint(address to) external returns (uint liquidity);
    function burn(address to) external returns (uint amount0, uint amount1);
    function swap(uint amount0Out, uint amount1Out, address to, bytes calldata data) external;
    function skim(address to) external;
    function sync() external;

    function initialize(address, address) external;
}

// src/contracts/interfaces/IVariableInterestRate.sol

interface IVariableInterestRate {
    function MAX_FULL_UTIL_RATE() external view returns (uint256);

    function MAX_TARGET_UTIL() external view returns (uint256);

    function MIN_FULL_UTIL_RATE() external view returns (uint256);

    function MIN_TARGET_UTIL() external view returns (uint256);

    function RATE_HALF_LIFE() external view returns (uint256);

    function RATE_PREC() external view returns (uint256);

    function UTIL_PREC() external view returns (uint256);

    function VERTEX_RATE_PERCENT() external view returns (uint256);

    function VERTEX_UTILIZATION() external view returns (uint256);

    function ZERO_UTIL_RATE() external view returns (uint256);

    function getNewRate(
        uint256 _deltaTime,
        uint256 _utilization,
        uint64 _oldFullUtilizationInterest
    ) external view returns (uint64 _newRatePerSec, uint64 _newFullUtilizationInterest);

    function name() external view returns (string memory);

    function version() external view returns (uint256 _major, uint256 _minor, uint256 _patch);

    function suffix() external view returns (string memory);
}

// node_modules/@openzeppelin/contracts/utils/math/Math.sol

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

// node_modules/dev-fraxswap/src/contracts/core/libraries/Math.sol
// SPDX-Licence-Identifier: MIT

// a library for performing various math operations



// node_modules/@openzeppelin/contracts/utils/Nonces.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/Nonces.sol)

/**
 * @dev Provides tracking nonces for addresses. Nonces will only increment.
 */
abstract contract Nonces {
    /**
     * @dev The nonce used for an `account` is not the expected current nonce.
     */
    error InvalidAccountNonce(address account, uint256 currentNonce);

    mapping(address account => uint256) private _nonces;

    /**
     * @dev Returns the next unused nonce for an address.
     */
    function nonces(address owner) public view virtual returns (uint256) {
        return _nonces[owner];
    }

    /**
     * @dev Consumes a nonce.
     *
     * Returns the current value and increments nonce.
     */
    function _useNonce(address owner) internal virtual returns (uint256) {
        // For each account, the nonce has an initial value of 0, can only be incremented by one, and cannot be
        // decremented or reset. This guarantees that the nonce never overflows.
        unchecked {
            // It is important to do x++ and not ++x here.
            return _nonces[owner]++;
        }
    }

    /**
     * @dev Same as {_useNonce} but checking that `nonce` is the next valid for `owner`.
     */
    function _useCheckedNonce(address owner, uint256 nonce) internal virtual {
        uint256 current = _useNonce(owner);
        if (nonce != current) {
            revert InvalidAccountNonce(owner, current);
        }
    }
}

// node_modules/@openzeppelin/contracts/utils/ReentrancyGuard.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/ReentrancyGuard.sol)

/**
 * @dev Contract module that helps prevent reentrant calls to a function.
 *
 * Inheriting from `ReentrancyGuard` will make the {nonReentrant} modifier
 * available, which can be applied to functions to make sure there are no nested
 * (reentrant) calls to them.
 *
 * Note that because there is a single `nonReentrant` guard, functions marked as
 * `nonReentrant` may not call one another. This can be worked around by making
 * those functions `private`, and then adding `external` `nonReentrant` entry
 * points to them.
 *
 * TIP: If you would like to learn more about reentrancy and alternative ways
 * to protect against it, check out our blog post
 * https://blog.openzeppelin.com/reentrancy-after-istanbul/[Reentrancy After Istanbul].
 */
abstract contract ReentrancyGuard {
    // Booleans are more expensive than uint256 or any type that takes up a full
    // word because each write operation emits an extra SLOAD to first read the
    // slot's contents, replace the bits taken up by the boolean, and then write
    // back. This is the compiler's defense against contract upgrades and
    // pointer aliasing, and it cannot be disabled.

    // The values being non-zero value makes deployment a bit more expensive,
    // but in exchange the refund on every call to nonReentrant will be lower in
    // amount. Since refunds are capped to a percentage of the total
    // transaction's gas, it is best to keep them low in cases like this one, to
    // increase the likelihood of the full refund coming into effect.
    uint256 private constant NOT_ENTERED = 1;
    uint256 private constant ENTERED = 2;

    uint256 private _status;

    /**
     * @dev Unauthorized reentrant call.
     */
    error ReentrancyGuardReentrantCall();

    constructor() {
        _status = NOT_ENTERED;
    }

    /**
     * @dev Prevents a contract from calling itself, directly or indirectly.
     * Calling a `nonReentrant` function from another `nonReentrant`
     * function is not supported. It is possible to prevent this from happening
     * by making the `nonReentrant` function external, and making it call a
     * `private` function that does the actual work.
     */
    modifier nonReentrant() {
        _nonReentrantBefore();
        _;
        _nonReentrantAfter();
    }

    function _nonReentrantBefore() private {
        // On the first call to nonReentrant, _status will be NOT_ENTERED
        if (_status == ENTERED) {
            revert ReentrancyGuardReentrantCall();
        }

        // Any calls to nonReentrant after this point will fail
        _status = ENTERED;
    }

    function _nonReentrantAfter() private {
        // By storing the original value once again, a refund is triggered (see
        // https://eips.ethereum.org/EIPS/eip-2200)
        _status = NOT_ENTERED;
    }

    /**
     * @dev Returns true if the reentrancy guard is currently set to "entered", which indicates there is a
     * `nonReentrant` function in the call stack.
     */
    function _reentrancyGuardEntered() internal view returns (bool) {
        return _status == ENTERED;
    }
}

// node_modules/@openzeppelin/contracts/utils/math/SafeCast.sol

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

// node_modules/@openzeppelin/contracts/utils/math/SignedMath.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/math/SignedMath.sol)

/**
 * @dev Standard signed math utilities missing in the Solidity language.
 */
library SignedMath {
    /**
     * @dev Returns the largest of two signed numbers.
     */
    function max(int256 a, int256 b) internal pure returns (int256) {
        return a > b ? a : b;
    }

    /**
     * @dev Returns the smallest of two signed numbers.
     */
    function min(int256 a, int256 b) internal pure returns (int256) {
        return a < b ? a : b;
    }

    /**
     * @dev Returns the average of two signed numbers without overflow.
     * The result is rounded towards zero.
     */
    function average(int256 a, int256 b) internal pure returns (int256) {
        // Formula from the book "Hacker's Delight"
        int256 x = (a & b) + ((a ^ b) >> 1);
        return x + (int256(uint256(x) >> 255) & (a ^ b));
    }

    /**
     * @dev Returns the absolute unsigned value of a signed value.
     */
    function abs(int256 n) internal pure returns (uint256) {
        unchecked {
            // must be unchecked in order to support `n = type(int256).min`
            return uint256(n >= 0 ? n : -n);
        }
    }
}

// node_modules/@openzeppelin/contracts/utils/StorageSlot.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/StorageSlot.sol)
// This file was procedurally generated from scripts/generate/templates/StorageSlot.js.

/**
 * @dev Library for reading and writing primitive types to specific storage slots.
 *
 * Storage slots are often used to avoid storage conflict when dealing with upgradeable contracts.
 * This library helps with reading and writing to such slots without the need for inline assembly.
 *
 * The functions in this library return Slot structs that contain a `value` member that can be used to read or write.
 *
 * Example usage to set ERC1967 implementation slot:
 * ```solidity
 * contract ERC1967 {
 *     bytes32 internal constant _IMPLEMENTATION_SLOT = 0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
 *
 *     function _getImplementation() internal view returns (address) {
 *         return StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value;
 *     }
 *
 *     function _setImplementation(address newImplementation) internal {
 *         require(newImplementation.code.length > 0);
 *         StorageSlot.getAddressSlot(_IMPLEMENTATION_SLOT).value = newImplementation;
 *     }
 * }
 * ```
 */
library StorageSlot {
    struct AddressSlot {
        address value;
    }

    struct BooleanSlot {
        bool value;
    }

    struct Bytes32Slot {
        bytes32 value;
    }

    struct Uint256Slot {
        uint256 value;
    }

    struct StringSlot {
        string value;
    }

    struct BytesSlot {
        bytes value;
    }

    /**
     * @dev Returns an `AddressSlot` with member `value` located at `slot`.
     */
    function getAddressSlot(bytes32 slot) internal pure returns (AddressSlot storage r) {
        /// @solidity memory-safe-assembly
        assembly {
            r.slot := slot
        }
    }

    /**
     * @dev Returns an `BooleanSlot` with member `value` located at `slot`.
     */
    function getBooleanSlot(bytes32 slot) internal pure returns (BooleanSlot storage r) {
        /// @solidity memory-safe-assembly
        assembly {
            r.slot := slot
        }
    }

    /**
     * @dev Returns an `Bytes32Slot` with member `value` located at `slot`.
     */
    function getBytes32Slot(bytes32 slot) internal pure returns (Bytes32Slot storage r) {
        /// @solidity memory-safe-assembly
        assembly {
            r.slot := slot
        }
    }

    /**
     * @dev Returns an `Uint256Slot` with member `value` located at `slot`.
     */
    function getUint256Slot(bytes32 slot) internal pure returns (Uint256Slot storage r) {
        /// @solidity memory-safe-assembly
        assembly {
            r.slot := slot
        }
    }

    /**
     * @dev Returns an `StringSlot` with member `value` located at `slot`.
     */
    function getStringSlot(bytes32 slot) internal pure returns (StringSlot storage r) {
        /// @solidity memory-safe-assembly
        assembly {
            r.slot := slot
        }
    }

    /**
     * @dev Returns an `StringSlot` representation of the string storage pointer `store`.
     */
    function getStringSlot(string storage store) internal pure returns (StringSlot storage r) {
        /// @solidity memory-safe-assembly
        assembly {
            r.slot := store.slot
        }
    }

    /**
     * @dev Returns an `BytesSlot` with member `value` located at `slot`.
     */
    function getBytesSlot(bytes32 slot) internal pure returns (BytesSlot storage r) {
        /// @solidity memory-safe-assembly
        assembly {
            r.slot := slot
        }
    }

    /**
     * @dev Returns an `BytesSlot` representation of the bytes storage pointer `store`.
     */
    function getBytesSlot(bytes storage store) internal pure returns (BytesSlot storage r) {
        /// @solidity memory-safe-assembly
        assembly {
            r.slot := store.slot
        }
    }
}

// node_modules/@openzeppelin/contracts/interfaces/draft-IERC6093.sol

// OpenZeppelin Contracts (last updated v5.0.0) (interfaces/draft-IERC6093.sol)

/**
 * @dev Standard ERC20 Errors
 * Interface of the https://eips.ethereum.org/EIPS/eip-6093[ERC-6093] custom errors for ERC20 tokens.
 */
interface IERC20Errors {
    /**
     * @dev Indicates an error related to the current `balance` of a `sender`. Used in transfers.
     * @param sender Address whose tokens are being transferred.
     * @param balance Current balance for the interacting account.
     * @param needed Minimum amount required to perform a transfer.
     */
    error ERC20InsufficientBalance(address sender, uint256 balance, uint256 needed);

    /**
     * @dev Indicates a failure with the token `sender`. Used in transfers.
     * @param sender Address whose tokens are being transferred.
     */
    error ERC20InvalidSender(address sender);

    /**
     * @dev Indicates a failure with the token `receiver`. Used in transfers.
     * @param receiver Address to which tokens are being transferred.
     */
    error ERC20InvalidReceiver(address receiver);

    /**
     * @dev Indicates a failure with the `spender`’s `allowance`. Used in transfers.
     * @param spender Address that may be allowed to operate on tokens without being their owner.
     * @param allowance Amount of tokens a `spender` is allowed to operate with.
     * @param needed Minimum amount required to perform a transfer.
     */
    error ERC20InsufficientAllowance(address spender, uint256 allowance, uint256 needed);

    /**
     * @dev Indicates a failure with the `approver` of a token to be approved. Used in approvals.
     * @param approver Address initiating an approval operation.
     */
    error ERC20InvalidApprover(address approver);

    /**
     * @dev Indicates a failure with the `spender` to be approved. Used in approvals.
     * @param spender Address that may be allowed to operate on tokens without being their owner.
     */
    error ERC20InvalidSpender(address spender);
}

/**
 * @dev Standard ERC721 Errors
 * Interface of the https://eips.ethereum.org/EIPS/eip-6093[ERC-6093] custom errors for ERC721 tokens.
 */
interface IERC721Errors {
    /**
     * @dev Indicates that an address can't be an owner. For example, `address(0)` is a forbidden owner in EIP-20.
     * Used in balance queries.
     * @param owner Address of the current owner of a token.
     */
    error ERC721InvalidOwner(address owner);

    /**
     * @dev Indicates a `tokenId` whose `owner` is the zero address.
     * @param tokenId Identifier number of a token.
     */
    error ERC721NonexistentToken(uint256 tokenId);

    /**
     * @dev Indicates an error related to the ownership over a particular token. Used in transfers.
     * @param sender Address whose tokens are being transferred.
     * @param tokenId Identifier number of a token.
     * @param owner Address of the current owner of a token.
     */
    error ERC721IncorrectOwner(address sender, uint256 tokenId, address owner);

    /**
     * @dev Indicates a failure with the token `sender`. Used in transfers.
     * @param sender Address whose tokens are being transferred.
     */
    error ERC721InvalidSender(address sender);

    /**
     * @dev Indicates a failure with the token `receiver`. Used in transfers.
     * @param receiver Address to which tokens are being transferred.
     */
    error ERC721InvalidReceiver(address receiver);

    /**
     * @dev Indicates a failure with the `operator`’s approval. Used in transfers.
     * @param operator Address that may be allowed to operate on tokens without being their owner.
     * @param tokenId Identifier number of a token.
     */
    error ERC721InsufficientApproval(address operator, uint256 tokenId);

    /**
     * @dev Indicates a failure with the `approver` of a token to be approved. Used in approvals.
     * @param approver Address initiating an approval operation.
     */
    error ERC721InvalidApprover(address approver);

    /**
     * @dev Indicates a failure with the `operator` to be approved. Used in approvals.
     * @param operator Address that may be allowed to operate on tokens without being their owner.
     */
    error ERC721InvalidOperator(address operator);
}

/**
 * @dev Standard ERC1155 Errors
 * Interface of the https://eips.ethereum.org/EIPS/eip-6093[ERC-6093] custom errors for ERC1155 tokens.
 */
interface IERC1155Errors {
    /**
     * @dev Indicates an error related to the current `balance` of a `sender`. Used in transfers.
     * @param sender Address whose tokens are being transferred.
     * @param balance Current balance for the interacting account.
     * @param needed Minimum amount required to perform a transfer.
     * @param tokenId Identifier number of a token.
     */
    error ERC1155InsufficientBalance(address sender, uint256 balance, uint256 needed, uint256 tokenId);

    /**
     * @dev Indicates a failure with the token `sender`. Used in transfers.
     * @param sender Address whose tokens are being transferred.
     */
    error ERC1155InvalidSender(address sender);

    /**
     * @dev Indicates a failure with the token `receiver`. Used in transfers.
     * @param receiver Address to which tokens are being transferred.
     */
    error ERC1155InvalidReceiver(address receiver);

    /**
     * @dev Indicates a failure with the `operator`’s approval. Used in transfers.
     * @param operator Address that may be allowed to operate on tokens without being their owner.
     * @param owner Address of the current owner of a token.
     */
    error ERC1155MissingApprovalForAll(address operator, address owner);

    /**
     * @dev Indicates a failure with the `approver` of a token to be approved. Used in approvals.
     * @param approver Address initiating an approval operation.
     */
    error ERC1155InvalidApprover(address approver);

    /**
     * @dev Indicates a failure with the `operator` to be approved. Used in approvals.
     * @param operator Address that may be allowed to operate on tokens without being their owner.
     */
    error ERC1155InvalidOperator(address operator);

    /**
     * @dev Indicates an array length mismatch between ids and values in a safeBatchTransferFrom operation.
     * Used in batch transfers.
     * @param idsLength Length of the array of token identifiers
     * @param valuesLength Length of the array of token amounts
     */
    error ERC1155InvalidArrayLength(uint256 idsLength, uint256 valuesLength);
}

// node_modules/@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol

// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/extensions/IERC20Metadata.sol)

/**
 * @dev Interface for the optional metadata functions from the ERC20 standard.
 */
interface IERC20Metadata is IERC20 {
    /**
     * @dev Returns the name of the token.
     */
    function name() external view returns (string memory);

    /**
     * @dev Returns the symbol of the token.
     */
    function symbol() external view returns (string memory);

    /**
     * @dev Returns the decimals places of the token.
     */
    function decimals() external view returns (uint8);
}

// node_modules/dev-fraxswap/src/contracts/core/interfaces/IFraxswapFactory.sol

interface IFraxswapFactory is IUniswapV2Factory {
    function createPair(address tokenA, address tokenB, uint256 fee) external returns (address pair);
    function globalPause() external view returns (bool);
    function toggleGlobalPause() external;
}

// node_modules/dev-fraxswap/src/contracts/core/interfaces/IFraxswapPair.sol

/// @dev Fraxswap LP Pair Interface
interface IFraxswapPair is IUniswapV2Pair {
    // TWAMM
    struct TWAPObservation {
        uint256 timestamp;
        uint256 price0CumulativeLast;
        uint256 price1CumulativeLast;
    }

    function TWAPObservationHistory(uint256 index) external view returns (TWAPObservation memory);

    event LongTermSwap0To1(address indexed addr, uint256 orderId, uint256 amount0In, uint256 numberOfTimeIntervals);
    event LongTermSwap1To0(address indexed addr, uint256 orderId, uint256 amount1In, uint256 numberOfTimeIntervals);
    event CancelLongTermOrder(
        address indexed addr,
        uint256 orderId,
        address sellToken,
        uint256 unsoldAmount,
        address buyToken,
        uint256 purchasedAmount
    );
    event WithdrawProceedsFromLongTermOrder(
        address indexed addr,
        uint256 orderId,
        address indexed proceedToken,
        uint256 proceeds,
        bool orderExpired
    );

    function fee() external view returns (uint256);

    function longTermSwapFrom0To1(uint256 amount0In, uint256 numberOfTimeIntervals) external returns (uint256 orderId);
    function longTermSwapFrom1To0(uint256 amount1In, uint256 numberOfTimeIntervals) external returns (uint256 orderId);
    function cancelLongTermSwap(uint256 orderId) external;
    function withdrawProceedsFromLongTermSwap(
        uint256 orderId
    ) external returns (bool is_expired, address rewardTkn, uint256 totalReward);
    function executeVirtualOrders(uint256 blockTimestamp) external;

    function getAmountOut(uint256 amountIn, address tokenIn) external view returns (uint256);
    function getAmountIn(uint256 amountOut, address tokenOut) external view returns (uint256);

    function orderTimeInterval() external returns (uint256);
    function getTWAPHistoryLength() external view returns (uint256);
    function getTwammReserves()
        external
        view
        returns (
            uint112 _reserve0,
            uint112 _reserve1,
            uint32 _blockTimestampLast,
            uint112 _twammReserve0,
            uint112 _twammReserve1,
            uint256 _fee
        );
    function getReserveAfterTwamm(
        uint256 blockTimestamp
    )
        external
        view
        returns (
            uint112 _reserve0,
            uint112 _reserve1,
            uint256 lastVirtualOrderTimestamp,
            uint112 _twammReserve0,
            uint112 _twammReserve1
        );
    function getNextOrderID() external view returns (uint256);
    function getOrderIDsForUser(address user) external view returns (uint256[] memory);
    function getOrderIDsForUserLength(address user) external view returns (uint256);
    function twammUpToDate() external view returns (bool);
    function getTwammState()
        external
        view
        returns (
            uint256 token0Rate,
            uint256 token1Rate,
            uint256 lastVirtualOrderTimestamp,
            uint256 orderTimeInterval_rtn,
            uint256 rewardFactorPool0,
            uint256 rewardFactorPool1
        );
    function getTwammSalesRateEnding(
        uint256 _blockTimestamp
    ) external view returns (uint256 orderPool0SalesRateEnding, uint256 orderPool1SalesRateEnding);
    function getTwammRewardFactor(
        uint256 _blockTimestamp
    ) external view returns (uint256 rewardFactorPool0AtTimestamp, uint256 rewardFactorPool1AtTimestamp);
    function getTwammOrder(
        uint256 orderId
    )
        external
        view
        returns (
            uint256 id,
            uint256 creationTimestamp,
            uint256 expirationTimestamp,
            uint256 saleRate,
            address owner,
            address sellTokenAddr,
            address buyTokenAddr
        );
    function getTwammOrderProceedsView(
        uint256 orderId,
        uint256 blockTimestamp
    ) external view returns (bool orderExpired, uint256 totalReward);
    function getTwammOrderProceeds(uint256 orderId) external returns (bool orderExpired, uint256 totalReward);

    function togglePauseNewSwaps() external;
}

// node_modules/@openzeppelin/contracts/access/Ownable.sol

// OpenZeppelin Contracts (last updated v5.0.0) (access/Ownable.sol)

/**
 * @dev Contract module which provides a basic access control mechanism, where
 * there is an account (an owner) that can be granted exclusive access to
 * specific functions.
 *
 * The initial owner is set to the address provided by the deployer. This can
 * later be changed with {transferOwnership}.
 *
 * This module is used through inheritance. It will make available the modifier
 * `onlyOwner`, which can be applied to your functions to restrict their use to
 * the owner.
 */
abstract contract Ownable is Context {
    address private _owner;

    /**
     * @dev The caller account is not authorized to perform an operation.
     */
    error OwnableUnauthorizedAccount(address account);

    /**
     * @dev The owner is not a valid owner account. (eg. `address(0)`)
     */
    error OwnableInvalidOwner(address owner);

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    /**
     * @dev Initializes the contract setting the address provided by the deployer as the initial owner.
     */
    constructor(address initialOwner) {
        if (initialOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(initialOwner);
    }

    /**
     * @dev Throws if called by any account other than the owner.
     */
    modifier onlyOwner() {
        _checkOwner();
        _;
    }

    /**
     * @dev Returns the address of the current owner.
     */
    function owner() public view virtual returns (address) {
        return _owner;
    }

    /**
     * @dev Throws if the sender is not the owner.
     */
    function _checkOwner() internal view virtual {
        if (owner() != _msgSender()) {
            revert OwnableUnauthorizedAccount(_msgSender());
        }
    }

    /**
     * @dev Leaves the contract without owner. It will not be possible to call
     * `onlyOwner` functions. Can only be called by the current owner.
     *
     * NOTE: Renouncing ownership will leave the contract without an owner,
     * thereby disabling any functionality that is only available to the owner.
     */
    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Can only be called by the current owner.
     */
    function transferOwnership(address newOwner) public virtual onlyOwner {
        if (newOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(newOwner);
    }

    /**
     * @dev Transfers ownership of the contract to a new account (`newOwner`).
     * Internal function without access restriction.
     */
    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

// node_modules/@openzeppelin/contracts/utils/ShortStrings.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/ShortStrings.sol)

// | string  | 0xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA   |
// | length  | 0x                                                              BB |
type ShortString is bytes32;

/**
 * @dev This library provides functions to convert short memory strings
 * into a `ShortString` type that can be used as an immutable variable.
 *
 * Strings of arbitrary length can be optimized using this library if
 * they are short enough (up to 31 bytes) by packing them with their
 * length (1 byte) in a single EVM word (32 bytes). Additionally, a
 * fallback mechanism can be used for every other case.
 *
 * Usage example:
 *
 * ```solidity
 * contract Named {
 *     using ShortStrings for *;
 *
 *     ShortString private immutable _name;
 *     string private _nameFallback;
 *
 *     constructor(string memory contractName) {
 *         _name = contractName.toShortStringWithFallback(_nameFallback);
 *     }
 *
 *     function name() external view returns (string memory) {
 *         return _name.toStringWithFallback(_nameFallback);
 *     }
 * }
 * ```
 */
library ShortStrings {
    // Used as an identifier for strings longer than 31 bytes.
    bytes32 private constant FALLBACK_SENTINEL = 0x00000000000000000000000000000000000000000000000000000000000000FF;

    error StringTooLong(string str);
    error InvalidShortString();

    /**
     * @dev Encode a string of at most 31 chars into a `ShortString`.
     *
     * This will trigger a `StringTooLong` error is the input string is too long.
     */
    function toShortString(string memory str) internal pure returns (ShortString) {
        bytes memory bstr = bytes(str);
        if (bstr.length > 31) {
            revert StringTooLong(str);
        }
        return ShortString.wrap(bytes32(uint256(bytes32(bstr)) | bstr.length));
    }

    /**
     * @dev Decode a `ShortString` back to a "normal" string.
     */
    function toString(ShortString sstr) internal pure returns (string memory) {
        uint256 len = byteLength(sstr);
        // using `new string(len)` would work locally but is not memory safe.
        string memory str = new string(32);
        /// @solidity memory-safe-assembly
        assembly {
            mstore(str, len)
            mstore(add(str, 0x20), sstr)
        }
        return str;
    }

    /**
     * @dev Return the length of a `ShortString`.
     */
    function byteLength(ShortString sstr) internal pure returns (uint256) {
        uint256 result = uint256(ShortString.unwrap(sstr)) & 0xFF;
        if (result > 31) {
            revert InvalidShortString();
        }
        return result;
    }

    /**
     * @dev Encode a string into a `ShortString`, or write it to storage if it is too long.
     */
    function toShortStringWithFallback(string memory value, string storage store) internal returns (ShortString) {
        if (bytes(value).length < 32) {
            return toShortString(value);
        } else {
            StorageSlot.getStringSlot(store).value = value;
            return ShortString.wrap(FALLBACK_SENTINEL);
        }
    }

    /**
     * @dev Decode a string that was encoded to `ShortString` or written to storage using {setWithFallback}.
     */
    function toStringWithFallback(ShortString value, string storage store) internal pure returns (string memory) {
        if (ShortString.unwrap(value) != FALLBACK_SENTINEL) {
            return toString(value);
        } else {
            return store;
        }
    }

    /**
     * @dev Return the length of a string that was encoded to `ShortString` or written to storage using
     * {setWithFallback}.
     *
     * WARNING: This will return the "byte length" of the string. This may not reflect the actual length in terms of
     * actual characters as the UTF-8 encoding of a single character can span over multiple bytes.
     */
    function byteLengthWithFallback(ShortString value, string storage store) internal view returns (uint256) {
        if (ShortString.unwrap(value) != FALLBACK_SENTINEL) {
            return byteLength(value);
        } else {
            return bytes(store).length;
        }
    }
}

// src/contracts/interfaces/IBAMMFactory.sol

interface IBAMMFactory {
    // State variables
    function iFraxswapFactory() external view returns (IFraxswapFactory);
    function routerMultihop() external view returns (address);
    function fraxswapOracle() external view returns (address);
    function variableInterestRate() external view returns (address);
    function isBamm(address bamm) external view returns (bool exists);
    function pairToBamm(address pair) external view returns (address bamm);
    function feeTo() external view returns (address);

    // Functions
    function version() external pure returns (uint256 _major, uint256 _minor, uint256 _patch);
    function createBamm(address _pair) external returns (address bamm);
    function bammsArray() external view returns (address[] memory);
    function bammsLength() external view returns (uint256);
    function setFeeTo(address _feeTo) external;

    // Events
    event BammCreated(address pair, address bamm);

    // Errors
    error Create2Failed();
    error BammAlreadyCreated();
    error PairNotFromFraxswapFactory();
    error NotBAMM();
}

// src/contracts/interfaces/IFraxswapOracle.sol

interface IFraxswapOracle {
    function getPrice(
        IFraxswapPair pool,
        uint256 period,
        uint256 rounds,
        uint256 maxDiffPerc
    ) external view returns (uint256 result0, uint256 result1);

    function getPrice0(
        IFraxswapPair pool,
        uint256 period,
        uint256 rounds,
        uint256 maxDiffPerc
    ) external view returns (uint256 result0);

    function getPrice1(
        IFraxswapPair pool,
        uint256 period,
        uint256 rounds,
        uint256 maxDiffPerc
    ) external view returns (uint256 result1);

    function mulDecode(uint224 value) external pure returns (uint256 result);
}

// node_modules/@openzeppelin/contracts/utils/Strings.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/Strings.sol)

/**
 * @dev String operations.
 */
library Strings {
    bytes16 private constant HEX_DIGITS = "0123456789abcdef";
    uint8 private constant ADDRESS_LENGTH = 20;

    /**
     * @dev The `value` string doesn't fit in the specified `length`.
     */
    error StringsInsufficientHexLength(uint256 value, uint256 length);

    /**
     * @dev Converts a `uint256` to its ASCII `string` decimal representation.
     */
    function toString(uint256 value) internal pure returns (string memory) {
        unchecked {
            uint256 length = Math.log10(value) + 1;
            string memory buffer = new string(length);
            uint256 ptr;
            /// @solidity memory-safe-assembly
            assembly {
                ptr := add(buffer, add(32, length))
            }
            while (true) {
                ptr--;
                /// @solidity memory-safe-assembly
                assembly {
                    mstore8(ptr, byte(mod(value, 10), HEX_DIGITS))
                }
                value /= 10;
                if (value == 0) break;
            }
            return buffer;
        }
    }

    /**
     * @dev Converts a `int256` to its ASCII `string` decimal representation.
     */
    function toStringSigned(int256 value) internal pure returns (string memory) {
        return string.concat(value < 0 ? "-" : "", toString(SignedMath.abs(value)));
    }

    /**
     * @dev Converts a `uint256` to its ASCII `string` hexadecimal representation.
     */
    function toHexString(uint256 value) internal pure returns (string memory) {
        unchecked {
            return toHexString(value, Math.log256(value) + 1);
        }
    }

    /**
     * @dev Converts a `uint256` to its ASCII `string` hexadecimal representation with fixed length.
     */
    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        uint256 localValue = value;
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = HEX_DIGITS[localValue & 0xf];
            localValue >>= 4;
        }
        if (localValue != 0) {
            revert StringsInsufficientHexLength(value, length);
        }
        return string(buffer);
    }

    /**
     * @dev Converts an `address` with fixed length of 20 bytes to its not checksummed ASCII `string` hexadecimal
     * representation.
     */
    function toHexString(address addr) internal pure returns (string memory) {
        return toHexString(uint256(uint160(addr)), ADDRESS_LENGTH);
    }

    /**
     * @dev Returns true if the two strings are equal.
     */
    function equal(string memory a, string memory b) internal pure returns (bool) {
        return bytes(a).length == bytes(b).length && keccak256(bytes(a)) == keccak256(bytes(b));
    }
}

// node_modules/@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/cryptography/MessageHashUtils.sol)

/**
 * @dev Signature message hash utilities for producing digests to be consumed by {ECDSA} recovery or signing.
 *
 * The library provides methods for generating a hash of a message that conforms to the
 * https://eips.ethereum.org/EIPS/eip-191[EIP 191] and https://eips.ethereum.org/EIPS/eip-712[EIP 712]
 * specifications.
 */
library MessageHashUtils {
    /**
     * @dev Returns the keccak256 digest of an EIP-191 signed data with version
     * `0x45` (`personal_sign` messages).
     *
     * The digest is calculated by prefixing a bytes32 `messageHash` with
     * `"\x19Ethereum Signed Message:\n32"` and hashing the result. It corresponds with the
     * hash signed when using the https://eth.wiki/json-rpc/API#eth_sign[`eth_sign`] JSON-RPC method.
     *
     * NOTE: The `messageHash` parameter is intended to be the result of hashing a raw message with
     * keccak256, although any bytes32 value can be safely used because the final digest will
     * be re-hashed.
     *
     * See {ECDSA-recover}.
     */
    function toEthSignedMessageHash(bytes32 messageHash) internal pure returns (bytes32 digest) {
        /// @solidity memory-safe-assembly
        assembly {
            mstore(0x00, "\x19Ethereum Signed Message:\n32") // 32 is the bytes-length of messageHash
            mstore(0x1c, messageHash) // 0x1c (28) is the length of the prefix
            digest := keccak256(0x00, 0x3c) // 0x3c is the length of the prefix (0x1c) + messageHash (0x20)
        }
    }

    /**
     * @dev Returns the keccak256 digest of an EIP-191 signed data with version
     * `0x45` (`personal_sign` messages).
     *
     * The digest is calculated by prefixing an arbitrary `message` with
     * `"\x19Ethereum Signed Message:\n" + len(message)` and hashing the result. It corresponds with the
     * hash signed when using the https://eth.wiki/json-rpc/API#eth_sign[`eth_sign`] JSON-RPC method.
     *
     * See {ECDSA-recover}.
     */
    function toEthSignedMessageHash(bytes memory message) internal pure returns (bytes32) {
        return
            keccak256(bytes.concat("\x19Ethereum Signed Message:\n", bytes(Strings.toString(message.length)), message));
    }

    /**
     * @dev Returns the keccak256 digest of an EIP-191 signed data with version
     * `0x00` (data with intended validator).
     *
     * The digest is calculated by prefixing an arbitrary `data` with `"\x19\x00"` and the intended
     * `validator` address. Then hashing the result.
     *
     * See {ECDSA-recover}.
     */
    function toDataWithIntendedValidatorHash(address validator, bytes memory data) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(hex"19_00", validator, data));
    }

    /**
     * @dev Returns the keccak256 digest of an EIP-712 typed data (EIP-191 version `0x01`).
     *
     * The digest is calculated from a `domainSeparator` and a `structHash`, by prefixing them with
     * `\x19\x01` and hashing the result. It corresponds to the hash signed by the
     * https://eips.ethereum.org/EIPS/eip-712[`eth_signTypedData`] JSON-RPC method as part of EIP-712.
     *
     * See {ECDSA-recover}.
     */
    function toTypedDataHash(bytes32 domainSeparator, bytes32 structHash) internal pure returns (bytes32 digest) {
        /// @solidity memory-safe-assembly
        assembly {
            let ptr := mload(0x40)
            mstore(ptr, hex"19_01")
            mstore(add(ptr, 0x02), domainSeparator)
            mstore(add(ptr, 0x22), structHash)
            digest := keccak256(ptr, 0x42)
        }
    }
}

// node_modules/@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol

// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/utils/SafeERC20.sol)

/**
 * @title SafeERC20
 * @dev Wrappers around ERC20 operations that throw on failure (when the token
 * contract returns false). Tokens that return no value (and instead revert or
 * throw on failure) are also supported, non-reverting calls are assumed to be
 * successful.
 * To use this library you can add a `using SafeERC20 for IERC20;` statement to your contract,
 * which allows you to call the safe operations as `token.safeTransfer(...)`, etc.
 */
library SafeERC20 {
    using Address for address;

    /**
     * @dev An operation with an ERC20 token failed.
     */
    error SafeERC20FailedOperation(address token);

    /**
     * @dev Indicates a failed `decreaseAllowance` request.
     */
    error SafeERC20FailedDecreaseAllowance(address spender, uint256 currentAllowance, uint256 requestedDecrease);

    /**
     * @dev Transfer `value` amount of `token` from the calling contract to `to`. If `token` returns no value,
     * non-reverting calls are assumed to be successful.
     */
    function safeTransfer(IERC20 token, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeCall(token.transfer, (to, value)));
    }

    /**
     * @dev Transfer `value` amount of `token` from `from` to `to`, spending the approval given by `from` to the
     * calling contract. If `token` returns no value, non-reverting calls are assumed to be successful.
     */
    function safeTransferFrom(IERC20 token, address from, address to, uint256 value) internal {
        _callOptionalReturn(token, abi.encodeCall(token.transferFrom, (from, to, value)));
    }

    /**
     * @dev Increase the calling contract's allowance toward `spender` by `value`. If `token` returns no value,
     * non-reverting calls are assumed to be successful.
     */
    function safeIncreaseAllowance(IERC20 token, address spender, uint256 value) internal {
        uint256 oldAllowance = token.allowance(address(this), spender);
        forceApprove(token, spender, oldAllowance + value);
    }

    /**
     * @dev Decrease the calling contract's allowance toward `spender` by `requestedDecrease`. If `token` returns no
     * value, non-reverting calls are assumed to be successful.
     */
    function safeDecreaseAllowance(IERC20 token, address spender, uint256 requestedDecrease) internal {
        unchecked {
            uint256 currentAllowance = token.allowance(address(this), spender);
            if (currentAllowance < requestedDecrease) {
                revert SafeERC20FailedDecreaseAllowance(spender, currentAllowance, requestedDecrease);
            }
            forceApprove(token, spender, currentAllowance - requestedDecrease);
        }
    }

    /**
     * @dev Set the calling contract's allowance toward `spender` to `value`. If `token` returns no value,
     * non-reverting calls are assumed to be successful. Meant to be used with tokens that require the approval
     * to be set to zero before setting it to a non-zero value, such as USDT.
     */
    function forceApprove(IERC20 token, address spender, uint256 value) internal {
        bytes memory approvalCall = abi.encodeCall(token.approve, (spender, value));

        if (!_callOptionalReturnBool(token, approvalCall)) {
            _callOptionalReturn(token, abi.encodeCall(token.approve, (spender, 0)));
            _callOptionalReturn(token, approvalCall);
        }
    }

    /**
     * @dev Imitates a Solidity high-level call (i.e. a regular function call to a contract), relaxing the requirement
     * on the return value: the return value is optional (but if data is returned, it must not be false).
     * @param token The token targeted by the call.
     * @param data The call data (encoded using abi.encode or one of its variants).
     */
    function _callOptionalReturn(IERC20 token, bytes memory data) private {
        // We need to perform a low level call here, to bypass Solidity's return data size checking mechanism, since
        // we're implementing it ourselves. We use {Address-functionCall} to perform this call, which verifies that
        // the target address contains contract code and also asserts for success in the low-level call.

        bytes memory returndata = address(token).functionCall(data);
        if (returndata.length != 0 && !abi.decode(returndata, (bool))) {
            revert SafeERC20FailedOperation(address(token));
        }
    }

    /**
     * @dev Imitates a Solidity high-level call (i.e. a regular function call to a contract), relaxing the requirement
     * on the return value: the return value is optional (but if data is returned, it must not be false).
     * @param token The token targeted by the call.
     * @param data The call data (encoded using abi.encode or one of its variants).
     *
     * This is a variant of {_callOptionalReturn} that silents catches all reverts and returns a bool instead.
     */
    function _callOptionalReturnBool(IERC20 token, bytes memory data) private returns (bool) {
        // We need to perform a low level call here, to bypass Solidity's return data size checking mechanism, since
        // we're implementing it ourselves. We cannot use {Address-functionCall} here since this should return false
        // and not revert is the subcall reverts.

        (bool success, bytes memory returndata) = address(token).call(data);
        return success && (returndata.length == 0 || abi.decode(returndata, (bool))) && address(token).code.length > 0;
    }
}

// node_modules/@openzeppelin/contracts/token/ERC20/ERC20.sol

// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/ERC20.sol)

/**
 * @dev Implementation of the {IERC20} interface.
 *
 * This implementation is agnostic to the way tokens are created. This means
 * that a supply mechanism has to be added in a derived contract using {_mint}.
 *
 * TIP: For a detailed writeup see our guide
 * https://forum.openzeppelin.com/t/how-to-implement-erc20-supply-mechanisms/226[How
 * to implement supply mechanisms].
 *
 * The default value of {decimals} is 18. To change this, you should override
 * this function so it returns a different value.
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
 */
abstract contract ERC20 is Context, IERC20, IERC20Metadata, IERC20Errors {
    mapping(address account => uint256) private _balances;

    mapping(address account => mapping(address spender => uint256)) private _allowances;

    uint256 private _totalSupply;

    string private _name;
    string private _symbol;

    /**
     * @dev Sets the values for {name} and {symbol}.
     *
     * All two of these values are immutable: they can only be set once during
     * construction.
     */
    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
    }

    /**
     * @dev Returns the name of the token.
     */
    function name() public view virtual returns (string memory) {
        return _name;
    }

    /**
     * @dev Returns the symbol of the token, usually a shorter version of the
     * name.
     */
    function symbol() public view virtual returns (string memory) {
        return _symbol;
    }

    /**
     * @dev Returns the number of decimals used to get its user representation.
     * For example, if `decimals` equals `2`, a balance of `505` tokens should
     * be displayed to a user as `5.05` (`505 / 10 ** 2`).
     *
     * Tokens usually opt for a value of 18, imitating the relationship between
     * Ether and Wei. This is the default value returned by this function, unless
     * it's overridden.
     *
     * NOTE: This information is only used for _display_ purposes: it in
     * no way affects any of the arithmetic of the contract, including
     * {IERC20-balanceOf} and {IERC20-transfer}.
     */
    function decimals() public view virtual returns (uint8) {
        return 18;
    }

    /**
     * @dev See {IERC20-totalSupply}.
     */
    function totalSupply() public view virtual returns (uint256) {
        return _totalSupply;
    }

    /**
     * @dev See {IERC20-balanceOf}.
     */
    function balanceOf(address account) public view virtual returns (uint256) {
        return _balances[account];
    }

    /**
     * @dev See {IERC20-transfer}.
     *
     * Requirements:
     *
     * - `to` cannot be the zero address.
     * - the caller must have a balance of at least `value`.
     */
    function transfer(address to, uint256 value) public virtual returns (bool) {
        address owner = _msgSender();
        _transfer(owner, to, value);
        return true;
    }

    /**
     * @dev See {IERC20-allowance}.
     */
    function allowance(address owner, address spender) public view virtual returns (uint256) {
        return _allowances[owner][spender];
    }

    /**
     * @dev See {IERC20-approve}.
     *
     * NOTE: If `value` is the maximum `uint256`, the allowance is not updated on
     * `transferFrom`. This is semantically equivalent to an infinite approval.
     *
     * Requirements:
     *
     * - `spender` cannot be the zero address.
     */
    function approve(address spender, uint256 value) public virtual returns (bool) {
        address owner = _msgSender();
        _approve(owner, spender, value);
        return true;
    }

    /**
     * @dev See {IERC20-transferFrom}.
     *
     * Emits an {Approval} event indicating the updated allowance. This is not
     * required by the EIP. See the note at the beginning of {ERC20}.
     *
     * NOTE: Does not update the allowance if the current allowance
     * is the maximum `uint256`.
     *
     * Requirements:
     *
     * - `from` and `to` cannot be the zero address.
     * - `from` must have a balance of at least `value`.
     * - the caller must have allowance for ``from``'s tokens of at least
     * `value`.
     */
    function transferFrom(address from, address to, uint256 value) public virtual returns (bool) {
        address spender = _msgSender();
        _spendAllowance(from, spender, value);
        _transfer(from, to, value);
        return true;
    }

    /**
     * @dev Moves a `value` amount of tokens from `from` to `to`.
     *
     * This internal function is equivalent to {transfer}, and can be used to
     * e.g. implement automatic token fees, slashing mechanisms, etc.
     *
     * Emits a {Transfer} event.
     *
     * NOTE: This function is not virtual, {_update} should be overridden instead.
     */
    function _transfer(address from, address to, uint256 value) internal {
        if (from == address(0)) {
            revert ERC20InvalidSender(address(0));
        }
        if (to == address(0)) {
            revert ERC20InvalidReceiver(address(0));
        }
        _update(from, to, value);
    }

    /**
     * @dev Transfers a `value` amount of tokens from `from` to `to`, or alternatively mints (or burns) if `from`
     * (or `to`) is the zero address. All customizations to transfers, mints, and burns should be done by overriding
     * this function.
     *
     * Emits a {Transfer} event.
     */
    function _update(address from, address to, uint256 value) internal virtual {
        if (from == address(0)) {
            // Overflow check required: The rest of the code assumes that totalSupply never overflows
            _totalSupply += value;
        } else {
            uint256 fromBalance = _balances[from];
            if (fromBalance < value) {
                revert ERC20InsufficientBalance(from, fromBalance, value);
            }
            unchecked {
                // Overflow not possible: value <= fromBalance <= totalSupply.
                _balances[from] = fromBalance - value;
            }
        }

        if (to == address(0)) {
            unchecked {
                // Overflow not possible: value <= totalSupply or value <= fromBalance <= totalSupply.
                _totalSupply -= value;
            }
        } else {
            unchecked {
                // Overflow not possible: balance + value is at most totalSupply, which we know fits into a uint256.
                _balances[to] += value;
            }
        }

        emit Transfer(from, to, value);
    }

    /**
     * @dev Creates a `value` amount of tokens and assigns them to `account`, by transferring it from address(0).
     * Relies on the `_update` mechanism
     *
     * Emits a {Transfer} event with `from` set to the zero address.
     *
     * NOTE: This function is not virtual, {_update} should be overridden instead.
     */
    function _mint(address account, uint256 value) internal {
        if (account == address(0)) {
            revert ERC20InvalidReceiver(address(0));
        }
        _update(address(0), account, value);
    }

    /**
     * @dev Destroys a `value` amount of tokens from `account`, lowering the total supply.
     * Relies on the `_update` mechanism.
     *
     * Emits a {Transfer} event with `to` set to the zero address.
     *
     * NOTE: This function is not virtual, {_update} should be overridden instead
     */
    function _burn(address account, uint256 value) internal {
        if (account == address(0)) {
            revert ERC20InvalidSender(address(0));
        }
        _update(account, address(0), value);
    }

    /**
     * @dev Sets `value` as the allowance of `spender` over the `owner` s tokens.
     *
     * This internal function is equivalent to `approve`, and can be used to
     * e.g. set automatic allowances for certain subsystems, etc.
     *
     * Emits an {Approval} event.
     *
     * Requirements:
     *
     * - `owner` cannot be the zero address.
     * - `spender` cannot be the zero address.
     *
     * Overrides to this logic should be done to the variant with an additional `bool emitEvent` argument.
     */
    function _approve(address owner, address spender, uint256 value) internal {
        _approve(owner, spender, value, true);
    }

    /**
     * @dev Variant of {_approve} with an optional flag to enable or disable the {Approval} event.
     *
     * By default (when calling {_approve}) the flag is set to true. On the other hand, approval changes made by
     * `_spendAllowance` during the `transferFrom` operation set the flag to false. This saves gas by not emitting any
     * `Approval` event during `transferFrom` operations.
     *
     * Anyone who wishes to continue emitting `Approval` events on the`transferFrom` operation can force the flag to
     * true using the following override:
     * ```
     * function _approve(address owner, address spender, uint256 value, bool) internal virtual override {
     *     super._approve(owner, spender, value, true);
     * }
     * ```
     *
     * Requirements are the same as {_approve}.
     */
    function _approve(address owner, address spender, uint256 value, bool emitEvent) internal virtual {
        if (owner == address(0)) {
            revert ERC20InvalidApprover(address(0));
        }
        if (spender == address(0)) {
            revert ERC20InvalidSpender(address(0));
        }
        _allowances[owner][spender] = value;
        if (emitEvent) {
            emit Approval(owner, spender, value);
        }
    }

    /**
     * @dev Updates `owner` s allowance for `spender` based on spent `value`.
     *
     * Does not update the allowance value in case of infinite allowance.
     * Revert if not enough allowance is available.
     *
     * Does not emit an {Approval} event.
     */
    function _spendAllowance(address owner, address spender, uint256 value) internal virtual {
        uint256 currentAllowance = allowance(owner, spender);
        if (currentAllowance != type(uint256).max) {
            if (currentAllowance < value) {
                revert ERC20InsufficientAllowance(spender, currentAllowance, value);
            }
            unchecked {
                _approve(owner, spender, currentAllowance - value, false);
            }
        }
    }
}

// src/contracts/interfaces/IBAMMERC20.sol

interface IBAMMERC20 is IERC20 {
    function mint(address account, uint256 value) external;
    function burn(address account, uint256 value) external;
}

// node_modules/@openzeppelin/contracts/utils/cryptography/EIP712.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/cryptography/EIP712.sol)

/**
 * @dev https://eips.ethereum.org/EIPS/eip-712[EIP 712] is a standard for hashing and signing of typed structured data.
 *
 * The encoding scheme specified in the EIP requires a domain separator and a hash of the typed structured data, whose
 * encoding is very generic and therefore its implementation in Solidity is not feasible, thus this contract
 * does not implement the encoding itself. Protocols need to implement the type-specific encoding they need in order to
 * produce the hash of their typed data using a combination of `abi.encode` and `keccak256`.
 *
 * This contract implements the EIP 712 domain separator ({_domainSeparatorV4}) that is used as part of the encoding
 * scheme, and the final step of the encoding to obtain the message digest that is then signed via ECDSA
 * ({_hashTypedDataV4}).
 *
 * The implementation of the domain separator was designed to be as efficient as possible while still properly updating
 * the chain id to protect against replay attacks on an eventual fork of the chain.
 *
 * NOTE: This contract implements the version of the encoding known as "v4", as implemented by the JSON RPC method
 * https://docs.metamask.io/guide/signing-data.html[`eth_signTypedDataV4` in MetaMask].
 *
 * NOTE: In the upgradeable version of this contract, the cached values will correspond to the address, and the domain
 * separator of the implementation contract. This will cause the {_domainSeparatorV4} function to always rebuild the
 * separator from the immutable values, which is cheaper than accessing a cached version in cold storage.
 *
 * @custom:oz-upgrades-unsafe-allow state-variable-immutable
 */
abstract contract EIP712 is IERC5267 {
    using ShortStrings for *;

    bytes32 private constant TYPE_HASH =
        keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");

    // Cache the domain separator as an immutable value, but also store the chain id that it corresponds to, in order to
    // invalidate the cached domain separator if the chain id changes.
    bytes32 private immutable _cachedDomainSeparator;
    uint256 private immutable _cachedChainId;
    address private immutable _cachedThis;

    bytes32 private immutable _hashedName;
    bytes32 private immutable _hashedVersion;

    ShortString private immutable _name;
    ShortString private immutable _version;
    string private _nameFallback;
    string private _versionFallback;

    /**
     * @dev Initializes the domain separator and parameter caches.
     *
     * The meaning of `name` and `version` is specified in
     * https://eips.ethereum.org/EIPS/eip-712#definition-of-domainseparator[EIP 712]:
     *
     * - `name`: the user readable name of the signing domain, i.e. the name of the DApp or the protocol.
     * - `version`: the current major version of the signing domain.
     *
     * NOTE: These parameters cannot be changed except through a xref:learn::upgrading-smart-contracts.adoc[smart
     * contract upgrade].
     */
    constructor(string memory name, string memory version) {
        _name = name.toShortStringWithFallback(_nameFallback);
        _version = version.toShortStringWithFallback(_versionFallback);
        _hashedName = keccak256(bytes(name));
        _hashedVersion = keccak256(bytes(version));

        _cachedChainId = block.chainid;
        _cachedDomainSeparator = _buildDomainSeparator();
        _cachedThis = address(this);
    }

    /**
     * @dev Returns the domain separator for the current chain.
     */
    function _domainSeparatorV4() internal view returns (bytes32) {
        if (address(this) == _cachedThis && block.chainid == _cachedChainId) {
            return _cachedDomainSeparator;
        } else {
            return _buildDomainSeparator();
        }
    }

    function _buildDomainSeparator() private view returns (bytes32) {
        return keccak256(abi.encode(TYPE_HASH, _hashedName, _hashedVersion, block.chainid, address(this)));
    }

    /**
     * @dev Given an already https://eips.ethereum.org/EIPS/eip-712#definition-of-hashstruct[hashed struct], this
     * function returns the hash of the fully encoded EIP712 message for this domain.
     *
     * This hash can be used together with {ECDSA-recover} to obtain the signer of a message. For example:
     *
     * ```solidity
     * bytes32 digest = _hashTypedDataV4(keccak256(abi.encode(
     *     keccak256("Mail(address to,string contents)"),
     *     mailTo,
     *     keccak256(bytes(mailContents))
     * )));
     * address signer = ECDSA.recover(digest, signature);
     * ```
     */
    function _hashTypedDataV4(bytes32 structHash) internal view virtual returns (bytes32) {
        return MessageHashUtils.toTypedDataHash(_domainSeparatorV4(), structHash);
    }

    /**
     * @dev See {IERC-5267}.
     */
    function eip712Domain()
        public
        view
        virtual
        returns (
            bytes1 fields,
            string memory name,
            string memory version,
            uint256 chainId,
            address verifyingContract,
            bytes32 salt,
            uint256[] memory extensions
        )
    {
        return (
            hex"0f", // 01111
            _EIP712Name(),
            _EIP712Version(),
            block.chainid,
            address(this),
            bytes32(0),
            new uint256[](0)
        );
    }

    /**
     * @dev The name parameter for the EIP712 domain.
     *
     * NOTE: By default this function reads _name which is an immutable value.
     * It only reads from storage if necessary (in case the value is too large to fit in a ShortString).
     */
    // solhint-disable-next-line func-name-mixedcase
    function _EIP712Name() internal view returns (string memory) {
        return _name.toStringWithFallback(_nameFallback);
    }

    /**
     * @dev The version parameter for the EIP712 domain.
     *
     * NOTE: By default this function reads _version which is an immutable value.
     * It only reads from storage if necessary (in case the value is too large to fit in a ShortString).
     */
    // solhint-disable-next-line func-name-mixedcase
    function _EIP712Version() internal view returns (string memory) {
        return _version.toStringWithFallback(_versionFallback);
    }
}

// node_modules/@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol

// OpenZeppelin Contracts (last updated v5.0.0) (token/ERC20/extensions/ERC20Permit.sol)

/**
 * @dev Implementation of the ERC20 Permit extension allowing approvals to be made via signatures, as defined in
 * https://eips.ethereum.org/EIPS/eip-2612[EIP-2612].
 *
 * Adds the {permit} method, which can be used to change an account's ERC20 allowance (see {IERC20-allowance}) by
 * presenting a message signed by the account. By not relying on `{IERC20-approve}`, the token holder account doesn't
 * need to send a transaction, and thus is not required to hold Ether at all.
 */
abstract contract ERC20Permit is ERC20, IERC20Permit, EIP712, Nonces {
    bytes32 private constant PERMIT_TYPEHASH =
        keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)");

    /**
     * @dev Permit deadline has expired.
     */
    error ERC2612ExpiredSignature(uint256 deadline);

    /**
     * @dev Mismatched signature.
     */
    error ERC2612InvalidSigner(address signer, address owner);

    /**
     * @dev Initializes the {EIP712} domain separator using the `name` parameter, and setting `version` to `"1"`.
     *
     * It's a good idea to use the same `name` that is defined as the ERC20 token name.
     */
    constructor(string memory name) EIP712(name, "1") {}

    /**
     * @inheritdoc IERC20Permit
     */
    function permit(
        address owner,
        address spender,
        uint256 value,
        uint256 deadline,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) public virtual {
        if (block.timestamp > deadline) {
            revert ERC2612ExpiredSignature(deadline);
        }

        bytes32 structHash = keccak256(abi.encode(PERMIT_TYPEHASH, owner, spender, value, _useNonce(owner), deadline));

        bytes32 hash = _hashTypedDataV4(structHash);

        address signer = ECDSA.recover(hash, v, r, s);
        if (signer != owner) {
            revert ERC2612InvalidSigner(signer, owner);
        }

        _approve(owner, spender, value);
    }

    /**
     * @inheritdoc IERC20Permit
     */
    function nonces(address owner) public view virtual override(IERC20Permit, Nonces) returns (uint256) {
        return super.nonces(owner);
    }

    /**
     * @inheritdoc IERC20Permit
     */
    // solhint-disable-next-line func-name-mixedcase
    function DOMAIN_SEPARATOR() external view virtual returns (bytes32) {
        return _domainSeparatorV4();
    }
}

// src/contracts/BAMMERC20.sol

/// @dev supports OZ 5.0 interface
contract BAMMERC20 is IBAMMERC20, ERC20Permit, Ownable {
    /// @notice Additional variables for name lookup
    IERC20Metadata public immutable token0;
    IERC20Metadata public immutable token1;
    string public id;

    constructor(address token0_, address token1_, string memory id_) ERC20("", "") ERC20Permit("") Ownable(msg.sender) {
        id = id_;
        token0 = IERC20Metadata(token0_);
        token1 = IERC20Metadata(token1_);
    }

    function mint(address account, uint256 value) external onlyOwner {
        _mint(account, value);
    }

    function burn(address account, uint256 value) external onlyOwner {
        _burn(account, value);
    }

    // ############################################
    // ############## VIEW OVERRIDES  #############
    // ############################################

    function ticker() internal view returns (string memory) {
        return string.concat(token0.symbol(), "/", token1.symbol());
    }

    function symbol() public view override returns (string memory) {
        return string.concat("BAMM_", ticker());
    }

    function name() public view override returns (string memory) {
        return string.concat("BAMM_", id, "_", ticker(), " Fraxswap V2");
    }
}

// src/contracts/interfaces/IBAMM.sol

interface IBAMM {
    // #####################################
    // ############## Errors ###############
    // #####################################

    error CannotWithdrawToSelf();
    error InsufficientAmount();
    error ZeroLiquidityMinted();
    error NotSolvent();
    error Solvent();
    error IncorrectSwapTokens();
    error InvalidVault();
    error InvalidUtilityRate();
    error OraclePriceDeviated();
    error IncorrectAmountOutMinimum();
    error InvalidRent();
    error NotFactory();
    error NoBAMMTokensMinted();

    // #####################################
    // ############## Structs ##############
    // #####################################

    /// @notice Details for a user's vault
    struct Vault {
        int256 token0; // Token 0 in the LP
        int256 token1; // Token 1 in the LP
        int256 rented; // SQRT(#token0 * #token1) that is rented
    }

    /// @notice Function parameter pack for various actions. Different parts may be empty for different actions.
    struct Action {
        int256 token0Amount; // Amount of token 0. Positive = add to vault. Negative = remove from vault
        int256 token1Amount; // Amount of token 1. Positive = add to vault. Negative = remove from vault
        int256 rent; // SQRT(#token0 * #token1). Positive if borrowing, negative if repaying
        address to; // A destination address
        uint256 token0AmountMin; // Minimum amount of token 0 expected
        uint256 token1AmountMin; // Minimum amount of token 1 expected
        bool closePosition; // Whether to close the position or not
        bool approveMax; // Whether to approve max (e.g. uint256(-1) or similar)
        uint8 v; // Part of a signature
        bytes32 r; // Part of a signature
        bytes32 s; // Part of a signature
        uint256 deadline; // Deadline of this action
    }

    // #####################################
    // ######### State variables ###########
    // #####################################

    function iBammErc20() external view returns (BAMMERC20);
    function token0() external view returns (IERC20);
    function token1() external view returns (IERC20);
    function pair() external view returns (IFraxswapPair);
    function routerMultihop() external view returns (IFraxswapRouterMultihop);
    function fraxswapOracle() external view returns (IFraxswapOracle);
    function factory() external view returns (address);
    function sqrtRented() external view returns (int256);
    function rentedMultiplier() external view returns (uint256);
    function timeSinceLastInterestPayment() external view returns (uint256);
    function fullUtilizationRate() external view returns (uint256);
    function variableInterestRate() external view returns (IVariableInterestRate);
    function getUserVault(address user) external view returns (Vault memory vault);

    // #####################################
    // ############ Functions ##############
    // #####################################

    function version() external pure returns (uint256 major, uint256 minor, uint256 patch);
    function mint(address to, uint256 lpIn) external returns (uint256 bammOut);
    function redeem(address to, uint256 bammIn) external returns (uint256 lpOut);
    function executeActions(Action memory action) external returns (Vault memory vault);
    function executeActionsAndSwap(
        Action memory action,
        IFraxswapRouterMultihop.FraxswapParams memory swapParams
    ) external returns (Vault memory vault);
    function microLiquidate(address user) external returns (uint256 token0Fee, uint256 token1Fee);
    function addInterest()
        external
        returns (uint256 reserve0, uint256 reserve1, uint256 totalSupply, uint256 _rentedMultiplier);
    function previewInterestRate(uint256 _utilization) external view returns (uint256 newRatePerSec);

    // ####################################
    // ############## Events ##############
    // ####################################

    /// @notice Emitted when BAMM state changes
    /// @param sqrtRentedReal rented sqrt amount
    /// @param sqrtBalance sqrt of the LP tokens held
    /// @param rentedMultiplier multiplier that increases with interest
    /// @param interestRate current interest rate
    event BAMMState(uint256 sqrtRentedReal, uint256 sqrtBalance, uint256 rentedMultiplier, uint256 interestRate);

    /// @notice Emitted when BAMM tokens get minted by a user directly
    /// @param lender The person lending the LP
    /// @param recipient The recipient of the minted BAMM tokens
    /// @param lpIn The amount of LP being sent in
    /// @param bammOut The amount of BAMM tokens minted
    event BAMMMinted(address indexed lender, address indexed recipient, uint256 lpIn, uint256 bammOut);

    /// @notice Emitted when BAMM tokens get redeemed by a user directly
    /// @param lender The person redeeming the BAMM tokens
    /// @param recipient The recipient of the LP tokens
    /// @param bammIn The amount of BAMM tokens being sent in
    /// @param lpOut The amount of LP sent out
    event BAMMRedeemed(address indexed lender, address indexed recipient, uint256 bammIn, uint256 lpOut);

    /// @notice Emitted when a vault is updated
    /// @param user The address of the user
    /// @param token0 The amount of token0 in the vault
    /// @param token1 The amount of token1 in the vault
    event VaultUpdated(address indexed user, int256 token0, int256 token1, int256 rent);

    /// @notice Emitted a users executes a vault action
    /// @param user The address of the user
    /// @param token0 token0 changed (positive is tokens added, negative is tokens withdrawn)
    /// @param token1 token1 changed (positive is tokens added, negative is tokens withdrawn)
    /// @param rent Rent changed (positive is renting, negative is paying back)
    event ExecuteAction(address indexed user, int256 token0, int256 token1, int256 rent);

    /// @notice Emitted a users vault changes
    /// @param user The address of the user
    /// @param token0 token0 swapped (positive is in, negative is out)
    /// @param token1 token1 swapped (positive is in, negative is out)
    event VaultSwap(address indexed user, int256 token0, int256 token1);

    /// @notice Emitted when a user pays back the rented LP
    /// @param user The user
    /// @param rent The rent change
    /// @param token0ToAddToLp Token0 paid back
    /// @param token1ToAddToLp Token1 paid back
    /// @param closePosition Whether the position was closed or not
    event RentRepaid(
        address indexed user,
        int256 rent,
        uint256 token0ToAddToLp,
        uint256 token1ToAddToLp,
        bool closePosition
    );

    /// @notice Emitted when a user starts renting
    /// @param user The user
    /// @param rent The rent change
    /// @param token0Amount Token0 credited to borrower's vault
    /// @param token1Amount Token1 credited to borrower's vault
    event Renting(address indexed user, int256 rent, int256 token0Amount, int256 token1Amount);

    /// @notice Emitted when a user gets micro liquidated
    /// @param user The user being liquidated
    /// @param liquidator The person doing the liquidating
    /// @param token0Fee Amount of liquidation fee in token0 paid
    /// @param token1Fee Amount of liquidation fee in token1 paid
    event MicroLiquidate(address indexed user, address indexed liquidator, uint256 token0Fee, uint256 token1Fee);

    /// @notice Emitted when a the interest rate contract is updated
    /// @param previousVariableInterestRate The previous interest rate contract
    /// @param newVariableInterestRate The new interest rate contract
    event NewVariableInterestRate(
        address indexed previousVariableInterestRate,
        address indexed newVariableInterestRate
    );

    /// @notice Emitted when a new `maxOracleDiff` is set
    /// @param oldMaxOracleDiff The old `maxOracleDiff`
    /// @param newMaxOracleDiff The new `maxOracleDiff`
    event NewMaxOracleDiff(uint256 oldMaxOracleDiff, uint256 newMaxOracleDiff);
}

// src/contracts/BAMM.sol

// ====================================================================
// |     ______                   _______                             |
// |    / _____________ __  __   / ____(_____  ____ _____  ________   |
// |   / /_  / ___/ __ `| |/_/  / /_  / / __ \/ __ `/ __ \/ ___/ _ \  |
// |  / __/ / /  / /_/ _>  <   / __/ / / / / / /_/ / / / / /__/  __/  |
// | /_/   /_/   \__,_/_/|_|  /_/   /_/_/ /_/\__,_/_/ /_/\___/\___/   |
// |                                                                  |
// ====================================================================
// =============================== BAMM ===============================
// ====================================================================
/*
 ** BAMM (Borrow AMM)
 ** - The BAMM wraps Uniswap/Fraxswap like LP tokens (#token0 * #token1 = K), giving out an ERC-20 wrapper token in return
 ** - Users have a personal vault where they can add / remove token0 and token1.
 ** - Users can rent the LP constituent token0s and token1s, the liquidity from which will be removed and stored in the users vault.
 ** - Rented LP constituent token0s and token1s are accounted as SQRT(#token0 * #token1)
 ** - The user can remove tokens from their personal vault as long as the SQRT(#token0 * #token1) is more than the rented value
 ** - Borrowers pay an interest rate based on the utility factor
 ** - Borrowers can only be liquidated due to interest rate payments, not due to price movements.
 ** - Liquidations will be auctioned, to be small and cheap
 ** - No price oracle needed!
 */

/*
   -----------------------------------------------------------
   -------------------- EXAMPLE SCENARIOS --------------------
   -----------------------------------------------------------

   Assume Fraxswap FRAX/FXS LP @ 0x03B59Bd1c8B9F6C265bA0c3421923B93f15036Fa.
   token0 = FXS, token1 = FRAX

   Scenario 1: User wants to rent some FXS using FRAX as collateral
   ===================================
   1) User obtains some FRAX, which will be used as collateral
   2) User calls executeActionsAndSwap() with 
      a) Positive token1Amount (add FRAX to vault)
      b) Negative token0Amount (withdraw FXS from vault)
      c) Positive rent (renting)
      d) The swapParams to swap SOME of the excess FRAX for FXS (they need to remain solvent at the end of the day)
      e) (Optional) v,r,s for a permit (token1 to this contract) for the vault add
   3) The internal call flow will be:
      i) BAMM-owned LP is unwound into BOTH FRAX and FXS, according to the supplied rent parameter. Both tokens are added to the user's vault.
      ii) User supplied FRAX is added to their vault to increase their collateral
      iii) Some of the excess FRAX from the LP unwind is swapped for FXS (according to swapParams)
      iv) FXS is sent to the user
      v) Contract will revert if the user is insolvent or the LP utility is above MAX_UTILITY_RATE

   Scenario 2: User from Scenario 1 wants to repay SOME of their rented FXS and get SOME FRAX back
   ===================================
   1) User calls executeActionsAndSwap() with 
      a) Negative token1Amount (withdraw FRAX from vault)
      b) Positive token0Amount (add FXS to vault)
      c) Negative rent (repaying)
      d) token0AmountMin to prevent sandwiches from the LP add
      e) token1AmountMin to prevent sandwiches from the LP add
      f) The swapParams to swap SOME of the FXS for FRAX. LP will be added at the current ratio so this is helpful.
      g) (Optional) v,r,s for a permit (token0 to this contract) for the vault add
   2) The internal call flow will be:
      i) Interest accrues so the user owes a little bit more FXS (and/or FRAX) now.
      ii) User-supplied FXS is added to the vault
      iii) Some of the FXS is swapped for FRAX (according to swapParams). 
      iv) FRAX and FXS are added (at current LP ratio) to make the Fraxswap LP, which becomes BAMM-owned, according to the supplied rent parameter.
      v) Accounting updated to lower rent and vaulted tokens.
      vi) FRAX is sent to the user
      vii) Contract will revert if the user is insolvent or the LP utility is above MAX_UTILITY_RATE

   Scenario 3: User from Scenario 1 wants to repay the remaining rented FXS, get their FRAX back, and close the position
   ===================================
   1) User calls executeActionsAndSwap() with 
      a) Negative token1Amount (withdraw FRAX from vault)
      b) Positive token0Amount (add FXS to vault)
      c) closePosition as true. No need to supply rent as the function will override it anyways 
      d) token0AmountMin to prevent sandwiches from the LP add
      e) token1AmountMin to prevent sandwiches from the LP add
      f) The swapParams to swap SOME of the FXS for FRAX. LP will be added at the current ratio so this is helpful.
      g) (Optional) v,r,s for a permit (token0 to this contract) for the vault add
   2) The internal call flow will be:
      i) Interest accrues so the user owes a little bit more FXS (and/or FRAX) now.
      ii) User-supplied FXS is added to the vault
      iii) Some of the FXS is swapped for FRAX (according to swapParams). 
      iv) Accounting updated to lower rent and vaulted tokens. 
      v) Any remaining FRAX or FXS needed is safeTransferFrom'd the user
      vi) FRAX and FXS are added (at current LP ratio) to make the Fraxswap LP, which becomes BAMM-owned, according to the supplied rent parameter
      vii) FRAX is sent back to the user
      viii) Contract will revert if the user is insolvent or the LP utility is above MAX_UTILITY_RATE

   Scenario 4: User wants to loan some LP and earn interest
   ===================================
   1) Approve LP to this BAMM contract
   2) Call mint(), which will give you BAMM tokens as a "receipt"
   3) Wait some time, and assume some other people borrow. Interest accrues
   4) Call redeem(), which burns your BAMM tokens and gives you your LP back, plus some extra LP as interest.
 
*/

// Frax Finance: https://github.com/FraxFinance

contract BAMM is IBAMM, ReentrancyGuard {
    using SafeCast for *;
    using Strings for uint256;

    // ############################################
    // ############## STATE VARIABLES #############
    // ############################################

    BAMMERC20 public immutable iBammErc20;

    /// @notice Token 0 in the Fraxswap LP
    IERC20 public immutable token0;

    /// @notice Token 1 in the Fraxswap LP
    IERC20 public immutable token1;

    /// @notice Address of the Fraxswap pair
    IFraxswapPair public immutable pair;

    /// @notice Address of the Fraxswap factory
    IFraxswapFactory public immutable pairFactory;

    /// @notice The Fraxswap router
    IFraxswapRouterMultihop public immutable routerMultihop;

    /// @notice Price oracle for the Fraxswap pair
    IFraxswapOracle public immutable fraxswapOracle;

    /// @notice Address of the BAMMFactory to create this contract
    address public immutable factory;

    /// @notice The variableInterestRate associated
    IVariableInterestRate public variableInterestRate;

    /// @notice Tracks the amount of rented liquidity
    /// @dev Will never be < 0
    int256 public sqrtRented;

    /// @notice Multiplier used in interest rate and rent amount calculations. Never decreases and acts like an accumulator of sorts.
    uint256 public rentedMultiplier = PRECISION; // Initialized at PRECISION, but will change

    /// @notice The last time an interest payment was made
    uint256 public timeSinceLastInterestPayment = block.timestamp;

    /// @notice The `fullUtilizationRate` returned from the variable rate oracle
    uint256 public fullUtilizationRate;

    /// @notice Vault information for a given user
    mapping(address => Vault) public userVaults;

    /// @notice arrays of all BAMM users
    address[] public users;

    /// @notice mapping of all BAMM users
    mapping(address => bool) public isUser;

    /// @notice Max Oracle deviation per pair
    uint256 public maxOracleDiff = 250;

    // #######################################
    // ############## CONSTANTS ##############
    // #######################################

    /// @notice The precision to use and conform to
    uint256 public constant PRECISION = 1e18;

    uint256 public constant SOLVENCY_THRESHOLD_LIQUIDATION = (980 * PRECISION) / 1000; // 98%

    /// @notice Percent at wich the position can be liquidated with the max fee
    uint256 public constant SOLVENCY_THRESHOLD_FULL_LIQUIDATION = (990 * PRECISION) / 1000; // 99%

    /// @notice Protocol's cut of the interest rate
    uint256 public constant FEE_SHARE = (10 * 10_000) / 100; // 10%

    /// @notice The fee when a liquidation occurs
    uint256 public constant LIQUIDATION_FEE = 10_000; // 1%

    /// @notice The maximum utility rate for an LP
    uint256 public constant MAX_UTILITY_RATE = (PRECISION * 95) / 100; // 95%

    /// @notice The minimum liquidity allowed for the pool
    uint256 public constant MINIMUM_LIQUIDITY = 1e4;

    // #########################################
    // ############## Constructor ##############
    // #########################################

    constructor(bytes memory _encodedBammConstructorArgs) {
        (
            uint256 _id,
            address _pair,
            address _fraxswapRouter,
            address _fraxswapOracle,
            address _variableInterestRateAddress,
            uint64 startFullUtilRate
        ) = abi.decode(_encodedBammConstructorArgs, (uint256, address, address, address, address, uint64));

        // fill in state variables
        pair = IFraxswapPair(_pair);
        pairFactory = IFraxswapFactory(IFraxswapPair(_pair).factory());
        token0 = IERC20(pair.token0());
        token1 = IERC20(pair.token1());
        routerMultihop = IFraxswapRouterMultihop(_fraxswapRouter);
        fraxswapOracle = IFraxswapOracle(_fraxswapOracle);
        factory = msg.sender;
        variableInterestRate = IVariableInterestRate(_variableInterestRateAddress);
        fullUtilizationRate = startFullUtilRate;

        // Create BAMM ERC20
        iBammErc20 = new BAMMERC20(address(token0), address(token1), _id.toString());
    }

    /// @notice Semantic version of this contract
    /// @return _major The major version
    /// @return _minor The minor version
    /// @return _patch The patch version
    function version() external pure returns (uint256 _major, uint256 _minor, uint256 _patch) {
        return (0, 5, 2);
    }

    // ############################################
    // ############## Lender actions ##############
    // ############################################

    /// @notice Mint BAMM wrapper tokens with LP tokens
    /// @param to Destination address for the wrapper tokens
    /// @param lpIn The amount of Fraxswap LP to wrap
    /// @return bammOut The amount of BAMM tokens generated
    /// @dev Make sure to approve first
    function mint(address to, uint256 lpIn) external nonReentrant returns (uint256 bammOut) {
        // Sync the LP, then add the interest
        (uint112 reserve0, uint112 reserve1, uint256 pairTotalSupply) = _addInterest();

        // Calculate the LP to BAMM conversion
        uint256 sqrtReserve = Math.sqrt(uint256(reserve0) * reserve1);
        uint256 sqrtAmount = (lpIn * sqrtReserve) / pairTotalSupply;
        uint256 balance = pair.balanceOf(address(this));

        // Take the LP from the sender and mint them BAMM wrapper tokens
        uint256 totalSupply_ = iBammErc20.totalSupply();
        if (totalSupply_ == 0) {
            // At 0 supply, mint initial liquidity and lock it
            bammOut = sqrtAmount - MINIMUM_LIQUIDITY;
            iBammErc20.mint(address(1), MINIMUM_LIQUIDITY);
        } else {
            uint256 sqrtBalance = (balance * sqrtReserve) / pairTotalSupply;
            if ((sqrtBalance * pairTotalSupply) / sqrtReserve < balance) sqrtBalance += 1;
            uint256 sqrtRentedReal = (uint256(sqrtRented) * rentedMultiplier) / PRECISION;
            if ((sqrtRentedReal * PRECISION) / rentedMultiplier < uint256(sqrtRented)) sqrtRentedReal += 1;
            bammOut = (sqrtAmount * totalSupply_) / (sqrtBalance + sqrtRentedReal);
        }
        /// Revert if lpIn == 0 as sqrtAmount = 0 and in rounding down small amounts
        if (bammOut == 0) revert ZeroLiquidityMinted();

        // Transfer LP token to bamm and give `to` the BAMM wrapper tokens
        SafeERC20.safeTransferFrom({ token: IERC20(address(pair)), from: msg.sender, to: address(this), value: lpIn });
        iBammErc20.mint({ account: ((to == address(0)) ? msg.sender : to), value: bammOut });

        emit BAMMMinted({ lender: msg.sender, recipient: to, lpIn: lpIn, bammOut: bammOut });
        _emitBAMMState(reserve0, reserve1, pairTotalSupply);
    }

    /// @notice Redeem BAMM wrapper tokens for LP tokens
    /// @param to Destination address for the LP tokens
    /// @param bammIn The amount of BAMM tokens to redeem for Fraxswap LP
    /// @return lpOut The amount of LP tokens generated
    function redeem(address to, uint256 bammIn) external nonReentrant returns (uint256 lpOut) {
        // Sync the LP, then add the interest
        (uint112 reserve0, uint112 reserve1, uint256 pairTotalSupply) = _addInterest();

        // Calculate the BAMM to LP conversion
        uint256 sqrtToRedeem;
        uint256 sqrtReserve;
        {
            uint256 balance = pair.balanceOf(address(this));
            sqrtReserve = Math.sqrt(uint256(reserve0) * reserve1);
            uint256 sqrtBalance = (balance * sqrtReserve) / pairTotalSupply;
            uint256 sqrtRentedReal = (uint256(sqrtRented) * rentedMultiplier) / PRECISION;
            sqrtToRedeem = (bammIn * (sqrtBalance + sqrtRentedReal)) / iBammErc20.totalSupply();
        }

        // Burn the BAMM wrapper tokens from the sender and give them LP
        if (sqrtToRedeem > 0) {
            lpOut = (sqrtToRedeem * pairTotalSupply) / sqrtReserve;
            SafeERC20.safeTransfer({
                token: IERC20(address(pair)),
                to: (to == address(0) ? msg.sender : to),
                value: lpOut
            });
        }
        iBammErc20.burn({ account: msg.sender, value: bammIn });

        // Max sure the max utility is within acceptable range
        if (!_isValidUtilityRate({ reserve0: reserve0, reserve1: reserve1, pairTotalSupply: pairTotalSupply })) {
            revert InvalidUtilityRate();
        }

        emit BAMMRedeemed({ lender: msg.sender, recipient: to, bammIn: bammIn, lpOut: lpOut });
        _emitBAMMState(reserve0, reserve1, pairTotalSupply);
    }

    // ############################################
    // ############# Borrower actions #############
    // ############################################

    /// @notice Execute actions
    /// @param action The details of the action to be executed
    /// @return vault Ending vault state
    function executeActions(Action memory action) public returns (Vault memory vault) {
        IFraxswapRouterMultihop.FraxswapParams memory swapParams;
        return executeActionsAndSwap({ action: action, swapParams: swapParams });
    }

    /// @notice Calculate total supply adjustment due to protocol fees in the Fraxswap pair.
    /// @dev see: https://github.com/FraxFinance/dev-fraxswap/blob/9744c757f7e51c1deee3f5db50d3aaec495aea01/src/contracts/core/FraxswapPair.sol#L317
    /// @param reserve0 The reserves for token0 of the pair
    /// @param reserve1 The reserves for token1 of the pair
    /// @param totalSupply The total supply of the pair token
    /// @return tsAdjustment The total supply adjustment of the lp token due to fees
    function _calcMintedSupplyFromPairMintFee(
        uint256 reserve0,
        uint256 reserve1,
        uint256 totalSupply
    ) internal view returns (uint256 tsAdjustment) {
        if (pairFactory.feeTo() != address(0)) {
            uint256 kLast = pair.kLast();
            if (kLast != 0) {
                uint256 rootK = Math.sqrt(uint256(reserve0) * reserve1);
                uint256 rootKLast = Math.sqrt(kLast);
                if (rootK > rootKLast) {
                    uint256 num = totalSupply * (rootK - rootKLast);
                    uint256 denom = (rootK * 5) + rootKLast;
                    tsAdjustment = num / denom;
                }
            }
        }
    }

    function _syncVault(
        Vault memory _vault,
        int256 _rent,
        uint112 _reserve0,
        uint112 _reserve1,
        uint256 _pairTotalSupply
    ) internal returns (int256 lpTokenAmount, int256 token0Amount, int256 token1Amount) {
        // Calculate the amount of LP, token0, and token1
        int256 rentedMultiplierAsInt = rentedMultiplier.toInt256(); // gas
        int256 sqrtAmountRented = (_rent * rentedMultiplierAsInt) / 1e18;
        int256 sqrtReserves = int256(Math.sqrt(uint256(_reserve0) * _reserve1));
        if (_rent < 0) {
            if (((sqrtAmountRented * 1e18) / rentedMultiplierAsInt) > _rent) sqrtAmountRented -= 1;
        }
        lpTokenAmount = (sqrtAmountRented * _pairTotalSupply.toInt256()) / sqrtReserves;
        if (_rent < 0) {
            if (((lpTokenAmount * sqrtReserves) / _pairTotalSupply.toInt256()) > sqrtAmountRented) {
                lpTokenAmount -= 1;
            }
        }
        token0Amount = (int256(uint256(_reserve0)) * lpTokenAmount) / _pairTotalSupply.toInt256();
        token1Amount = (int256(uint256(_reserve1)) * lpTokenAmount) / _pairTotalSupply.toInt256();

        if (_rent < 0) {
            if (((token0Amount * _pairTotalSupply.toInt256()) / _reserve0.toInt256()) > lpTokenAmount) {
                token0Amount -= 1;
            }
            if (((token1Amount * _pairTotalSupply.toInt256()) / _reserve1.toInt256()) > lpTokenAmount) {
                token1Amount -= 1;
            }
        }

        // Update the rent and credit the user some token0 and token1
        _vault.rented += _rent;
        _vault.token0 += token0Amount;
        _vault.token1 += token1Amount;

        // Update the total rented liquidity
        sqrtRented += _rent;
    }

    /// @dev _rent is positive
    function _borrow(
        Vault memory _vault,
        int256 _rent,
        uint112 _reserve0,
        uint112 _reserve1,
        uint256 _pairTotalSupply
    ) internal {
        if (sqrtRented == 0 && iBammErc20.totalSupply() == 0) revert NoBAMMTokensMinted();
        (int256 lpTokenAmount, int256 token0Amount, int256 token1Amount) = _syncVault({
            _vault: _vault,
            _rent: _rent,
            _reserve0: _reserve0,
            _reserve1: _reserve1,
            _pairTotalSupply: _pairTotalSupply
        });

        // Transfer LP to the LP contract, then optimistically burn it there to release token0 and token1 to this contract
        // The tokens will be given to the borrower later, assuming action.token0Amount and/or action.token1Amount is negative
        SafeERC20.safeTransfer({ token: IERC20(address(pair)), to: address(pair), value: uint256(lpTokenAmount) });
        pair.burn(address(this));

        emit Renting({ user: msg.sender, rent: _rent, token0Amount: token0Amount, token1Amount: token1Amount });
    }

    /// @dev rent is negative
    function _repay(
        Vault memory _vault,
        int256 _rent,
        uint112 _reserve0,
        uint112 _reserve1,
        uint256 _pairTotalSupply,
        uint256 _token0AmountMin,
        uint256 _token1AmountMin
    ) internal returns (uint256 token0ToAddToLp, uint256 token1ToAddToLp) {
        (, int256 token0Amount, int256 token1Amount) = _syncVault({
            _vault: _vault,
            _rent: _rent,
            _reserve0: _reserve0,
            _reserve1: _reserve1,
            _pairTotalSupply: _pairTotalSupply
        });

        // token0Amount and token1Amount are negative as they subtracted balances from the vault, so we need to convert positive
        token0ToAddToLp = uint256(-token0Amount);
        token1ToAddToLp = uint256(-token1Amount);

        // Avoid sandwich attacks
        if ((token0ToAddToLp < _token0AmountMin) || (token1ToAddToLp < _token1AmountMin)) {
            revert InsufficientAmount();
        }
    }

    
    /// @notice Execute actions and also do a swap
    /// @param action The details of the action to be executed
    /// @param swapParams The details of the swap to be executed
    /// @return vault Ending vault state
    function executeActionsAndSwap(
        Action memory action,
        IFraxswapRouterMultihop.FraxswapParams memory swapParams
    ) public nonReentrant returns (Vault memory vault) {
        // Get the existing vault info for the user
        assert(this.get_timeSinceLastInterestPayment() == block.timestamp);
        int old1 = userVaults[msg.sender].rented;
        uint old2 = iBammErc20.totalSupply();
        vault = userVaults[msg.sender];

        // Add to users array if needed.
        if (!isUser[msg.sender]) {
            isUser[msg.sender] = true;
            users.push(msg.sender);
        }

        // Sync the LP, then add the interest
        (uint112 reserve0, uint112 reserve1, uint256 pairTotalSupply) = _addInterest();

        // Note if the user is closing the position
        if (action.closePosition) {
            if (action.rent != 0) revert InvalidRent();
            action.rent = -vault.rented;
        }

        // Rent LP constituent tokens (if specified). Positive rent means borrowing
        if (action.rent > 0) {
            _borrow({
                _vault: vault,
                _rent: action.rent,
                _reserve0: reserve0,
                _reserve1: reserve1,
                _pairTotalSupply: pairTotalSupply
            });
        }

        // If specified in the action, add tokens to the vault (vault is modified by reference)
        // Positive token0Amount and/or token1Amount means add from vault
        if (action.token0Amount > 0 || action.token1Amount > 0) _addTokensToVault({ _vault: vault, _action: action });

        // Execute the swap if there are swapParams
        if (swapParams.amountIn != 0) {
            // Do the swap
            _executeSwap(vault, swapParams);

            // Swap might have changed the reserves of the pair.
            (reserve0, reserve1, pairTotalSupply) = _addInterest();
        }

        // Return rented LP constituent tokens (if specified) to this contract.
        // Negative rent means repaying but not closing.
        uint256 token0ToAddToLp;
        uint256 token1ToAddToLp;
        if (action.rent < 0) {
            (token0ToAddToLp, token1ToAddToLp) = _repay({
                _vault: vault,
                _rent: action.rent,
                _reserve0: reserve0,
                _reserve1: reserve1,
                _pairTotalSupply: pairTotalSupply,
                _token0AmountMin: action.token0AmountMin,
                _token1AmountMin: action.token1AmountMin
            });
        }

        // Close the position (if specified)
        if (action.closePosition) {
            // You might have some leftover tokens you can withdraw later if you over-collateralized
            action.token0Amount = -vault.token0;
            action.token1Amount = -vault.token1;
            _addTokensToVault({ _vault: vault, _action: action });
        }

        // Return rented LP constituent tokens (continued from above)
        // This portion recovers the LP and gives it to this BAMM contract
        if (token0ToAddToLp > 0) {
            // Send token0 and token1 directly to the LP address
            SafeERC20.safeTransfer({ token: token0, to: address(pair), value: token0ToAddToLp });
            SafeERC20.safeTransfer({ token: token1, to: address(pair), value: token1ToAddToLp });

            // Mint repayed LP last, so we know we have enough tokens in the contract
            pair.mint(address(this));

            emit RentRepaid({
                user: msg.sender,
                rent: -action.rent,
                token0ToAddToLp: token0ToAddToLp,
                token1ToAddToLp: token1ToAddToLp,
                closePosition: action.closePosition
            });
        }

        // Remove token0 from the vault and give to the user (if specified)
        // Negative token0Amount means remove from vault
        if (action.token0Amount < 0) {
            if (action.to == address(this)) revert CannotWithdrawToSelf();
            _moveTokenForVault({
                _vault: vault,
                _token: token0,
                _to: (action.to == address(0) ? msg.sender : action.to),
                _tokenAmount: action.token0Amount
            });
        }

        // Remove token1 from the vault and give to the user (if specified)
        // Negative token1Amount means remove from vault
        if (action.token1Amount < 0) {
            if (action.to == address(this)) revert CannotWithdrawToSelf();
            _moveTokenForVault({
                _vault: vault,
                _token: token1,
                _to: (action.to == address(0) ? msg.sender : action.to),
                _tokenAmount: action.token1Amount
            });
        }
        emit ExecuteAction({
            user: msg.sender,
            token0: action.token0Amount,
            token1: action.token1Amount,
            rent: action.rent
        });
        emit VaultUpdated({ user: msg.sender, token0: vault.token0, token1: vault.token1, rent: vault.rented });
        _emitBAMMState(reserve0, reserve1, pairTotalSupply);

        // Write the final vault state to storage after all the above operations are completed
        userVaults[msg.sender] = vault;

        // Make sure the user is still solvent
        if (!_solvent(vault, SOLVENCY_THRESHOLD_LIQUIDATION)) {
            revert NotSolvent();
        }

        // Check max utility after a rent
        if (action.rent > 0) {
            if (!_isValidUtilityRate({ reserve0: reserve0, reserve1: reserve1, pairTotalSupply: pairTotalSupply })) {
                revert InvalidUtilityRate();
            }
        }
        
        assert(userVaults[msg.sender].rented == old1);
        assert((this.getSqrtRentedReal()+this.getSqrtRentedReal()) *iBammErc20.totalSupply()<=(this.getSqrtRentedReal()+this.getSqrtRentedReal())*old2);
    }

    function _moveTokenForVault(Vault memory _vault, IERC20 _token, address _to, int256 _tokenAmount) internal {
        // NOTE: _tokenAmount is negative when withdrawing from vault and positive when depositing to vault
        if (_token == token0) {
            _vault.token0 += _tokenAmount;
        } else {
            // _token == token1
            /// @dev _token will always be either token0 or token1
            _vault.token1 += _tokenAmount;
        }

        if (_to == address(this)) {
            // deposit
            SafeERC20.safeTransferFrom({
                token: _token,
                from: msg.sender,
                to: address(this), // for clarity
                value: uint256(_tokenAmount)
            });
        } else {
            // withdrawal (_tokenAmount is currently negative)
            SafeERC20.safeTransfer({ token: _token, to: _to, value: uint256(-_tokenAmount) });
        }
    }

    function _emitBAMMState(uint256 reserve0, uint256 reserve1, uint256 pairTotalSupply) internal {
        uint256 rentedMultiplier_ = rentedMultiplier;
        uint256 balance = pair.balanceOf(address(this));
        uint256 sqrtReserve = Math.sqrt(uint256(reserve0) * reserve1);
        uint256 sqrtBalance = pairTotalSupply == 0 ? 0 : ((balance * sqrtReserve) / pairTotalSupply);
        uint256 sqrtRentedReal = (uint256(sqrtRented) * rentedMultiplier_) / PRECISION;
        uint256 utilityRate;
        if (sqrtBalance + sqrtRentedReal > 0) {
            utilityRate = (uint256(sqrtRentedReal) * PRECISION) / (sqrtBalance + sqrtRentedReal);
        }
        uint256 interestRate = _getVariableInterestRate(0, utilityRate);
        emit BAMMState({
            sqrtRentedReal: sqrtRentedReal,
            sqrtBalance: sqrtBalance,
            rentedMultiplier: rentedMultiplier_,
            interestRate: interestRate
        });
    }

    // ############################################
    // ############ Liquidator actions ############
    // ############################################

    // Approximates how much of a token must be sold in a vault for the ratio in the vault to be the same as the ratio in the AMM.
    function getMaxSell(
        uint256 tokenIn,
        uint256 tokenOut,
        uint256 reserveIn,
        uint256 reserveOut
    ) public pure returns (uint256 maxSell) {
        // Solve x for: (reserveOut-y)/(reserveIn+x) = (tokenOut+y)/(tokenIn-x), (reserveOut-y)*(reserveIn+x)=reserveIn*reserveOut
        uint256 prod = Math.sqrt(reserveOut * reserveIn) * Math.sqrt((reserveOut + tokenOut) * (reserveIn + tokenIn));
        uint256 minus = reserveIn * tokenOut + reserveOut * reserveIn;
        if (prod > minus) maxSell = (prod - minus) / (reserveOut + tokenOut);
    }

    // Calculates how much of the vault is being repayed, based on the LTV
    // Starts at 0.25%, goes to 20% half way and up to 100% at the end.
    function repayPercentage(uint256 _ltv) internal pure returns (uint256 _repayPercentage) {
        uint256 kink = (SOLVENCY_THRESHOLD_FULL_LIQUIDATION + SOLVENCY_THRESHOLD_LIQUIDATION) / 2;
        if (_ltv > SOLVENCY_THRESHOLD_FULL_LIQUIDATION) {
            _repayPercentage = 1e18;
        } else if (_ltv > kink) {
            _repayPercentage = 0.2e18 + (0.8e18 * (_ltv - kink)) / (SOLVENCY_THRESHOLD_FULL_LIQUIDATION - kink);
        } else {
            _repayPercentage =
                0.002e18 +
                (0.198e18 * (_ltv - SOLVENCY_THRESHOLD_LIQUIDATION)) /
                (kink - SOLVENCY_THRESHOLD_LIQUIDATION);
        }
    }

    /// @notice Auctioned micro-liquidation by doing a small swap and paying back rented liquidity
    /// @param user The user to be micro-liquidated
    /// @return token0Fee The number of token0 received as liquidation fee
    /// @return token1Fee The number of token1 received as liquidation fee
    function microLiquidate(address user) external nonReentrant returns (uint256 token0Fee, uint256 token1Fee) {
        // Sync the LP, then add the interest
        (uint112 reserve0, uint112 reserve1, uint256 pairTotalSupply) = _addInterest();

        // Compare the spot price from the reserves to the oracle price. Revert if they are off by too much.
        ammPriceCheck(reserve0, reserve1);

        // Get the existing vault info for the user
        Vault memory vault = userVaults[user];

        // Make sure the user is NOT solvent for micro liquidations
        uint256 _ltv = ltv(vault);
        if (_ltv < SOLVENCY_THRESHOLD_LIQUIDATION) revert("User solvent");
        uint256 sqrtToLiquidity;
        uint256 _repayPercentage = repayPercentage(_ltv);
        if (uint256(vault.token0) > (uint256(vault.token1) * reserve0) / reserve1) {
            // Excess token0, swap token0 to token1
            uint256 maxSell = getMaxSell(
                uint256(vault.token0),
                uint256(vault.token1),
                uint256(reserve0),
                uint256(reserve1)
            );
            // sellPercentage is twice the repay percentage (capped at 100%)
            uint256 sellPercentage = _repayPercentage > 0.498e18 ? 1e18 : 0.004e18 + _repayPercentage * 2;
            uint256 sellToken0 = (maxSell * sellPercentage) / PRECISION;
            // Cap the amount sold to 1/350 of the total liquidity, to avoid high slippage
            if (sellPercentage < 0.1e18 && sellToken0 > reserve0 / 350) {
                sellToken0 = reserve0 / 350;
                sellPercentage = (sellToken0 * PRECISION) / maxSell;
            }
            if (sellToken0 > 0) {
                uint256 token1Out = getAmountOut(reserve0, reserve1, sellToken0, pair.fee());
                if (sellToken0 == reserve0 / 350) {
                    // At most repay from swapped amount when capped
                    _repayPercentage = Math.min(
                        _repayPercentage,
                        (token1Out * PRECISION) / (token1Out + uint256(vault.token1))
                    );
                }
                if (token1Out > 0) {
                    // Do the swap
                    SafeERC20.safeTransfer(token0, address(pair), sellToken0);
                    pair.swap(0, token1Out, address(this), "");
                    vault.token0 -= int256(sellToken0);
                    vault.token1 += int256(token1Out);
                    reserve0 += uint112(sellToken0);
                    reserve1 -= uint112(token1Out);
                    emit VaultSwap({ user: user, token0: -int256(sellToken0), token1: int256(token1Out) });
                }
            }
            // If the pool has small reserves & the vault is not up for full liquidation
            // limit the repay % to 1/25th of the reserves in the pool
            if (
                _ltv < SOLVENCY_THRESHOLD_FULL_LIQUIDATION &&
                uint256(vault.token1) * _repayPercentage > (reserve1 * PRECISION) / 25
            ) _repayPercentage = (reserve1 * PRECISION) / (25 * uint256(vault.token1));
            uint256 token1ToLiquidity = (uint256(vault.token1) * _repayPercentage) / PRECISION;
            sqrtToLiquidity = Math.sqrt(token1ToLiquidity * ((token1ToLiquidity * reserve0) / reserve1));
        } else {
            // Excess token1, swap token1 to token0
            uint256 maxSell = getMaxSell(
                uint256(vault.token1),
                uint256(vault.token0),
                uint256(reserve1),
                uint256(reserve0)
            );
            // sellPercentage is twice the repay percentage (capped at 100%)
            uint256 sellPercentage = _repayPercentage > 0.498e18 ? 1e18 : 0.004e18 + _repayPercentage * 2;
            uint256 sellToken1 = (maxSell * sellPercentage) / PRECISION;
            // Cap the amount sold to 1/350 of the total liquidity, to avoid high slippage
            if (sellPercentage < 0.1e18 && sellToken1 > reserve1 / 350) {
                sellToken1 = reserve1 / 350;
                sellPercentage = (sellToken1 * PRECISION) / maxSell;
            }
            if (sellToken1 > 0) {
                uint256 token0Out = getAmountOut(reserve1, reserve0, sellToken1, pair.fee());
                if (sellToken1 == reserve1 / 350) {
                    // At most repay from swapped amount when capped
                    _repayPercentage = Math.min(
                        _repayPercentage,
                        (token0Out * PRECISION) / (token0Out + uint256(vault.token0))
                    );
                }
                if (token0Out > 0) {
                    // Do the swap
                    SafeERC20.safeTransfer(token1, address(pair), sellToken1);
                    pair.swap(token0Out, 0, address(this), "");
                    vault.token0 += int256(token0Out);
                    vault.token1 -= int256(sellToken1);
                    reserve0 -= uint112(token0Out);
                    reserve1 += uint112(sellToken1);
                    emit VaultSwap({ user: user, token0: int256(token0Out), token1: -int256(sellToken1) });
                }
            }
            // If the pool has small reserves & the vault is not up for full liquidation
            // limit the repay % to 1/25th of the reserves in the pool
            if (
                _ltv < SOLVENCY_THRESHOLD_FULL_LIQUIDATION &&
                uint256(vault.token0) * _repayPercentage > (reserve0 * PRECISION) / 25
            ) _repayPercentage = (reserve0 * PRECISION) / (25 * uint256(vault.token0));
            uint256 token0ToLiquidity = (uint256(vault.token0) * _repayPercentage) / PRECISION;
            sqrtToLiquidity = Math.sqrt(token0ToLiquidity * ((token0ToLiquidity * reserve1) / reserve0));
        }
        int256 rentToLiquidity = int256((sqrtToLiquidity * PRECISION) / rentedMultiplier);

        if (rentToLiquidity > 0) {
            int256 liquidationFee = int256(
                _ltv > SOLVENCY_THRESHOLD_FULL_LIQUIDATION
                    ? LIQUIDATION_FEE
                    : (LIQUIDATION_FEE * (_ltv - SOLVENCY_THRESHOLD_LIQUIDATION)) /
                        (SOLVENCY_THRESHOLD_FULL_LIQUIDATION - SOLVENCY_THRESHOLD_LIQUIDATION)
            );
            rentToLiquidity = (rentToLiquidity * (1_000_000 - liquidationFee)) / 1_000_000;
            if (rentToLiquidity > vault.rented) rentToLiquidity = vault.rented;

            (reserve0, reserve1, pairTotalSupply) = _addInterest();
            (, int256 token0Amount, int256 token1Amount) = _syncVault(
                vault,
                -rentToLiquidity,
                reserve0,
                reserve1,
                pairTotalSupply
            );

            if (token0Amount < 0 || token1Amount < 0) {
                //Mint the LP tokens
                SafeERC20.safeTransfer({ token: token0, to: address(pair), value: uint256(-token0Amount) });
                SafeERC20.safeTransfer({ token: token1, to: address(pair), value: uint256(-token1Amount) });
                pair.mint(address(this));

                emit RentRepaid({
                    user: user,
                    rent: rentToLiquidity,
                    token0ToAddToLp: uint256(-token0Amount),
                    token1ToAddToLp: uint256(-token1Amount),
                    closePosition: false
                });
            }

            // Give the liquidation fee to the liquidator as a percentage of the liquidated value
            token0Fee = uint256((-token0Amount * liquidationFee) / (1_000_000 - liquidationFee));
            token1Fee = uint256((-token1Amount * liquidationFee) / (1_000_000 - liquidationFee));
            if (int256(token0Fee) > vault.token0 || int256(token1Fee) > vault.token1) {
                // When there are not enough tokens for the fee, give all tokens left as fee
                token0Fee = uint256(vault.token0);
                token1Fee = uint256(vault.token1);
            }
            vault.token0 -= int256(token0Fee);
            vault.token1 -= int256(token1Fee);

            if (vault.token0 == 0 || vault.token1 == 0 || (_repayPercentage == 1e18 && ltv(vault) > PRECISION)) {
                // Debt restructuring
                token0Fee += uint256(vault.token0);
                token1Fee += uint256(vault.token1);
                vault.token0 = 0;
                vault.token1 = 0;
                sqrtRented -= vault.rented;
                vault.rented = 0;
            }

            // Send liquidation fee to the liquidator
            SafeERC20.safeTransfer(IERC20(address(token0)), msg.sender, token0Fee);
            SafeERC20.safeTransfer(IERC20(address(token1)), msg.sender, token1Fee);
            emit MicroLiquidate({ user: user, liquidator: msg.sender, token0Fee: token0Fee, token1Fee: token1Fee });
        }
        emit VaultUpdated({ user: user, token0: vault.token0, token1: vault.token1, rent: vault.rented });
        _emitBAMMState(reserve0, reserve1, pairTotalSupply);

        // Write the final vault state to storage
        if (!_isValidVault(vault)) revert InvalidVault();
        userVaults[user] = vault;
    }

    function getAmountOut(
        uint256 reserveIn,
        uint256 reserveOut,
        uint256 amountIn,
        uint256 fee
    ) internal pure returns (uint256) {
        require(amountIn > 0 && reserveIn > 0 && reserveOut > 0); // INSUFFICIENT_INPUT_AMOUNT, INSUFFICIENT_LIQUIDITY
        uint256 amountInWithFee = amountIn * fee;
        uint256 numerator = amountInWithFee * reserveOut;
        uint256 denominator = (reserveIn * 10_000) + amountInWithFee;
        return numerator / denominator;
    }

    // ############################################
    // ############# Factory functions ############
    // ############################################

    /// @notice Update the interest rate contract
    /// @param newVariableInterestRate the new interest rate contract
    function setVariableInterestRate(address newVariableInterestRate) external {
        if (msg.sender != factory) revert NotFactory();
        emit NewVariableInterestRate(address(variableInterestRate), newVariableInterestRate);
        variableInterestRate = IVariableInterestRate(newVariableInterestRate);
    }

    /// @notice Update the maximum oracle deviation on the bamm
    /// @param newMaxDiff The new max % difference between twap and spot
    /// @dev percent in denomination of 1e5
    function setMaxOracleDeviation(uint256 newMaxDiff) external {
        if (msg.sender != factory) revert NotFactory();
        emit NewMaxOracleDiff(maxOracleDiff, newMaxDiff);
        maxOracleDiff = newMaxDiff;
    }

    // ############################################
    // ############# External utility #############
    // ############################################

    /// @notice Accrue interest payments
    /// @return reserve0 The LP's reserve0
    /// @return reserve1 The LP's reserve1
    /// @return totalSupply The LP's totalSupply()
    /// @return _rentedMultiplier rentedMultiplier after interest calculation
    function addInterest()
        external
        nonReentrant
        returns (uint256 reserve0, uint256 reserve1, uint256 totalSupply, uint256 _rentedMultiplier)
    {
        (reserve0, reserve1, totalSupply) = _addInterest();
        _rentedMultiplier = rentedMultiplier;
        _emitBAMMState(reserve0, reserve1, totalSupply);
    }

    /// @notice Get the interest rate at the specified _utilization
    /// @param _deltaTime The time in seconds between now and the previous interest accrual
    /// @param _utilization The internal Bamm Utilization represented in 1e18 w/ a max of MAX_UTILITY_RATE
    /// @return newRatePerSec The interest rate per second
    function _getVariableInterestRate(
        uint256 _deltaTime,
        uint256 _utilization
    ) internal returns (uint256 newRatePerSec) {
        uint256 utilScaled = (_utilization * 1e5) / MAX_UTILITY_RATE;
        (newRatePerSec, fullUtilizationRate) = variableInterestRate.getNewRate(
            _deltaTime,
            utilScaled,
            uint64(fullUtilizationRate)
        );
    }

    /// @notice public view function to view the calculated interest rate at a given utilization
    /// @param _utilization The internal Bamm Utilization represented in 1e18 w/ a max of MAX_UTILITY_RATE
    /// @return newRatePerSec The interest rate per second
    function previewInterestRate(uint256 _utilization) public view returns (uint256 newRatePerSec) {
        uint256 utilScaled = (_utilization * 1e5) / MAX_UTILITY_RATE;
        uint256 period = block.timestamp - timeSinceLastInterestPayment;
        (newRatePerSec, ) = variableInterestRate.getNewRate(period, utilScaled, uint64(fullUtilizationRate));
    }

    // ############################################
    // ################# Internal #################
    // ############################################

    /// @notice Transfers LP constituent tokens from the user to this contract, and marks it as part of their vault.
    /// @param _vault The _vault you are modifying
    /// @param _action The _action
    /// @dev _vault is passed by reference, so it modified in the caller
    function _addTokensToVault(Vault memory _vault, Action memory _action) internal {
        // Approve via permit
        if (_action.v != 0 && (_action.token0Amount > 0 || _action.token1Amount > 0)) {
            // Determine the token of the permit
            IERC20 token = _action.token0Amount > 0 ? token0 : token1;

            // Do the permit
            uint256 amount = _action.approveMax
                ? type(uint256).max
                : uint256(_action.token0Amount > 0 ? _action.token0Amount : _action.token1Amount);
            IERC20Permit(address(token)).permit({
                owner: msg.sender,
                spender: address(this),
                value: amount,
                deadline: _action.deadline,
                v: _action.v,
                r: _action.r,
                s: _action.s
            });

            // Clear out v to prevent a potential duplicate failing permit
            _action.v = 0;
        }

        // Add token0 to the vault
        if (_action.token0Amount > 0) {
            _moveTokenForVault({
                _vault: _vault,
                _token: token0,
                _to: address(this),
                _tokenAmount: _action.token0Amount
            });
        }

        // Add token1 to the vault
        if (_action.token1Amount > 0) {
            _moveTokenForVault({
                _vault: _vault,
                _token: token1,
                _to: address(this),
                _tokenAmount: _action.token1Amount
            });
        }
    }

    /// @notice Swaps tokens in the users vault
    /// @param vault The vault you are modifying
    /// @param swapParams Info about the swap. Is modified
    /// @dev vault and swapParams are passed by reference, so they modified in the caller
    function _executeSwap(Vault memory vault, IFraxswapRouterMultihop.FraxswapParams memory swapParams) internal {
        // Make sure the order of the swap is one of two directions
        if (
            !(swapParams.tokenIn == address(token0) && swapParams.tokenOut == address(token1)) &&
            !(swapParams.tokenIn == address(token1) && swapParams.tokenOut == address(token0))
        ) {
            revert IncorrectSwapTokens();
        }

        // Approve the input token to the router
        SafeERC20.safeIncreaseAllowance({
            token: IERC20(swapParams.tokenIn),
            spender: address(routerMultihop),
            value: swapParams.amountIn
        });

        // Set the recipient to this address
        swapParams.recipient = address(this);

        // Require an amountOutMinimum to avoid bad swaps
        if (swapParams.amountOutMinimum == 0) revert IncorrectAmountOutMinimum();

        // Router checks the minAmountOut
        /// @dev: ensure swapParams are correct - fat-fingered route data may result in lost funds
        /// @dev: we trust the output of the routerMultihop, token transfered in and out are checked in the router
        uint256 amountOut = routerMultihop.swap(swapParams);
        if (swapParams.tokenIn == address(token0)) {
            vault.token0 -= swapParams.amountIn.toInt256();
            vault.token1 += amountOut.toInt256();
            emit VaultSwap({
                user: msg.sender,
                token0: -int256(swapParams.amountIn.toInt256()),
                token1: int256(amountOut.toInt256())
            });
        } else {
            vault.token1 -= swapParams.amountIn.toInt256();
            vault.token0 += amountOut.toInt256();
            emit VaultSwap({
                user: msg.sender,
                token0: int256(amountOut.toInt256()),
                token1: -int256(swapParams.amountIn.toInt256())
            });
        }
    }

    /// @notice Sync the LP and accrue interest
    /// @return reserve0 The LP's reserve0
    /// @return reserve1 The LP's reserve1
    /// @return pairTotalSupply The LP's totalSupply()
    function _addInterest() internal returns (uint112 reserve0, uint112 reserve1, uint256 pairTotalSupply) {
        // We need to call sync for Fraxswap pairs first to execute TWAMMs
        pair.sync();

        // Get the total supply and the updated reserves
        (reserve0, reserve1, ) = pair.getReserves();
        pairTotalSupply = pair.totalSupply();
        pairTotalSupply += _calcMintedSupplyFromPairMintFee(reserve0, reserve1, pairTotalSupply);

        // Calculate and accumulate interest if time has passed
        uint256 period = block.timestamp - timeSinceLastInterestPayment;
        uint256 sqrtRentedAsUint = sqrtRented.toUint256(); // gas
        uint256 rentedMultiplier_ = rentedMultiplier; // gas
        uint256 sqrtReserve = Math.sqrt(uint256(reserve0) * reserve1);
        if (period > 0) {
            // If there are outstanding rents, proceed
            if (sqrtRentedAsUint > 0) {
                // Do the interest calculations
                uint256 balance = pair.balanceOf(address(this));
                uint256 sqrtBalance = (balance * sqrtReserve) / pairTotalSupply;
                if ((sqrtBalance * pairTotalSupply) / sqrtReserve < balance) sqrtBalance += 1;
                uint256 sqrtRentedReal = (sqrtRentedAsUint * rentedMultiplier_) / PRECISION;
                if ((sqrtRentedReal * PRECISION) / rentedMultiplier < sqrtRentedAsUint) sqrtRentedReal += 1;
                uint256 utilityRate = (uint256(sqrtRentedReal) * PRECISION) / (sqrtBalance + sqrtRentedReal);

                uint256 interestRate = _getVariableInterestRate(period, utilityRate);
                uint256 deltaMultiplier = (rentedMultiplier_ * interestRate * period) / PRECISION;

                // Update the rentedMultiplier
                // The original lender will get more LP back as their "earnings" when they redeem their BAMM tokens
                rentedMultiplier_ += deltaMultiplier;

                // Give the fee recipient their cut of the fee, directly as BAMM tokens
                {
                    address feeTo = IBAMMFactory(factory).feeTo();
                    if (feeTo != address(0)) {
                        // accrue fee 10% of the sqrtK growth
                        uint256 feesAmount = (deltaMultiplier * sqrtRentedAsUint * FEE_SHARE) / (10_000 * PRECISION);
                        uint256 feeMintAmount = (feesAmount * iBammErc20.totalSupply()) /
                            (sqrtBalance + ((sqrtRentedAsUint * rentedMultiplier_) / PRECISION) - feesAmount);
                        iBammErc20.mint(feeTo, feeMintAmount);
                    }
                }
                // Store updated rentedMultiplier
                rentedMultiplier = rentedMultiplier_;
            }

            // Update the timeSinceLastInterestPayment
            timeSinceLastInterestPayment = block.timestamp;
        }
    }

    function _isValidVault(Vault memory vault) internal pure returns (bool) {
        if (vault.rented < 0 || vault.token0 < 0 || vault.token1 < 0) {
            // A vault should never end with negative balances
            return false;
        } else if (vault.rented > 0 && (vault.token0 == 0 || vault.token1 == 0)) {
            // If a vault has outstanding rent, both token0 and token1 must not be 0
            return false;
        }
        return true;
    }

    function ltv(Vault memory vault) internal view returns (uint256) {
        if (vault.rented == 0) return 0;
        return (uint256(vault.rented) * rentedMultiplier) / Math.sqrt(uint256(vault.token0 * vault.token1));
    }
    
    function ltv(address user) public view returns (uint256) {
    	assert(block.timestamp == timeSinceLastInterestPayment);
        return ltv(userVaults[user]);
    }

    /// @dev Helper to return Vault struct over tuple
    function getUserVault(address user) external view returns (Vault memory vault) {
        vault = userVaults[user];
    }

    /// @notice Is the vault solvent?
    /// @param vault The vault to check
    /// @param solvencyThreshold If vault ltv is at least this value, it is deemed insolvent
    /// @return bool If the vault is solvent
    function _solvent(Vault memory vault, uint256 solvencyThreshold) internal view returns (bool) {
        return _isValidVault(vault) && (vault.rented == 0 || ltv(vault) < solvencyThreshold);
    }

    function usersArray() external view returns (address[] memory) {
        return users;
    }

    function usersLength() external view returns (uint256) {
        return users.length;
    }

    /// @param reserve0 The LP's reserve0
    /// @param reserve1 The LP's reserve1
    /// @param pairTotalSupply The LP's totalSupply
    /// @return current utility rate
    function _currentUtilityRate(
        uint112 reserve0,
        uint112 reserve1,
        uint256 pairTotalSupply
    ) internal view returns (uint256) {
        uint256 sqrtRentedAsUint = sqrtRented.toUint256(); // gas
        if (sqrtRentedAsUint == 0) {
            return 0;
        }

        uint256 balance = pair.balanceOf(address(this));
        uint256 sqrtBalance = Math.sqrt(
            ((balance * reserve0) / pairTotalSupply) * ((balance * reserve1) / pairTotalSupply)
        );
        uint256 sqrtRentedReal = (sqrtRentedAsUint * rentedMultiplier) / PRECISION;
        uint256 utilityRate = (sqrtRentedReal * PRECISION) / (sqrtBalance + sqrtRentedReal);
        return utilityRate;
    }

    /// @dev Returns true if 0 <= {all outstanding rent} < MAX_UTILITY_RATE
    function _isValidUtilityRate(
        uint112 reserve0,
        uint112 reserve1,
        uint256 pairTotalSupply
    ) internal view returns (bool) {
        if (sqrtRented < 0) {
            return false;
        }
        if (
            _currentUtilityRate({ reserve0: reserve0, reserve1: reserve1, pairTotalSupply: pairTotalSupply }) >
            MAX_UTILITY_RATE
        ) {
            return false;
        }
        return true;
    }

    /// @notice Compare the spot price from the reserves to the oracle price. Revert if they are off by too much.
    /// @param reserve0 The LP's reserve0
    /// @param reserve1 The LP's reserve1
    function ammPriceCheck(uint112 reserve0, uint112 reserve1) internal view {
        // 30 minutes and max 2048 blocks
        (uint256 result0, uint256 result1) = fraxswapOracle.getPrice({
            pool: pair,
            period: 60 * 30,
            rounds: 11,
            maxDiffPerc: 10_000
        });
        result0 = 1e68 / result0;
        uint256 spotPrice = (uint256(reserve0) * 1e34) / reserve1;

        // Check the price differences and revert if they are too much
        uint256 diff = (spotPrice > result0 ? spotPrice - result0 : result0 - spotPrice);
        if ((diff * 10_000) / result0 > maxOracleDiff) {
            revert OraclePriceDeviated();
        }
        diff = (spotPrice > result1 ? spotPrice - result1 : result1 - spotPrice);
        if ((diff * 10_000) / result1 > maxOracleDiff) {
            revert OraclePriceDeviated();
        }
    }

    function get_sqrtRented() external view returns (int256) {
        return sqrtRented;
    }

    function get_rentedMultiplier() external view returns (uint256) {
        return rentedMultiplier;
    }

    function get_token0() external view returns (address) {
        return address(token0);
    }

    function get_token1() external view returns (address) {
        return address(token1);
    }

    function get_lpToken() external view returns (address) {
        return address(pair);
    }

    function get_BAMMToken() external view returns (address) {
        return address(iBammErc20);
    }

    function isValidVault(Vault memory vault) external view returns (bool) {
        return _isValidVault(vault);
    }

    function isValidVault(address user) external view returns (bool) {
        return _isValidVault(userVaults[user]);
    }

    function getVault_Rented(address user) external view returns (int256) {
        return userVaults[user].rented;
    }

    function getVault_token0(address user) external view returns (int256) {
        return userVaults[user].token0;
    }

    function getVault_token1(address user) external view returns (int256) {
        return userVaults[user].token1;
    }

    function OZmulDivTest(uint256 a, uint256 b, uint256 c) external pure returns (uint256) {
        return Math.mulDiv(a, b, c);
    }

    function OZmulDivRoundingTest(uint256 a, uint256 b, uint256 c) external pure returns (uint256) {
        return Math.mulDiv(a, b, c, Math.Rounding.Expand);
    }

    function OZsqrtTest(uint256 x) external pure returns (uint256) {
        return Math.sqrt(x);
    }


    function FMmulDivRoundingTest(uint256 a, uint256 b, uint256 c) external pure returns (uint256) {
        return FullMath.mulDivRoundingUp(a, b, c);
    }

    function FMmulDivTest(uint256 a, uint256 b, uint256 c) external pure returns (uint256) {
        return FullMath.mulDiv(a, b, c);
    }

    function lpBalance(address a) external view returns (uint256) {
        return pair.balanceOf(a);
    }

    function lpTotalSupply() external view returns (uint256) {
        return pair.totalSupply();
    }

    function BAMMBalance(address a) external view returns (uint256) {
        return iBammErc20.balanceOf(a);
    }

    function BAMMTotalSupply() external view returns (uint256) {
        return iBammErc20.totalSupply();
    }

    function token0Balance(address a) external view returns (uint256) {
        return token0.balanceOf(a);
    }

    function token0TotalSupply() external view returns (uint256) {
        return token0.totalSupply();
    }

    function token1Balance(address a) external view returns (uint256) {
        return token1.balanceOf(a);
    }

    function token1TotalSupply() external view returns (uint256) {
        return token1.totalSupply();
    }

    function get_timeSinceLastInterestPayment() external view returns (uint256) {
        return timeSinceLastInterestPayment;
    }

    function getSqrtBalance() external view returns (uint256) {
        (uint112 reserve0, uint112 reserve1, ) = pair.getReserves();
        uint256 pairTotalSupply = pair.totalSupply();
        pairTotalSupply += _calcMintedSupplyFromPairMintFee(reserve0, reserve1, pairTotalSupply);
        uint256 balance = pair.balanceOf(address(this));
        uint256 sqrtReserve = Math.sqrt(uint256(reserve0) * reserve1);
        uint256 sqrtBalance = Math.mulDiv(balance, sqrtReserve, pairTotalSupply, Math.Rounding.Expand);
        return sqrtBalance;
    }

    function getSqrtReserve() external view returns (uint256) {
        (uint112 reserve0, uint112 reserve1, ) = pair.getReserves();
        uint256 sqrtReserve = Math.sqrt(uint256(reserve0) * reserve1);
        return sqrtReserve;
    }

    function getSqrtRentedReal() external view returns (uint256) {
        uint256 sqrtRentedReal = Math.mulDiv(
            uint256(sqrtRented),
            rentedMultiplier,
            PRECISION,
            Math.Rounding.Expand
        );
        return sqrtRentedReal;
    }

    function syncVault(
        Vault memory _vault,
        int256 _rent,
        uint112 _reserve0,
        uint112 _reserve1,
        uint256 _pairTotalSupply
    ) external returns (int256 lpTokenAmount, int256 token0Amount, int256 token1Amount) {
        return _syncVault(_vault, _rent, _reserve0, _reserve1, _pairTotalSupply);
    }

    function syncVault(
        address user,
        int256 _rent,
        uint112 _reserve0,
        uint112 _reserve1,
        uint256 _pairTotalSupply
    ) external returns (int256 lpTokenAmount, int256 token0Amount, int256 token1Amount) {
        return _syncVault(userVaults[user], _rent, _reserve0, _reserve1, _pairTotalSupply);
    }

    function addToken0(uint256 amount, address to) public nonReentrant returns (Vault memory vault) {
        Action memory action;
        action.token0Amount = toInt256(amount);
        action.to = to;
        return executeActions(action);
    }

    function removeToken0(uint256 amount, address to) public nonReentrant returns (Vault memory vault) {
        Action memory action;
        action.token0Amount = -toInt256(amount);
        action.to = to;
        return executeActions(action);
    }

    function addToken1(uint256 amount, address to) public nonReentrant returns (Vault memory vault) {
        Action memory action;
        action.token1Amount = toInt256(amount);
        action.to = to;
        return executeActions(action);
    }

    function removeToken1(uint256 amount, address to) public nonReentrant returns (Vault memory vault) {
        Action memory action;
        action.token1Amount = -toInt256(amount);
        action.to = to;
        return executeActions(action);
    }

    function borrow(uint256 amount, address to) public nonReentrant returns (Vault memory vault) {
        Action memory action;
        action.rent = toInt256(amount);
        action.to = to;
        return executeActions(action);
    }

    function repay(uint256 amount, address to) public nonReentrant returns (Vault memory vault) {
        Action memory action;
        action.rent = -toInt256(amount);
        action.to = to;
        return executeActions(action);
    }

    function swapToken0(uint256 amount, address to) public nonReentrant returns (Vault memory vault) {
        Action memory action;
        IFraxswapRouterMultihop.FraxswapParams memory swapParams;
        swapParams.recipient = to;
        swapParams.tokenIn = address(token0);
        swapParams.tokenOut = address(token1);
        swapParams.amountIn = amount;
        return executeActionsAndSwap(action, swapParams);
    }

    function swapToken1(uint256 amount, address to) public nonReentrant returns (Vault memory vault) {
        Action memory action;
        IFraxswapRouterMultihop.FraxswapParams memory swapParams;
        swapParams.recipient = to;
        swapParams.tokenIn = address(token1);
        swapParams.tokenOut = address(token0);
        swapParams.amountIn = amount;
        return executeActionsAndSwap(action, swapParams);
    }

    function toInt256(uint256 value) internal pure returns (int256) {
        // Note: Unsafe cast below is okay because `type(int256).max` is guaranteed to be positive
        if (value > uint256(type(int256).max)) {
            revert InsufficientAmount();
        }
        return int256(value);
    }
}




//                          .,,.
//               ,;;<!;;;,'``<!!!!;,
//            =c,`<!!!!!!!!!>;``<!!!!>,
//         ,zcc;$$c`'!!!!!!!!!,;`<!!!!!>
//         .  $$$;F?b`!'!!!!!!!,    ;!!!!>
//      ;!; `",,,`"b " ;!!!!!!!!    .!!!!!!;
//     ;!>>;;  r'  :<!!!!!!!''''```,,,,,,,,,,,,.
//     ;!>;!>; ""):!```.,,,nmMMb`'!!!!!!!!!!!!!!!!!!!!!'''`,,,,;;;
//    <!!;;;;;''.,,ndMr'4MMMMMMMMb,``'''''''''''''',,;;<!!!!!!!!'
//   !!!'''''. "TMMMMMPJ,)MMMMMMMMMMMMMMMMMnmnmdM !!!!!!!!!!!!'
//   `.,nMbmnm $e."MMM J$ MMMMMMMMMMMMMMMMMMMMMP  `!!!!!!!''
//   .MMMMMMMM>$$$b 4 c$$>4MMMMMMM?MMMMM"MMM4M",M
//    4MMMMMMM>$$$P   "?$>,MMMMMP,dMMM",;M",",nMM
//    'MMMMMMM $$Ez$$$$$$>JMMM",MMMP .' .c nMMMMM
//     4Mf4MMP $$$$$$$$P"uP",uP"",zdc,'$$F;MMMfP
//      "M'MM d$$",="=,cccccc$$$$$$$$$$$P MMM"
//      \/\"f.$$$cb  ,b$$$$$$$" -."?$$$$ dP)"
//      `$c, $$$$$$$$$$",,,,"$$   "J$$$'J" ,c
//       `"$ $$$$$$P)3$ccd$,,$$$$$$$$$'',z$$F
//           `$$$$$$$`?$$$$$$"$$$$$$$P,c$P"
//             "?$$$$;=,""',c$$$$$$$"
//                `"??bc,,z$$$$PF""
//     .,,,,,,,,.    4c,,,,,
//  4$$$$$$$$$$$??$bd$$$$$P";!' ccd$$PF"  c,
//  4$$$$$$$$$P.d$$$$$?$P"<!! z$$$P",c$$$$$$$b.
//  `$$c,""??".$$$$$?4P';!!! J$$P'z$$$$$$$$$$P"
//   `?$$$$L z$$$$$$ C ,<!! $$$"J$$$?$$$PF"""
//    `?$$$".$$$$$$$F ;!!! zP" J$$$$-;;;
//     ,$$%z$$$$$$$";!!!' d$L`z?$?$" <!';
//  ..'$$"-",nr"$" !!!!! $$$$;3L?c"? `<>`;
//   "C": \'MMM ";!!!!!'<$$$$$        !! <;
//     <`.dMMT4bn`.!';! ???$$F        !!! <>
//    !!>;`T",;- !! emudMMb.??        <!!! <>
//   !<!!!!,,`''!!! `TMMMP",!!!>      !!!!!.`!
//    !!!!!!!!!>.`'!`:MMM.<!!!!       !!!!!!>`!;
//   !!!!!!`<!!!!!;,,`TT" <!!!,      ;!'.`'!!! <>
//  '!''<! ,.`!!!``!!!!'`!!! '!      !! <!:`'!!.`!;
//  '      ?",`! dc''`,r;`,-  `     ;!!!`!!!;`!!:`!>
//    cbccc$$$$c$$$bd$$bcd          `!!! <;'!;`!! !!>
//   <$$$$$$$$$$$$$?)$$P"            `!!! <! ! !!>`!!
//   d$$$$$$P$$?????""                `!!> !> ,!!',!!
// .$$$$$$   cccc$$$                   `!!>`!!!!! !!!
//  "$C" ",d$$$$$$$$                    `!!:`!!!! !!!
//      ` `,c$$$$""                       <!!;,,,<!!!
//                                         `!!!!!'`
//                                           `

// ------------------------------------------------
// https://asciiart.website/index.php?art=cartoons/flintstones
