// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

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

// lib/openzeppelin-contracts/contracts/proxy/Clones.sol

// OpenZeppelin Contracts (last updated v5.0.0) (proxy/Clones.sol)

/**
 * @dev https://eips.ethereum.org/EIPS/eip-1167[EIP 1167] is a standard for
 * deploying minimal proxy contracts, also known as "clones".
 *
 * > To simply and cheaply clone contract functionality in an immutable way, this standard specifies
 * > a minimal bytecode implementation that delegates all calls to a known, fixed address.
 *
 * The library includes functions to deploy a proxy using either `create` (traditional deployment) or `create2`
 * (salted deterministic deployment). It also includes functions to predict the addresses of clones deployed using the
 * deterministic method.
 */
library Clones {
    /**
     * @dev A clone instance deployment failed.
     */
    error ERC1167FailedCreateClone();

    /**
     * @dev Deploys and returns the address of a clone that mimics the behaviour of `implementation`.
     *
     * This function uses the create opcode, which should never revert.
     */
    function clone(address implementation) internal returns (address instance) {
        /// @solidity memory-safe-assembly
        assembly {
            // Cleans the upper 96 bits of the `implementation` word, then packs the first 3 bytes
            // of the `implementation` address with the bytecode before the address.
            mstore(0x00, or(shr(0xe8, shl(0x60, implementation)), 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000))
            // Packs the remaining 17 bytes of `implementation` with the bytecode after the address.
            mstore(0x20, or(shl(0x78, implementation), 0x5af43d82803e903d91602b57fd5bf3))
            instance := create(0, 0x09, 0x37)
        }
        if (instance == address(0)) {
            revert ERC1167FailedCreateClone();
        }
    }

    /**
     * @dev Deploys and returns the address of a clone that mimics the behaviour of `implementation`.
     *
     * This function uses the create2 opcode and a `salt` to deterministically deploy
     * the clone. Using the same `implementation` and `salt` multiple time will revert, since
     * the clones cannot be deployed twice at the same address.
     */
    function cloneDeterministic(address implementation, bytes32 salt) internal returns (address instance) {
        /// @solidity memory-safe-assembly
        assembly {
            // Cleans the upper 96 bits of the `implementation` word, then packs the first 3 bytes
            // of the `implementation` address with the bytecode before the address.
            mstore(0x00, or(shr(0xe8, shl(0x60, implementation)), 0x3d602d80600a3d3981f3363d3d373d3d3d363d73000000))
            // Packs the remaining 17 bytes of `implementation` with the bytecode after the address.
            mstore(0x20, or(shl(0x78, implementation), 0x5af43d82803e903d91602b57fd5bf3))
            instance := create2(0, 0x09, 0x37, salt)
        }
        if (instance == address(0)) {
            revert ERC1167FailedCreateClone();
        }
    }

    /**
     * @dev Computes the address of a clone deployed using {Clones-cloneDeterministic}.
     */
    function predictDeterministicAddress(
        address implementation,
        bytes32 salt,
        address deployer
    ) internal pure returns (address predicted) {
        /// @solidity memory-safe-assembly
        assembly {
            let ptr := mload(0x40)
            mstore(add(ptr, 0x38), deployer)
            mstore(add(ptr, 0x24), 0x5af43d82803e903d91602b57fd5bf3ff)
            mstore(add(ptr, 0x14), implementation)
            mstore(ptr, 0x3d602d80600a3d3981f3363d3d373d3d3d363d73)
            mstore(add(ptr, 0x58), salt)
            mstore(add(ptr, 0x78), keccak256(add(ptr, 0x0c), 0x37))
            predicted := keccak256(add(ptr, 0x43), 0x55)
        }
    }

    /**
     * @dev Computes the address of a clone deployed using {Clones-cloneDeterministic}.
     */
    function predictDeterministicAddress(
        address implementation,
        bytes32 salt
    ) internal view returns (address predicted) {
        return predictDeterministicAddress(implementation, salt, address(this));
    }
}

// lib/openzeppelin-contracts/contracts/utils/structs/EnumerableSet.sol

// OpenZeppelin Contracts (last updated v5.0.0) (utils/structs/EnumerableSet.sol)
// This file was procedurally generated from scripts/generate/templates/EnumerableSet.js.

/**
 * @dev Library for managing
 * https://en.wikipedia.org/wiki/Set_(abstract_data_type)[sets] of primitive
 * types.
 *
 * Sets have the following properties:
 *
 * - Elements are added, removed, and checked for existence in constant time
 * (O(1)).
 * - Elements are enumerated in O(n). No guarantees are made on the ordering.
 *
 * ```solidity
 * contract Example {
 *     // Add the library methods
 *     using EnumerableSet for EnumerableSet.AddressSet;
 *
 *     // Declare a set state variable
 *     EnumerableSet.AddressSet private mySet;
 * }
 * ```
 *
 * As of v3.3.0, sets of type `bytes32` (`Bytes32Set`), `address` (`AddressSet`)
 * and `uint256` (`UintSet`) are supported.
 *
 * [WARNING]
 * ====
 * Trying to delete such a structure from storage will likely result in data corruption, rendering the structure
 * unusable.
 * See https://github.com/ethereum/solidity/pull/11843[ethereum/solidity#11843] for more info.
 *
 * In order to clean an EnumerableSet, you can either remove all elements one by one or create a fresh instance using an
 * array of EnumerableSet.
 * ====
 */
library EnumerableSet {
    // To implement this library for multiple types with as little code
    // repetition as possible, we write it in terms of a generic Set type with
    // bytes32 values.
    // The Set implementation uses private functions, and user-facing
    // implementations (such as AddressSet) are just wrappers around the
    // underlying Set.
    // This means that we can only create new EnumerableSets for types that fit
    // in bytes32.

    struct Set {
        // Storage of set values
        bytes32[] _values;
        // Position is the index of the value in the `values` array plus 1.
        // Position 0 is used to mean a value is not in the set.
        mapping(bytes32 value => uint256) _positions;
    }

    /**
     * @dev Add a value to a set. O(1).
     *
     * Returns true if the value was added to the set, that is if it was not
     * already present.
     */
    function _add(Set storage set, bytes32 value) private returns (bool) {
        if (!_contains(set, value)) {
            set._values.push(value);
            // The value is stored at length-1, but we add 1 to all indexes
            // and use 0 as a sentinel value
            set._positions[value] = set._values.length;
            return true;
        } else {
            return false;
        }
    }

    /**
     * @dev Removes a value from a set. O(1).
     *
     * Returns true if the value was removed from the set, that is if it was
     * present.
     */
    function _remove(Set storage set, bytes32 value) private returns (bool) {
        // We cache the value's position to prevent multiple reads from the same storage slot
        uint256 position = set._positions[value];

        if (position != 0) {
            // Equivalent to contains(set, value)
            // To delete an element from the _values array in O(1), we swap the element to delete with the last one in
            // the array, and then remove the last element (sometimes called as 'swap and pop').
            // This modifies the order of the array, as noted in {at}.

            uint256 valueIndex = position - 1;
            uint256 lastIndex = set._values.length - 1;

            if (valueIndex != lastIndex) {
                bytes32 lastValue = set._values[lastIndex];

                // Move the lastValue to the index where the value to delete is
                set._values[valueIndex] = lastValue;
                // Update the tracked position of the lastValue (that was just moved)
                set._positions[lastValue] = position;
            }

            // Delete the slot where the moved value was stored
            set._values.pop();

            // Delete the tracked position for the deleted slot
            delete set._positions[value];

            return true;
        } else {
            return false;
        }
    }

    /**
     * @dev Returns true if the value is in the set. O(1).
     */
    function _contains(Set storage set, bytes32 value) private view returns (bool) {
        return set._positions[value] != 0;
    }

    /**
     * @dev Returns the number of values on the set. O(1).
     */
    function _length(Set storage set) private view returns (uint256) {
        return set._values.length;
    }

    /**
     * @dev Returns the value stored at position `index` in the set. O(1).
     *
     * Note that there are no guarantees on the ordering of values inside the
     * array, and it may change when more values are added or removed.
     *
     * Requirements:
     *
     * - `index` must be strictly less than {length}.
     */
    function _at(Set storage set, uint256 index) private view returns (bytes32) {
        return set._values[index];
    }

    /**
     * @dev Return the entire set in an array
     *
     * WARNING: This operation will copy the entire storage to memory, which can be quite expensive. This is designed
     * to mostly be used by view accessors that are queried without any gas fees. Developers should keep in mind that
     * this function has an unbounded cost, and using it as part of a state-changing function may render the function
     * uncallable if the set grows to a point where copying to memory consumes too much gas to fit in a block.
     */
    function _values(Set storage set) private view returns (bytes32[] memory) {
        return set._values;
    }

    // Bytes32Set

    struct Bytes32Set {
        Set _inner;
    }

    /**
     * @dev Add a value to a set. O(1).
     *
     * Returns true if the value was added to the set, that is if it was not
     * already present.
     */
    function add(Bytes32Set storage set, bytes32 value) internal returns (bool) {
        return _add(set._inner, value);
    }

    /**
     * @dev Removes a value from a set. O(1).
     *
     * Returns true if the value was removed from the set, that is if it was
     * present.
     */
    function remove(Bytes32Set storage set, bytes32 value) internal returns (bool) {
        return _remove(set._inner, value);
    }

    /**
     * @dev Returns true if the value is in the set. O(1).
     */
    function contains(Bytes32Set storage set, bytes32 value) internal view returns (bool) {
        return _contains(set._inner, value);
    }

    /**
     * @dev Returns the number of values in the set. O(1).
     */
    function length(Bytes32Set storage set) internal view returns (uint256) {
        return _length(set._inner);
    }

    /**
     * @dev Returns the value stored at position `index` in the set. O(1).
     *
     * Note that there are no guarantees on the ordering of values inside the
     * array, and it may change when more values are added or removed.
     *
     * Requirements:
     *
     * - `index` must be strictly less than {length}.
     */
    function at(Bytes32Set storage set, uint256 index) internal view returns (bytes32) {
        return _at(set._inner, index);
    }

    /**
     * @dev Return the entire set in an array
     *
     * WARNING: This operation will copy the entire storage to memory, which can be quite expensive. This is designed
     * to mostly be used by view accessors that are queried without any gas fees. Developers should keep in mind that
     * this function has an unbounded cost, and using it as part of a state-changing function may render the function
     * uncallable if the set grows to a point where copying to memory consumes too much gas to fit in a block.
     */
    function values(Bytes32Set storage set) internal view returns (bytes32[] memory) {
        bytes32[] memory store = _values(set._inner);
        bytes32[] memory result;

        /// @solidity memory-safe-assembly
        assembly {
            result := store
        }

        return result;
    }

    // AddressSet

    struct AddressSet {
        Set _inner;
    }

    /**
     * @dev Add a value to a set. O(1).
     *
     * Returns true if the value was added to the set, that is if it was not
     * already present.
     */
    function add(AddressSet storage set, address value) internal returns (bool) {
        return _add(set._inner, bytes32(uint256(uint160(value))));
    }

    /**
     * @dev Removes a value from a set. O(1).
     *
     * Returns true if the value was removed from the set, that is if it was
     * present.
     */
    function remove(AddressSet storage set, address value) internal returns (bool) {
        return _remove(set._inner, bytes32(uint256(uint160(value))));
    }

    /**
     * @dev Returns true if the value is in the set. O(1).
     */
    function contains(AddressSet storage set, address value) internal view returns (bool) {
        return _contains(set._inner, bytes32(uint256(uint160(value))));
    }

    /**
     * @dev Returns the number of values in the set. O(1).
     */
    function length(AddressSet storage set) internal view returns (uint256) {
        return _length(set._inner);
    }

    /**
     * @dev Returns the value stored at position `index` in the set. O(1).
     *
     * Note that there are no guarantees on the ordering of values inside the
     * array, and it may change when more values are added or removed.
     *
     * Requirements:
     *
     * - `index` must be strictly less than {length}.
     */
    function at(AddressSet storage set, uint256 index) internal view returns (address) {
        return address(uint160(uint256(_at(set._inner, index))));
    }

    /**
     * @dev Return the entire set in an array
     *
     * WARNING: This operation will copy the entire storage to memory, which can be quite expensive. This is designed
     * to mostly be used by view accessors that are queried without any gas fees. Developers should keep in mind that
     * this function has an unbounded cost, and using it as part of a state-changing function may render the function
     * uncallable if the set grows to a point where copying to memory consumes too much gas to fit in a block.
     */
    function values(AddressSet storage set) internal view returns (address[] memory) {
        bytes32[] memory store = _values(set._inner);
        address[] memory result;

        /// @solidity memory-safe-assembly
        assembly {
            result := store
        }

        return result;
    }

    // UintSet

    struct UintSet {
        Set _inner;
    }

    /**
     * @dev Add a value to a set. O(1).
     *
     * Returns true if the value was added to the set, that is if it was not
     * already present.
     */
    function add(UintSet storage set, uint256 value) internal returns (bool) {
        return _add(set._inner, bytes32(value));
    }

    /**
     * @dev Removes a value from a set. O(1).
     *
     * Returns true if the value was removed from the set, that is if it was
     * present.
     */
    function remove(UintSet storage set, uint256 value) internal returns (bool) {
        return _remove(set._inner, bytes32(value));
    }

    /**
     * @dev Returns true if the value is in the set. O(1).
     */
    function contains(UintSet storage set, uint256 value) internal view returns (bool) {
        return _contains(set._inner, bytes32(value));
    }

    /**
     * @dev Returns the number of values in the set. O(1).
     */
    function length(UintSet storage set) internal view returns (uint256) {
        return _length(set._inner);
    }

    /**
     * @dev Returns the value stored at position `index` in the set. O(1).
     *
     * Note that there are no guarantees on the ordering of values inside the
     * array, and it may change when more values are added or removed.
     *
     * Requirements:
     *
     * - `index` must be strictly less than {length}.
     */
    function at(UintSet storage set, uint256 index) internal view returns (uint256) {
        return uint256(_at(set._inner, index));
    }

    /**
     * @dev Return the entire set in an array
     *
     * WARNING: This operation will copy the entire storage to memory, which can be quite expensive. This is designed
     * to mostly be used by view accessors that are queried without any gas fees. Developers should keep in mind that
     * this function has an unbounded cost, and using it as part of a state-changing function may render the function
     * uncallable if the set grows to a point where copying to memory consumes too much gas to fit in a block.
     */
    function values(UintSet storage set) internal view returns (uint256[] memory) {
        bytes32[] memory store = _values(set._inner);
        uint256[] memory result;

        /// @solidity memory-safe-assembly
        assembly {
            result := store
        }

        return result;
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

// contracts/interfaces/IOwnable.sol

interface IOwnable {
    function transferOwnership(address newOwner) external;
}

// contracts/interfaces/IResealManager.sol

interface IResealManager {
    function resume(address sealable) external;
    function reseal(address sealable) external;
}

// contracts/interfaces/ISealable.sol

interface ISealable {
    function resume() external;
    function pauseFor(uint256 duration) external;
    function isPaused() external view returns (bool);
    function getResumeSinceTimestamp() external view returns (uint256);
}

// contracts/types/IndexOneBased.sol

type IndexOneBased is uint32;

error IndexOneBasedOverflow();
error IndexOneBasedUnderflow();

using {neqi as !=, isEmpty, isNotEmpty, toZeroBasedValue} for IndexOneBased global;

function neqi(IndexOneBased i1, IndexOneBased i2) pure returns (bool) {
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

using {ltp as <, ltep as <=, gtep as >=, gtp as >, minusp as -, plusp as +} for PercentD16 global;

function ltp(PercentD16 a, PercentD16 b) pure returns (bool) {
    return PercentD16.unwrap(a) < PercentD16.unwrap(b);
}

function ltep(PercentD16 a, PercentD16 b) pure returns (bool) {
    return PercentD16.unwrap(a) <= PercentD16.unwrap(b);
}

function gtp(PercentD16 a, PercentD16 b) pure returns (bool) {
    return PercentD16.unwrap(a) > PercentD16.unwrap(b);
}

function gtep(PercentD16 a, PercentD16 b) pure returns (bool) {
    return PercentD16.unwrap(a) >= PercentD16.unwrap(b);
}

function minusp(PercentD16 a, PercentD16 b) pure returns (PercentD16) {
    if (b > a) {
        revert Overflow();
    }
    return PercentD16.wrap(PercentD16.unwrap(a) - PercentD16.unwrap(b));
}

function plusp(PercentD16 a, PercentD16 b) pure returns (PercentD16) {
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

using {ltt as <} for Timestamp global;
using {gtt as >} for Timestamp global;
using {gtet as >=} for Timestamp global;
using {ltet as <=} for Timestamp global;
using {eqt as ==} for Timestamp global;
using {notEqt as !=} for Timestamp global;

using {isZero} for Timestamp global;
using {isNotZero} for Timestamp global;
using {toSecondst} for Timestamp global;

// ---
// Comparison Ops
// ---

function ltt(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) < Timestamp.unwrap(t2);
}

function gtt(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) > Timestamp.unwrap(t2);
}

function gtet(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) >= Timestamp.unwrap(t2);
}

function ltet(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) <= Timestamp.unwrap(t2);
}

function eqt(Timestamp t1, Timestamp t2) pure returns (bool) {
    return Timestamp.unwrap(t1) == Timestamp.unwrap(t2);
}

function notEqt(Timestamp t1, Timestamp t2) pure returns (bool) {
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

function toSecondst(Timestamp t) pure returns (uint256) {
    return Timestamp.unwrap(t);
}

uint256 constant TMAX_VALUE = type(uint40).max;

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
uint256 constant MAX_VALUE = type(uint32).max;

using {ltd as <} for Duration global;
using {lted as <=} for Duration global;
using {gtd as >} for Duration global;
using {eqd as ==} for Duration global;
using {notEqd as !=} for Duration global;

using {plusd as +} for Duration global;
using {minusd as -} for Duration global;

using {addTo} for Duration global;
using {plusSeconds} for Duration global;
using {minusSeconds} for Duration global;
using {multipliedBy} for Duration global;
using {dividedBy} for Duration global;
using {toSeconds} for Duration global;

// ---
// Comparison Ops
// ---

function ltd(Duration d1, Duration d2) pure returns (bool) {
    return Duration.unwrap(d1) < Duration.unwrap(d2);
}

function lted(Duration d1, Duration d2) pure returns (bool) {
    return Duration.unwrap(d1) <= Duration.unwrap(d2);
}

function gtd(Duration d1, Duration d2) pure returns (bool) {
    return Duration.unwrap(d1) > Duration.unwrap(d2);
}

function eqd(Duration d1, Duration d2) pure returns (bool) {
    return Duration.unwrap(d1) == Duration.unwrap(d2);
}

function notEqd(Duration d1, Duration d2) pure returns (bool) {
    return !(d1 == d2);
}

// ---
// Arithmetic Operations
// ---

function plusd(Duration d1, Duration d2) pure returns (Duration) {
    return toDuration(Duration.unwrap(d1) + Duration.unwrap(d2));
}

function minusd(Duration d1, Duration d2) pure returns (Duration) {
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
    return Timestamps.from(t.toSecondst() + d.toSeconds());
}

// ---
// Conversion Ops
// ---

function toDuration(uint256 value) pure returns (Duration) {
    if (value > MAX_VALUE) {
        revert DurationOverflow();
    }
    return Duration.wrap(uint32(value));
}

function toSeconds(Duration d) pure returns (uint256) {
    return Duration.unwrap(d);
}

library Durations {
    Duration internal constant ZERO = Duration.wrap(0);

    Duration internal constant MIN = ZERO;
    Duration internal constant MAX = Duration.wrap(uint32(MAX_VALUE));

    function from(uint256 seconds_) internal pure returns (Duration res) {
        res = toDuration(seconds_);
    }

    function between(Timestamp t1, Timestamp t2) internal pure returns (Duration res) {
        res = toDuration(t1.toSecondst() - t2.toSecondst());
    }
}

// contracts/types/ETHValue.sol

type ETHValue is uint128;

error ETHValueOverflow();
error ETHValueUnderflow();

using {pluse as +, minuse as -, lte as <, gte as >, eqe as ==, neqe as !=} for ETHValue global;
using {toUint256e} for ETHValue global;
using {sendTo} for ETHValue global;

function sendTo(ETHValue value, address payable recipient) {
    Address.sendValue(recipient, value.toUint256e());
}

function pluse(ETHValue v1, ETHValue v2) pure returns (ETHValue) {
    return ETHValues.from(ETHValue.unwrap(v1) + ETHValue.unwrap(v2));
}

function minuse(ETHValue v1, ETHValue v2) pure returns (ETHValue) {
    if (v1 < v2) {
        revert ETHValueUnderflow();
    }
    return ETHValues.from(ETHValue.unwrap(v1) - ETHValue.unwrap(v2));
}

function lte(ETHValue v1, ETHValue v2) pure returns (bool) {
    return ETHValue.unwrap(v1) < ETHValue.unwrap(v2);
}

function gte(ETHValue v1, ETHValue v2) pure returns (bool) {
    return ETHValue.unwrap(v1) > ETHValue.unwrap(v2);
}

function eqe(ETHValue v1, ETHValue v2) pure returns (bool) {
    return ETHValue.unwrap(v1) == ETHValue.unwrap(v2);
}

function neqe(ETHValue v1, ETHValue v2) pure returns (bool) {
    return ETHValue.unwrap(v1) != ETHValue.unwrap(v2);
}

function toUint256e(ETHValue value) pure returns (uint256) {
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

// contracts/libraries/EnumerableProposals.sol

struct Proposal {
    uint40 submittedAt;
    uint256 proposalType;
    bytes data;
}

/// @title Enumerable Proposals Library
/// @notice Library to manage a set of proposals with enumerable functionality
/// @dev Uses EnumerableSet for managing the proposal keys
library EnumerableProposals {
    using EnumerableSet for EnumerableSet.Bytes32Set;

    error ProposalDoesNotExist(bytes32 key);
    error OffsetOutOfBounds();

    struct Bytes32ToProposalMap {
        bytes32[] _orderedKeys;
        EnumerableSet.Bytes32Set _keys;
        mapping(bytes32 key => Proposal) _proposals;
    }

    /// @notice Adds a new proposal to the map
    /// @dev Adds the proposal if it does not already exist in the map
    /// @param map The map to add the proposal to
    /// @param key The key of the proposal
    /// @param proposalType The type of the proposal
    /// @param data The data associated with the proposal
    /// @return success A boolean indicating if the proposal was added successfully
    function push(
        Bytes32ToProposalMap storage map,
        bytes32 key,
        uint256 proposalType,
        bytes memory data
    ) internal returns (bool) {
        if (!contains(map, key)) {
            Proposal memory proposal = Proposal(uint40(block.timestamp), proposalType, data);
            map._proposals[key] = proposal;
            map._orderedKeys.push(key);
            map._keys.add(key);
            return true;
        }
        return false;
    }

    /// @notice Checks if a proposal exists in the map
    /// @dev Checks if the key is present in the set of keys
    /// @param map The map to check
    /// @param key The key of the proposal
    /// @return exists A boolean indicating if the proposal exists
    function contains(Bytes32ToProposalMap storage map, bytes32 key) internal view returns (bool) {
        return map._keys.contains(key);
    }

    /// @notice Gets the number of proposals in the map
    /// @dev Returns the length of the ordered keys array
    /// @param map The map to check
    /// @return length The number of proposals in the map
    function length(Bytes32ToProposalMap storage map) internal view returns (uint256) {
        return map._orderedKeys.length;
    }

    /// @notice Gets a proposal at a specific index
    /// @dev Returns the proposal at the specified index in the ordered keys array
    /// @param map The map to check
    /// @param index The index to retrieve
    /// @return proposal The proposal at the specified index
    function at(Bytes32ToProposalMap storage map, uint256 index) internal view returns (Proposal memory) {
        bytes32 key = map._orderedKeys[index];
        return map._proposals[key];
    }

    /// @notice Gets a proposal by its key
    /// @dev Returns the proposal associated with the given key, reverts if the proposal does not exist
    /// @param map The map to check
    /// @param key The key of the proposal
    /// @return value The proposal associated with the given key
    function get(Bytes32ToProposalMap storage map, bytes32 key) internal view returns (Proposal memory value) {
        if (!contains(map, key)) {
            revert ProposalDoesNotExist(key);
        }
        value = map._proposals[key];
    }

    /// @notice Gets the ordered keys of the proposals
    /// @dev Returns the array of ordered keys
    /// @param map The map to check
    /// @return keys The ordered keys of the proposals
    function getOrderedKeys(Bytes32ToProposalMap storage map) internal view returns (bytes32[] memory) {
        return map._orderedKeys;
    }

    /// @notice Gets a subset of ordered keys with pagination
    /// @dev Returns a subset of the ordered keys based on the provided offset and limit
    /// @param map The map to check
    /// @param offset The starting index for the subset
    /// @param limit The maximum number of keys to return
    /// @return keys The subset of ordered keys
    function getOrderedKeys(
        Bytes32ToProposalMap storage map,
        uint256 offset,
        uint256 limit
    ) internal view returns (bytes32[] memory keys) {
        if (offset >= map._orderedKeys.length) {
            revert OffsetOutOfBounds();
        }

        uint256 keysLength = limit;
        if (keysLength > map._orderedKeys.length - offset) {
            keysLength = map._orderedKeys.length - offset;
        }

        keys = new bytes32[](keysLength);
        for (uint256 i = 0; i < keysLength; ++i) {
            keys[i] = map._orderedKeys[offset + i];
        }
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

// contracts/libraries/Proposers.sol

/// @title Proposers Library
/// @dev This library manages proposers and their assigned executors in a governance system, providing functions to register,
/// unregister, and verify proposers and their roles. It ensures proper assignment and validation of proposers and executors.
library Proposers {
    // ---
    // Errors
    // ---
    error InvalidExecutor(address executor);
    error InvalidProposerAccount(address account);
    error ProposerNotRegistered(address proposer);
    error ProposerAlreadyRegistered(address proposer);

    // ---
    // Events
    // ---

    event AdminExecutorSet(address indexed adminExecutor);
    event ProposerRegistered(address indexed proposer, address indexed executor);
    event ProposerUnregistered(address indexed proposer, address indexed executor);

    // ---
    // Data Types
    // ---

    /// @notice The info about the registered proposer and associated executor
    /// @param account Address of the proposer
    /// @param executor Address of the executor associated with proposer. When proposer submits proposals, they execution
    /// will be done with this address.
    struct Proposer {
        address account;
        address executor;
    }

    /// @notice The internal info about the proposer's executor data
    /// @param proposerIndex The one-based index of the proposer associated with the `executor` from
    /// the `Context.proposers` array
    /// @param executor The address of the executor associated with the proposer
    struct ExecutorData {
        /// @dev slot0: [0..31]
        IndexOneBased proposerIndex;
        /// @dev slot0: [32..191]
        address executor;
    }

    /// @notice The context of the Proposers library
    /// @param proposers The list of the registered proposers
    /// @param executors The mapping with the executor info of the registered proposers
    /// @param executorRefsCounts The mapping with the count of how many proposers is associated
    /// with given executor address
    struct Context {
        address[] proposers;
        mapping(address proposer => ExecutorData) executors;
        mapping(address executor => uint256 usagesCount) executorRefsCounts;
    }

    // ---
    // Main Functionality
    // ---

    /// @dev Registers a proposer with an assigned executor.
    /// @param self The storage state of the Proposers library.
    /// @param proposerAccount The address of the proposer to register.
    /// @param executor The address of the assigned executor.
    function register(Context storage self, address proposerAccount, address executor) internal {
        if (proposerAccount == address(0)) {
            revert InvalidProposerAccount(proposerAccount);
        }

        if (executor == address(0)) {
            revert InvalidExecutor(executor);
        }

        if (_isRegisteredProposer(self.executors[proposerAccount])) {
            revert ProposerAlreadyRegistered(proposerAccount);
        }

        self.proposers.push(proposerAccount);
        self.executors[proposerAccount] =
            ExecutorData({proposerIndex: IndicesOneBased.fromOneBasedValue(self.proposers.length), executor: executor});
        self.executorRefsCounts[executor] += 1;

        emit ProposerRegistered(proposerAccount, executor);
    }

    /// @dev Unregisters a proposer.
    /// @param self The storage state of the Proposers library.
    /// @param proposerAccount The address of the proposer to unregister.
    function unregister(Context storage self, address proposerAccount) internal {
        ExecutorData memory executorData = self.executors[proposerAccount];

        _checkRegisteredProposer(proposerAccount, executorData);

        IndexOneBased lastProposerIndex = IndicesOneBased.fromOneBasedValue(self.proposers.length);
        if (executorData.proposerIndex != lastProposerIndex) {
            self.proposers[executorData.proposerIndex.toZeroBasedValue()] =
                self.proposers[lastProposerIndex.toZeroBasedValue()];
        }

        self.proposers.pop();
        delete self.executors[proposerAccount];
        self.executorRefsCounts[executorData.executor] -= 1;

        emit ProposerUnregistered(proposerAccount, executorData.executor);
    }

    // ---
    // Getters
    // ---

    /// @dev Retrieves the details of a specific proposer.
    /// @param self The storage state of the Proposers library.
    /// @param proposerAccount The address of the proposer.
    /// @return proposer The struct representing the details of the proposer.
    function getProposer(
        Context storage self,
        address proposerAccount
    ) internal view returns (Proposer memory proposer) {
        ExecutorData memory executorData = self.executors[proposerAccount];
        _checkRegisteredProposer(proposerAccount, executorData);

        proposer.account = proposerAccount;
        proposer.executor = executorData.executor;
    }

    /// @dev Retrieves all registered proposers.
    /// @param self The storage state of the Proposers library.
    /// @return proposers An array of structs representing all registered proposers.
    function getAllProposers(Context storage self) internal view returns (Proposer[] memory proposers) {
        proposers = new Proposer[](self.proposers.length);
        for (uint256 i = 0; i < proposers.length; ++i) {
            proposers[i] = getProposer(self, self.proposers[i]);
        }
    }

    /// @dev Checks if an account is a registered proposer.
    /// @param self The storage state of the Proposers library.
    /// @param account The address to check.
    /// @return A boolean indicating whether the account is a registered proposer.
    function isProposer(Context storage self, address account) internal view returns (bool) {
        return _isRegisteredProposer(self.executors[account]);
    }

    /// @dev Checks if an account is an executor.
    /// @param self The storage state of the Proposers library.
    /// @param account The address to check.
    /// @return A boolean indicating whether the account is an executor.
    function isExecutor(Context storage self, address account) internal view returns (bool) {
        return self.executorRefsCounts[account] > 0;
    }

    /// @dev Checks that proposer with given executorData is registered proposer
    function _checkRegisteredProposer(address proposerAccount, ExecutorData memory executorData) internal pure {
        if (!_isRegisteredProposer(executorData)) {
            revert ProposerNotRegistered(proposerAccount);
        }
    }

    /// @dev Returns if the executorData belongs to registered proposer
    function _isRegisteredProposer(ExecutorData memory executorData) internal pure returns (bool) {
        return executorData.proposerIndex.isNotEmpty();
    }
}

// contracts/libraries/SealableCalls.sol

/// @title SealableCalls Library
/// @dev A library for making calls to a contract implementing the ISealable interface.
library SealableCalls {
    /// @dev Calls the `pauseFor` function on a `Sealable` contract with the specified `sealDuration`.
    /// If the call is successful and the contract is paused, it returns `true` and low-level error message, if any.
    /// If the call fails, it returns `false` and the low-level error message.
    ///
    /// @param sealable The `Sealable` contract to call the `pauseFor` function on.
    /// @param sealDuration The duration for which the contract should be paused.
    ///
    /// @return success A boolean indicating whether the call to `pauseFor` was successful and the contract is paused.
    /// @return lowLevelError The low-level error message, if any, encountered during the call to `pauseFor`.
    function callPauseFor(
        ISealable sealable,
        uint256 sealDuration
    ) internal returns (bool success, bytes memory lowLevelError) {
        try sealable.pauseFor(sealDuration) {
            (bool isPausedCallSuccess, bytes memory isPausedLowLevelError, bool isPaused) = callIsPaused(sealable);
            success = isPausedCallSuccess && isPaused;
            lowLevelError = isPausedLowLevelError;
        } catch (bytes memory pauseForLowLevelError) {
            success = false;
            lowLevelError = pauseForLowLevelError;
        }
    }

    /// @dev Calls the `isPaused` function on a `Sealable` contract to check if the contract is currently paused.
    /// If the call is successful, it returns `true` indicating that the contract is paused, along with a low-level error message if any.
    /// If the call fails, it returns `false` and the low-level error message encountered during the call.
    ///
    /// @param sealable The `Sealable` contract to call the `isPaused` function on.
    ///
    /// @return success A boolean indicating whether the call to `isPaused` was successful.
    /// @return lowLevelError The low-level error message, if any, encountered during the call to `isPaused`.
    /// @return isPaused A boolean indicating whether the contract is currently paused.
    function callIsPaused(ISealable sealable)
        internal
        view
        returns (bool success, bytes memory lowLevelError, bool isPaused)
    {
        try sealable.isPaused() returns (bool isPausedResult) {
            success = true;
            isPaused = isPausedResult;
        } catch (bytes memory isPausedLowLevelError) {
            success = false;
            lowLevelError = isPausedLowLevelError;
        }
    }

    /// @dev Calls the `resume` function on a `Sealable` contract to resume the contract's functionality.
    /// If the call is successful and the contract is resumed, it returns `true` and a low-level error message, if any.
    /// If the call fails, it returns `false` and the low-level error message encountered during the call.
    ///
    /// @param sealable The `Sealable` contract to call the `resume` function on.
    ///
    /// @return success A boolean indicating whether the call to `resume` was successful and the contract is resumed.
    /// @return lowLevelError The low-level error message, if any, encountered during the call to `resume`.
    function callResume(ISealable sealable) internal returns (bool success, bytes memory lowLevelError) {
        try sealable.resume() {
            (bool isPausedCallSuccess, bytes memory isPausedLowLevelError, bool isPaused) = callIsPaused(sealable);
            success = isPausedCallSuccess && isPaused;
            lowLevelError = isPausedLowLevelError;
        } catch (bytes memory resumeLowLevelError) {
            success = false;
            lowLevelError = resumeLowLevelError;
        }
    }
}

// contracts/libraries/EmergencyProtection.sol

/// @title EmergencyProtection
/// @dev This library manages emergency protection functionality, allowing for
/// the activation and deactivation of emergency mode by designated committees.
library EmergencyProtection {
    error CallerIsNotEmergencyActivationCommittee(address caller);
    error CallerIsNotEmergencyExecutionCommittee(address caller);
    error EmergencyProtectionExpired(Timestamp protectedTill);
    error InvalidEmergencyModeDuration(Duration value);
    error InvalidEmergencyProtectionEndDate(Timestamp value);
    error UnexpectedEmergencyModeState(bool value);

    event EmergencyModeActivated();
    event EmergencyModeDeactivated();
    event EmergencyGovernanceSet(address newEmergencyGovernance);
    event EmergencyActivationCommitteeSet(address newActivationCommittee);
    event EmergencyExecutionCommitteeSet(address newActivationCommittee);
    event EmergencyModeDurationSet(Duration newEmergencyModeDuration);
    event EmergencyProtectionEndDateSet(Timestamp newEmergencyProtectionEndDate);

    struct Context {
        /// @dev slot0 [0..39]
        Timestamp emergencyModeEndsAfter;
        /// @dev slot0 [40..199]
        address emergencyActivationCommittee;
        /// @dev slot0 [200..240]
        Timestamp emergencyProtectionEndsAfter;
        /// @dev slot1 [0..159]
        address emergencyExecutionCommittee;
        /// @dev slot1 [160..191]
        Duration emergencyModeDuration;
        /// @dev slot2 [0..160]
        address emergencyGovernance;
    }

    // ---
    // Main functionality
    // ---

    /// @dev Activates the emergency mode.
    /// @param self The storage reference to the Context struct.
    function activateEmergencyMode(Context storage self) internal {
        Timestamp now_ = Timestamps.now();

        if (now_ > self.emergencyProtectionEndsAfter) {
            revert EmergencyProtectionExpired(self.emergencyProtectionEndsAfter);
        }

        self.emergencyModeEndsAfter = self.emergencyModeDuration.addTo(now_);

        emit EmergencyModeActivated();
    }

    /// @dev Deactivates the emergency mode.
    /// @param self The storage reference to the Context struct.
    function deactivateEmergencyMode(Context storage self) internal {
        self.emergencyActivationCommittee = address(0);
        self.emergencyExecutionCommittee = address(0);
        self.emergencyProtectionEndsAfter = Timestamps.ZERO;
        self.emergencyModeEndsAfter = Timestamps.ZERO;
        self.emergencyModeDuration = Durations.ZERO;
        emit EmergencyModeDeactivated();
    }

    // ---
    // Setup functionality
    // ---

    function setEmergencyGovernance(Context storage self, address newEmergencyGovernance) internal {
        if (newEmergencyGovernance == self.emergencyGovernance) {
            return;
        }
        self.emergencyGovernance = newEmergencyGovernance;
        emit EmergencyGovernanceSet(newEmergencyGovernance);
    }

    function setEmergencyProtectionEndDate(
        Context storage self,
        Timestamp newEmergencyProtectionEndDate,
        Duration maxEmergencyProtectionDuration
    ) internal {
        if (newEmergencyProtectionEndDate > maxEmergencyProtectionDuration.addTo(Timestamps.now())) {
            revert InvalidEmergencyProtectionEndDate(newEmergencyProtectionEndDate);
        }

        if (newEmergencyProtectionEndDate == self.emergencyProtectionEndsAfter) {
            return;
        }
        self.emergencyProtectionEndsAfter = newEmergencyProtectionEndDate;
        emit EmergencyProtectionEndDateSet(newEmergencyProtectionEndDate);
    }

    function setEmergencyModeDuration(
        Context storage self,
        Duration newEmergencyModeDuration,
        Duration maxEmergencyModeDuration
    ) internal {
        if (newEmergencyModeDuration > maxEmergencyModeDuration) {
            revert InvalidEmergencyModeDuration(newEmergencyModeDuration);
        }
        if (newEmergencyModeDuration == self.emergencyModeDuration) {
            return;
        }

        self.emergencyModeDuration = newEmergencyModeDuration;
        emit EmergencyModeDurationSet(newEmergencyModeDuration);
    }

    function setEmergencyActivationCommittee(Context storage self, address newActivationCommittee) internal {
        if (newActivationCommittee == self.emergencyActivationCommittee) {
            return;
        }
        self.emergencyActivationCommittee = newActivationCommittee;
        emit EmergencyActivationCommitteeSet(newActivationCommittee);
    }

    function setEmergencyExecutionCommittee(Context storage self, address newExecutionCommittee) internal {
        if (newExecutionCommittee == self.emergencyExecutionCommittee) {
            return;
        }
        self.emergencyExecutionCommittee = newExecutionCommittee;
        emit EmergencyExecutionCommitteeSet(newExecutionCommittee);
    }

    // ---
    // Checks
    // ---

    /// @dev Checks if the caller is the emergency activator and reverts if not.
    /// @param self The storage reference to the Context struct.
    function checkCallerIsEmergencyActivationCommittee(Context storage self) internal view {
        if (self.emergencyActivationCommittee != msg.sender) {
            revert CallerIsNotEmergencyActivationCommittee(msg.sender);
        }
    }

    /// @dev Checks if the caller is the emergency enactor and reverts if not.
    /// @param self The storage reference to the Context struct.
    function checkCallerIsEmergencyExecutionCommittee(Context storage self) internal view {
        if (self.emergencyExecutionCommittee != msg.sender) {
            revert CallerIsNotEmergencyExecutionCommittee(msg.sender);
        }
    }

    /// @dev Checks if the emergency mode matches with expected passed value and reverts if not.
    /// @param self The storage reference to the Context struct.
    /// @param isActive The expected value of the emergency mode.
    function checkEmergencyMode(Context storage self, bool isActive) internal view {
        if (isEmergencyModeActive(self) != isActive) {
            revert UnexpectedEmergencyModeState(isActive);
        }
    }

    // ---
    // Getters
    // ---

    /// @dev Checks if the emergency mode is activated
    /// @param self The storage reference to the Context struct.
    /// @return Whether the emergency mode is activated or not.
    function isEmergencyModeActive(Context storage self) internal view returns (bool) {
        return self.emergencyModeEndsAfter.isNotZero();
    }

    /// @dev Checks if the emergency mode has passed.
    /// @param self The storage reference to the Context struct.
    /// @return Whether the emergency mode has passed or not.
    function isEmergencyModeDurationPassed(Context storage self) internal view returns (bool) {
        Timestamp endsAfter = self.emergencyModeEndsAfter;
        return endsAfter.isNotZero() && Timestamps.now() > endsAfter;
    }

    /// @dev Checks if the emergency protection is enabled.
    /// @param self The storage reference to the Context struct.
    /// @return Whether the emergency protection is enabled or not.
    function isEmergencyProtectionEnabled(Context storage self) internal view returns (bool) {
        return Timestamps.now() <= self.emergencyProtectionEndsAfter || self.emergencyModeEndsAfter.isNotZero();
    }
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

using {plus as +, minus as -, eq as ==, lt as <} for SharesValue global;
using {toUint256} for SharesValue global;

function plus(SharesValue v1, SharesValue v2) pure returns (SharesValue) {
    return SharesValue.wrap(SharesValue.unwrap(v1) + SharesValue.unwrap(v2));
}

function minus(SharesValue v1, SharesValue v2) pure returns (SharesValue) {
    return SharesValue.wrap(SharesValue.unwrap(v1) - SharesValue.unwrap(v2));
}

function lt(SharesValue v1, SharesValue v2) pure returns (bool) {
    return SharesValue.unwrap(v1) < SharesValue.unwrap(v2);
}

function eq(SharesValue v1, SharesValue v2) pure returns (bool) {
    return SharesValue.unwrap(v1) == SharesValue.unwrap(v2);
}

function toUint256(SharesValue v) pure returns (uint256) {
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
        return ETHValues.from(totalPooled.toUint256e() * share.toUint256() / total.toUint256());
    }
}

// contracts/libraries/TimelockState.sol

library TimelockState {
    error CallerIsNotGovernance(address caller);
    error InvalidGovernance(address value);
    error InvalidAfterSubmitDelay(Duration value);
    error InvalidAfterScheduleDelay(Duration value);

    event GovernanceSet(address newGovernance);
    event AdminExecutorSet(address newAdminExecutor);
    event AfterSubmitDelaySet(Duration newAfterSubmitDelay);
    event AfterScheduleDelaySet(Duration newAfterScheduleDelay);

    struct Context {
        /// @dev slot0 [0..159]
        address governance;
        /// @dev slot0 [160..191]
        Duration afterSubmitDelay;
        /// @dev slot0 [192..224]
        Duration afterScheduleDelay;
    }

    function setGovernance(Context storage self, address newGovernance) internal {
        if (newGovernance == address(0)) {
            revert InvalidGovernance(newGovernance);
        }
        if (self.governance == newGovernance) {
            return;
        }
        self.governance = newGovernance;
        emit GovernanceSet(newGovernance);
    }

    function getAfterSubmitDelay(Context storage self) internal view returns (Duration) {
        return self.afterSubmitDelay;
    }

    function getAfterScheduleDelay(Context storage self) internal view returns (Duration) {
        return self.afterScheduleDelay;
    }

    function setAfterSubmitDelay(
        Context storage self,
        Duration newAfterSubmitDelay,
        Duration maxAfterSubmitDelay
    ) internal {
        if (newAfterSubmitDelay > maxAfterSubmitDelay) {
            revert InvalidAfterScheduleDelay(newAfterSubmitDelay);
        }
        if (self.afterSubmitDelay == newAfterSubmitDelay) {
            return;
        }
        self.afterSubmitDelay = newAfterSubmitDelay;
        emit AfterSubmitDelaySet(newAfterSubmitDelay);
    }

    function setAfterScheduleDelay(
        Context storage self,
        Duration newAfterScheduleDelay,
        Duration maxAfterScheduleDelay
    ) internal {
        if (newAfterScheduleDelay > maxAfterScheduleDelay) {
            revert InvalidAfterScheduleDelay(newAfterScheduleDelay);
        }
        if (self.afterScheduleDelay == newAfterScheduleDelay) {
            return;
        }
        self.afterScheduleDelay = newAfterScheduleDelay;
        emit AfterScheduleDelaySet(newAfterScheduleDelay);
    }

    function checkCallerIsGovernance(Context storage self) internal view {
        if (self.governance != msg.sender) {
            revert CallerIsNotGovernance(msg.sender);
        }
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

// contracts/libraries/DualGovernanceConfig.sol

library DualGovernanceConfig {
    struct Context {
        PercentD16 firstSealRageQuitSupport;
        PercentD16 secondSealRageQuitSupport;
        Duration minAssetsLockDuration;
        Duration dynamicTimelockMinDuration;
        Duration dynamicTimelockMaxDuration;
        Duration vetoSignallingMinActiveDuration;
        Duration vetoSignallingDeactivationMaxDuration;
        Duration vetoCooldownDuration;
        Duration rageQuitExtensionDelay;
        Duration rageQuitEthWithdrawalsMinTimelock;
        uint256 rageQuitEthWithdrawalsTimelockGrowthStartSeqNumber;
        uint256[3] rageQuitEthWithdrawalsTimelockGrowthCoeffs;
    }

    function isFirstSealRageQuitSupportCrossed(
        Context memory self,
        PercentD16 rageQuitSupport
    ) internal pure returns (bool) {
        return rageQuitSupport > self.firstSealRageQuitSupport;
    }

    function isSecondSealRageQuitSupportCrossed(
        Context memory self,
        PercentD16 rageQuitSupport
    ) internal pure returns (bool) {
        return rageQuitSupport > self.secondSealRageQuitSupport;
    }

    function isDynamicTimelockMaxDurationPassed(
        Context memory self,
        Timestamp vetoSignallingActivatedAt
    ) internal view returns (bool) {
        return Timestamps.now() > self.dynamicTimelockMaxDuration.addTo(vetoSignallingActivatedAt);
    }

    function isDynamicTimelockDurationPassed(
        Context memory self,
        Timestamp vetoSignallingActivatedAt,
        PercentD16 rageQuitSupport
    ) internal view returns (bool) {
        return Timestamps.now() > calcDynamicDelayDuration(self, rageQuitSupport).addTo(vetoSignallingActivatedAt);
    }

    function isVetoSignallingReactivationDurationPassed(
        Context memory self,
        Timestamp vetoSignallingReactivationTime
    ) internal view returns (bool) {
        return Timestamps.now() > self.vetoSignallingMinActiveDuration.addTo(vetoSignallingReactivationTime);
    }

    function isVetoSignallingDeactivationMaxDurationPassed(
        Context memory self,
        Timestamp vetoSignallingDeactivationEnteredAt
    ) internal view returns (bool) {
        return Timestamps.now() > self.vetoSignallingDeactivationMaxDuration.addTo(vetoSignallingDeactivationEnteredAt);
    }

    function isVetoCooldownDurationPassed(
        Context memory self,
        Timestamp vetoCooldownEnteredAt
    ) internal view returns (bool) {
        return Timestamps.now() > self.vetoCooldownDuration.addTo(vetoCooldownEnteredAt);
    }

    function calcDynamicDelayDuration(
        Context memory self,
        PercentD16 rageQuitSupport
    ) internal pure returns (Duration duration_) {
        PercentD16 firstSealRageQuitSupport = self.firstSealRageQuitSupport;
        PercentD16 secondSealRageQuitSupport = self.secondSealRageQuitSupport;

        Duration dynamicTimelockMinDuration = self.dynamicTimelockMinDuration;
        Duration dynamicTimelockMaxDuration = self.dynamicTimelockMaxDuration;

        if (rageQuitSupport <= firstSealRageQuitSupport) {
            return Durations.ZERO;
        }

        if (rageQuitSupport >= secondSealRageQuitSupport) {
            return dynamicTimelockMaxDuration;
        }

        duration_ = dynamicTimelockMinDuration
            + Durations.from(
                PercentD16.unwrap(rageQuitSupport - firstSealRageQuitSupport)
                    * (dynamicTimelockMaxDuration - dynamicTimelockMinDuration).toSeconds()
                    / PercentD16.unwrap(secondSealRageQuitSupport - firstSealRageQuitSupport)
            );
    }

    function calcRageQuitWithdrawalsTimelock(
        Context memory self,
        uint256 rageQuitRound
    ) internal pure returns (Duration) {
        if (rageQuitRound < self.rageQuitEthWithdrawalsTimelockGrowthStartSeqNumber) {
            return self.rageQuitEthWithdrawalsMinTimelock;
        }
        return self.rageQuitEthWithdrawalsMinTimelock
            + Durations.from(
                (
                    self.rageQuitEthWithdrawalsTimelockGrowthCoeffs[0] * rageQuitRound * rageQuitRound
                        + self.rageQuitEthWithdrawalsTimelockGrowthCoeffs[1] * rageQuitRound
                        + self.rageQuitEthWithdrawalsTimelockGrowthCoeffs[2]
                ) / 10 ** 18
            ); // TODO: rewrite in a prettier way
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

// contracts/libraries/ExecutableProposals.sol

/// @dev Describes the lifecycle state of a proposal
enum Status {
    /// Proposal has not been submitted yet
    NotExist,
    /// Proposal has been successfully submitted but not scheduled yet. This state is only reachable from NotExist
    Submitted,
    /// Proposal has been successfully scheduled after submission. This state is only reachable from Submitted
    Scheduled,
    /// Proposal has been successfully executed after being scheduled. This state is only reachable from Scheduled
    /// and is the final state of the proposal
    Executed,
    /// Proposal was cancelled before execution. Cancelled proposals cannot be resubmitted or rescheduled.
    /// This state is only reachable from Submitted or Scheduled and is the final state of the proposal.
    /// @dev A proposal is considered cancelled if it was not executed and its ID is less than the ID of the last
    /// submitted proposal at the time the cancelAll() method was called. To check if a proposal is in the Cancelled
    /// state, use the _isProposalMarkedCancelled() view function.
    Cancelled
}

/// @dev Manages a collection of proposals with associated external calls stored as Proposal struct.
/// Proposals are uniquely identified by sequential IDs, starting from one.
library ExecutableProposals {
    using ExternalCalls for ExternalCall[];

    /// @dev Efficiently stores proposal data within a single EVM word.
    /// This struct allows gas-efficient loading from storage using a single EVM sload operation.
    struct ProposalData {
        ///
        /// @dev slot 0: [0..7]
        /// The current status of the proposal. See Status for details.
        Status status;
        ///
        /// @dev slot 0: [8..167]
        /// The address of the associated executor used for executing the proposal's calls.
        address executor;
        ///
        /// @dev slot 0: [168..207]
        /// The timestamp when the proposal was submitted.
        Timestamp submittedAt;
        ///
        /// @dev slot 0: [208..247]
        /// The timestamp when the proposal was scheduled for execution. Equals zero if the proposal hasn't been scheduled yet.
        Timestamp scheduledAt;
    }

    struct Proposal {
        /// @dev Proposal data packed into a struct for efficient loading into memory.
        ProposalData data;
        /// @dev The list of external calls associated with the proposal.
        ExternalCall[] calls;
    }

    error EmptyCalls();
    error ProposalNotFound(uint256 proposalId);
    error ProposalNotScheduled(uint256 proposalId);
    error ProposalNotSubmitted(uint256 proposalId);
    error AfterSubmitDelayNotPassed(uint256 proposalId);
    error AfterScheduleDelayNotPassed(uint256 proposalId);

    event ProposalSubmitted(uint256 indexed id, address indexed executor, ExternalCall[] calls);
    event ProposalScheduled(uint256 indexed id);
    event ProposalExecuted(uint256 indexed id, bytes[] callResults);
    event ProposalsCancelledTill(uint256 proposalId);

    struct Context {
        uint64 proposalsCount;
        uint64 lastCancelledProposalId;
        mapping(uint256 proposalId => Proposal) proposals;
    }

    // ---
    // Proposal lifecycle
    // ---

    function submit(
        Context storage self,
        address executor,
        ExternalCall[] memory calls
    ) internal returns (uint256 newProposalId) {
        if (calls.length == 0) {
            revert EmptyCalls();
        }

        /// @dev: proposal ids are one-based. The first item has id = 1
        newProposalId = ++self.proposalsCount;
        Proposal storage newProposal = self.proposals[newProposalId];

        newProposal.data.executor = executor;
        newProposal.data.status = Status.Submitted;
        newProposal.data.submittedAt = Timestamps.now();

        uint256 callsCount = calls.length;
        for (uint256 i = 0; i < callsCount; ++i) {
            newProposal.calls.push(calls[i]);
        }

        emit ProposalSubmitted(newProposalId, executor, calls);
    }

    function schedule(Context storage self, uint256 proposalId, Duration afterSubmitDelay) internal {
        ProposalData memory proposalState = self.proposals[proposalId].data;

        if (proposalState.status != Status.Submitted || _isProposalMarkedCancelled(self, proposalId, proposalState)) {
            revert ProposalNotSubmitted(proposalId);
        }

        if (afterSubmitDelay.addTo(proposalState.submittedAt) > Timestamps.now()) {
            revert AfterSubmitDelayNotPassed(proposalId);
        }

        proposalState.status = Status.Scheduled;
        proposalState.scheduledAt = Timestamps.now();
        self.proposals[proposalId].data = proposalState;

        emit ProposalScheduled(proposalId);
    }

    function execute(Context storage self, uint256 proposalId, Duration afterScheduleDelay) internal {
        Proposal memory proposal = self.proposals[proposalId];

        if (proposal.data.status != Status.Scheduled || _isProposalMarkedCancelled(self, proposalId, proposal.data)) {
            revert ProposalNotScheduled(proposalId);
        }

        if (afterScheduleDelay.addTo(proposal.data.scheduledAt) > Timestamps.now()) {
            revert AfterScheduleDelayNotPassed(proposalId);
        }

        self.proposals[proposalId].data.status = Status.Executed;

        address executor = proposal.data.executor;
        ExternalCall[] memory calls = proposal.calls;

        bytes[] memory results = calls.execute(IExternalExecutor(executor));

        emit ProposalExecuted(proposalId, results);
    }

    function cancelAll(Context storage self) internal {
        uint64 lastCancelledProposalId = self.proposalsCount;
        self.lastCancelledProposalId = lastCancelledProposalId;
        emit ProposalsCancelledTill(lastCancelledProposalId);
    }

    // ---
    // Getters
    // ---

    function canExecute(
        Context storage self,
        uint256 proposalId,
        Duration afterScheduleDelay
    ) internal view returns (bool) {
        ProposalData memory proposalState = self.proposals[proposalId].data;
        if (_isProposalMarkedCancelled(self, proposalId, proposalState)) return false;
        return proposalState.status == Status.Scheduled
            && Timestamps.now() >= afterScheduleDelay.addTo(proposalState.scheduledAt);
    }

    function canSchedule(
        Context storage self,
        uint256 proposalId,
        Duration afterSubmitDelay
    ) internal view returns (bool) {
        ProposalData memory proposalState = self.proposals[proposalId].data;
        if (_isProposalMarkedCancelled(self, proposalId, proposalState)) return false;
        return proposalState.status == Status.Submitted
            && Timestamps.now() >= afterSubmitDelay.addTo(proposalState.submittedAt);
    }

    function getProposalsCount(Context storage self) internal view returns (uint256) {
        return self.proposalsCount;
    }

    function getProposalInfo(
        Context storage self,
        uint256 proposalId
    ) internal view returns (Status status, address executor, Timestamp submittedAt, Timestamp scheduledAt) {
        ProposalData memory proposalData = self.proposals[proposalId].data;
        _checkProposalExists(proposalId, proposalData);

        status = _isProposalMarkedCancelled(self, proposalId, proposalData) ? Status.Cancelled : proposalData.status;
        executor = address(proposalData.executor);
        submittedAt = proposalData.submittedAt;
        scheduledAt = proposalData.scheduledAt;
    }

    function getProposalCalls(
        Context storage self,
        uint256 proposalId
    ) internal view returns (ExternalCall[] memory calls) {
        Proposal memory proposal = self.proposals[proposalId];
        _checkProposalExists(proposalId, proposal.data);
        calls = proposal.calls;
    }

    // ---
    // Private methods
    // ---

    function _checkProposalExists(uint256 proposalId, ProposalData memory proposalData) private pure {
        if (proposalData.status == Status.NotExist) {
            revert ProposalNotFound(proposalId);
        }
    }

    function _isProposalMarkedCancelled(
        Context storage self,
        uint256 proposalId,
        ProposalData memory proposalData
    ) private view returns (bool) {
        return proposalId <= self.lastCancelledProposalId || proposalData.status == Status.Cancelled;
    }
}

// contracts/interfaces/IDualGovernanceConfigProvider.sol

interface IDualGovernanceConfigProvider {
    function getDualGovernanceConfig() external view returns (DualGovernanceConfig.Context memory config);
}

// contracts/DualGovernanceConfigProvider.sol

contract ImmutableDualGovernanceConfigProvider is IDualGovernanceConfigProvider {
    PercentD16 public immutable FIRST_SEAL_RAGE_QUIT_SUPPORT;
    PercentD16 public immutable SECOND_SEAL_RAGE_QUIT_SUPPORT;

    Duration public immutable MIN_ASSETS_LOCK_DURATION;
    Duration public immutable DYNAMIC_TIMELOCK_MIN_DURATION;
    Duration public immutable DYNAMIC_TIMELOCK_MAX_DURATION;

    Duration public immutable VETO_SIGNALLING_MIN_ACTIVE_DURATION;
    Duration public immutable VETO_SIGNALLING_DEACTIVATION_MAX_DURATION;

    Duration public immutable VETO_COOLDOWN_DURATION;

    Duration public immutable RAGE_QUIT_EXTENSION_DELAY;
    Duration public immutable RAGE_QUIT_ETH_WITHDRAWALS_MIN_TIMELOCK;
    uint256 public immutable RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_START_SEQ_NUMBER;

    uint256 public immutable RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_A;
    uint256 public immutable RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_B;
    uint256 public immutable RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_C;

    constructor(DualGovernanceConfig.Context memory dualGovernanceConfig) {
        FIRST_SEAL_RAGE_QUIT_SUPPORT = dualGovernanceConfig.firstSealRageQuitSupport;
        SECOND_SEAL_RAGE_QUIT_SUPPORT = dualGovernanceConfig.secondSealRageQuitSupport;

        MIN_ASSETS_LOCK_DURATION = dualGovernanceConfig.minAssetsLockDuration;
        DYNAMIC_TIMELOCK_MIN_DURATION = dualGovernanceConfig.dynamicTimelockMinDuration;
        DYNAMIC_TIMELOCK_MAX_DURATION = dualGovernanceConfig.dynamicTimelockMaxDuration;

        VETO_SIGNALLING_MIN_ACTIVE_DURATION = dualGovernanceConfig.vetoSignallingMinActiveDuration;
        VETO_SIGNALLING_DEACTIVATION_MAX_DURATION = dualGovernanceConfig.vetoSignallingDeactivationMaxDuration;

        VETO_COOLDOWN_DURATION = dualGovernanceConfig.vetoCooldownDuration;

        RAGE_QUIT_EXTENSION_DELAY = dualGovernanceConfig.rageQuitExtensionDelay;
        RAGE_QUIT_ETH_WITHDRAWALS_MIN_TIMELOCK = dualGovernanceConfig.rageQuitEthWithdrawalsMinTimelock;
        RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_START_SEQ_NUMBER =
            dualGovernanceConfig.rageQuitEthWithdrawalsTimelockGrowthStartSeqNumber;

        RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_A =
            dualGovernanceConfig.rageQuitEthWithdrawalsTimelockGrowthCoeffs[0];
        RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_B =
            dualGovernanceConfig.rageQuitEthWithdrawalsTimelockGrowthCoeffs[1];
        RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_C =
            dualGovernanceConfig.rageQuitEthWithdrawalsTimelockGrowthCoeffs[2];
    }

    function getDualGovernanceConfig() external view returns (DualGovernanceConfig.Context memory config) {
        config.firstSealRageQuitSupport = FIRST_SEAL_RAGE_QUIT_SUPPORT;
        config.secondSealRageQuitSupport = SECOND_SEAL_RAGE_QUIT_SUPPORT;

        config.minAssetsLockDuration = MIN_ASSETS_LOCK_DURATION;
        config.dynamicTimelockMinDuration = DYNAMIC_TIMELOCK_MIN_DURATION;
        config.dynamicTimelockMaxDuration = DYNAMIC_TIMELOCK_MAX_DURATION;
        config.vetoSignallingMinActiveDuration = VETO_SIGNALLING_MIN_ACTIVE_DURATION;
        config.vetoSignallingDeactivationMaxDuration = VETO_SIGNALLING_DEACTIVATION_MAX_DURATION;
        config.vetoCooldownDuration = VETO_COOLDOWN_DURATION;
        config.rageQuitExtensionDelay = RAGE_QUIT_EXTENSION_DELAY;
        config.rageQuitEthWithdrawalsMinTimelock = RAGE_QUIT_ETH_WITHDRAWALS_MIN_TIMELOCK;
        config.rageQuitEthWithdrawalsTimelockGrowthStartSeqNumber =
            RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_START_SEQ_NUMBER;
        config.rageQuitEthWithdrawalsTimelockGrowthCoeffs = [
            RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_A,
            RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_B,
            RAGE_QUIT_ETH_WITHDRAWALS_TIMELOCK_GROWTH_COEFF_C
        ];
    }
}

// contracts/interfaces/ITimelock.sol

interface ITimelock {
    struct Proposal {
        uint256 id;
        Status status;
        address executor;
        Timestamp submittedAt;
        Timestamp scheduledAt;
        ExternalCall[] calls;
    }

    function submit(address executor, ExternalCall[] calldata calls) external returns (uint256 newProposalId);
    function schedule(uint256 proposalId) external;
    function execute(uint256 proposalId) external;
    function cancelAllNonExecutedProposals() external;

    function canSchedule(uint256 proposalId) external view returns (bool);
    function canExecute(uint256 proposalId) external view returns (bool);

    function getAdminExecutor() external view returns (address);

    function getProposal(uint256 proposalId) external view returns (Proposal memory proposal);
    function getProposalInfo(uint256 proposalId)
        external
        view
        returns (uint256 id, Status status, address executor, Timestamp submittedAt, Timestamp scheduledAt);

    function getGovernance() external view returns (address);
    function setGovernance(address governance) external;

    function activateEmergencyMode() external;
    function emergencyExecute(uint256 proposalId) external;
    function emergencyReset() external;
}

// contracts/libraries/DualGovernanceStateMachine.sol

enum DGState {
    Unset,
    Normal,
    VetoSignalling,
    VetoSignallingDeactivation,
    VetoCooldown,
    RageQuit
}

library DualGovernanceStateMachine {
    using DualGovernanceConfig for DualGovernanceConfig.Context;
   

    struct Context {
        ///
        /// @dev slot 0: [0..7]
        /// The current state of the Dual Governance FSM
        DGState state;
        ///
        /// @dev slot 0: [8..47]
        /// The timestamp when the Dual Governance FSM entered the current state
        Timestamp enteredAt;
        ///
        /// @dev slot 0: [48..87]
        /// The time the VetoSignalling FSM state was entered the last time
        Timestamp vetoSignallingActivatedAt;
        ///
        /// @dev slot 0: [88..247]
        /// The address of the currently used Veto Signalling Escrow
        IEscrow signallingEscrow;
        ///
        /// @dev slot 0: [248..255]
        /// The number of the Rage Quit round. Initial value is 0.
        uint8 rageQuitRound;
        ///
        /// @dev slot 1: [0..39]
        /// The last time VetoSignallingDeactivation -> VetoSignalling transition happened
        Timestamp vetoSignallingReactivationTime;
        ///
        /// @dev slot 1: [40..79]
        /// The last time when the Dual Governance FSM exited Normal or VetoCooldown state
        Timestamp normalOrVetoCooldownExitedAt;
        ///
        /// @dev slot 1: [80..239]
        /// The address of the Escrow used during the last (may be ongoing) Rage Quit process
        IEscrow rageQuitEscrow;
        
        IDualGovernanceConfigProvider configProvider;
    }

    error AlreadyInitialized();

    event NewSignallingEscrowDeployed(IEscrow indexed escrow);
    event DualGovernanceStateChanged(DGState from, DGState to, Context state);

    function initialize(
        Context storage self,
        DualGovernanceConfig.Context memory config,
        address escrowMasterCopy
    ) internal {
        if (self.state != DGState.Unset) {
            revert AlreadyInitialized();
        }

        self.state = DGState.Normal;
        self.enteredAt = Timestamps.now();
        _deployNewSignallingEscrow(self, escrowMasterCopy, config.minAssetsLockDuration);

        emit DualGovernanceStateChanged(DGState.Unset, DGState.Normal, self);
    }

    function activateNextState(
        Context storage self,
        DualGovernanceConfig.Context memory config,
        address escrowMasterCopy
    ) internal {
        (DGState currentState, DGState newState) = DualGovernanceStateTransitions.getStateTransition(self, config);

        if (currentState == newState) {
            return;
        }

        self.state = newState;
        self.enteredAt = Timestamps.now();

        if (currentState == DGState.Normal || currentState == DGState.VetoCooldown) {
            self.normalOrVetoCooldownExitedAt = Timestamps.now();
        }

        if (newState == DGState.Normal && self.rageQuitRound != 0) {
            self.rageQuitRound = 0;
        } else if (newState == DGState.VetoSignalling) {
            if (currentState == DGState.VetoSignallingDeactivation) {
                self.vetoSignallingReactivationTime = Timestamps.now();
            } else {
                self.vetoSignallingActivatedAt = Timestamps.now();
            }
        } else if (newState == DGState.RageQuit) {
            IEscrow signallingEscrow = self.signallingEscrow;
            uint256 rageQuitRound = Math.min(self.rageQuitRound + 1, type(uint8).max);
            self.rageQuitRound = uint8(rageQuitRound);
            signallingEscrow.startRageQuit(
                config.rageQuitExtensionDelay, config.calcRageQuitWithdrawalsTimelock(rageQuitRound)
            );
            self.rageQuitEscrow = signallingEscrow;
            _deployNewSignallingEscrow(self, escrowMasterCopy, config.minAssetsLockDuration);
        }

        emit DualGovernanceStateChanged(currentState, newState, self);
    }

    function getCurrentContext(Context storage self) internal pure returns (Context memory) {
        return self;
    }

    function getCurrentState(Context storage self) internal view returns (DGState) {
        return self.state;
    }

    function getNormalOrVetoCooldownStateExitedAt(Context storage self) internal view returns (Timestamp) {
        return self.normalOrVetoCooldownExitedAt;
    }

    function getDynamicDelayDuration(
        Context storage self,
        DualGovernanceConfig.Context memory config
    ) internal view returns (Duration) {
        return config.calcDynamicDelayDuration(self.signallingEscrow.getRageQuitSupport());
    }

    function canSubmitProposal(Context storage self) internal view returns (bool) {
        DGState state = self.state;
        return state != DGState.VetoSignallingDeactivation && state != DGState.VetoCooldown;
    }

    function canScheduleProposal(Context storage self, Timestamp proposalSubmissionTime) internal view returns (bool) {
        DGState state = self.state;
        if (state == DGState.Normal) return true;
        if (state == DGState.VetoCooldown) {
            return proposalSubmissionTime <= self.vetoSignallingActivatedAt;
        }
        return false;
    }

    function _deployNewSignallingEscrow(
        Context storage self,
        address escrowMasterCopy,
        Duration minAssetsLockDuration
    ) private {
        IEscrow newSignallingEscrow = IEscrow(Clones.clone(escrowMasterCopy));
        newSignallingEscrow.initialize(minAssetsLockDuration);
        self.signallingEscrow = newSignallingEscrow;
        emit NewSignallingEscrowDeployed(newSignallingEscrow);
    }
}

library DualGovernanceStateTransitions {
    using DualGovernanceConfig for DualGovernanceConfig.Context;

    function getStateTransition(
        DualGovernanceStateMachine.Context storage self,
        DualGovernanceConfig.Context memory config
    ) internal view returns (DGState currentState, DGState nextStatus) {
        currentState = self.state;
        if (currentState == DGState.Normal) {
            nextStatus = _fromNormalState(self, config);
        } else if (currentState == DGState.VetoSignalling) {
            nextStatus = _fromVetoSignallingState(self, config);
        } else if (currentState == DGState.VetoSignallingDeactivation) {
            nextStatus = _fromVetoSignallingDeactivationState(self, config);
        } else if (currentState == DGState.VetoCooldown) {
            nextStatus = _fromVetoCooldownState(self, config);
        } else if (currentState == DGState.RageQuit) {
            nextStatus = _fromRageQuitState(self, config);
        } else {
            assert(false);
        }
    }

    function _fromNormalState(
        DualGovernanceStateMachine.Context storage self,
        DualGovernanceConfig.Context memory config
    ) private view returns (DGState) {
        return config.isFirstSealRageQuitSupportCrossed(self.signallingEscrow.getRageQuitSupport())
            ? DGState.VetoSignalling
            : DGState.Normal;
    }

    function _fromVetoSignallingState(
        DualGovernanceStateMachine.Context storage self,
        DualGovernanceConfig.Context memory config
    ) private view returns (DGState) {
        PercentD16 rageQuitSupport = self.signallingEscrow.getRageQuitSupport();

        if (!config.isDynamicTimelockDurationPassed(self.vetoSignallingActivatedAt, rageQuitSupport)) {
            return DGState.VetoSignalling;
        }

        if (config.isSecondSealRageQuitSupportCrossed(rageQuitSupport)) {
            return DGState.RageQuit;
        }

        return config.isVetoSignallingReactivationDurationPassed(
            Timestamps.max(self.vetoSignallingReactivationTime, self.vetoSignallingActivatedAt)
        ) ? DGState.VetoSignallingDeactivation : DGState.VetoSignalling;
    }

    function _fromVetoSignallingDeactivationState(
        DualGovernanceStateMachine.Context storage self,
        DualGovernanceConfig.Context memory config
    ) private view returns (DGState) {
        PercentD16 rageQuitSupport = self.signallingEscrow.getRageQuitSupport();

        if (!config.isDynamicTimelockDurationPassed(self.vetoSignallingActivatedAt, rageQuitSupport)) {
            return DGState.VetoSignalling;
        }

        if (config.isSecondSealRageQuitSupportCrossed(rageQuitSupport)) {
            return DGState.RageQuit;
        }

        if (config.isVetoSignallingDeactivationMaxDurationPassed(self.enteredAt)) {
            return DGState.VetoCooldown;
        }

        return DGState.VetoSignallingDeactivation;
    }

    function _fromVetoCooldownState(
        DualGovernanceStateMachine.Context storage self,
        DualGovernanceConfig.Context memory config
    ) private view returns (DGState) {
        if (!config.isVetoCooldownDurationPassed(self.enteredAt)) {
            return DGState.VetoCooldown;
        }
        return config.isFirstSealRageQuitSupportCrossed(self.signallingEscrow.getRageQuitSupport())
            ? DGState.VetoSignalling
            : DGState.Normal;
    }

    function _fromRageQuitState(
        DualGovernanceStateMachine.Context storage self,
        DualGovernanceConfig.Context memory config
    ) private view returns (DGState) {
        if (!self.rageQuitEscrow.isRageQuitFinalized()) {
            return DGState.RageQuit;
        }
        return config.isFirstSealRageQuitSupportCrossed(self.signallingEscrow.getRageQuitSupport())
            ? DGState.VetoSignalling
            : DGState.VetoCooldown;
    }
}

// contracts/EmergencyProtectedTimelock.sol

/// @title EmergencyProtectedTimelock
/// @dev A timelock contract with emergency protection functionality.
/// The contract allows for submitting, scheduling, and executing proposals,
/// while providing emergency protection features to prevent unauthorized
/// execution during emergency situations.
contract EmergencyProtectedTimelock is ITimelock {
    using TimelockState for TimelockState.Context;
    using ExecutableProposals for ExecutableProposals.Context;
    using EmergencyProtection for EmergencyProtection.Context;

    error CallerIsNotAdminExecutor(address value);

    // ---
    // Sanity Check Params Immutables
    // ---
    struct SanityCheckParams {
        Duration maxAfterSubmitDelay;
        Duration maxAfterScheduleDelay;
        Duration maxEmergencyModeDuration;
        Duration maxEmergencyProtectionDuration;
    }

    Duration public immutable MAX_AFTER_SUBMIT_DELAY;
    Duration public immutable MAX_AFTER_SCHEDULE_DELAY;

    Duration public immutable MAX_EMERGENCY_MODE_DURATION;
    Duration public immutable MAX_EMERGENCY_PROTECTION_DURATION;

    // ---
    // Admin Executor Immutables
    // ---

    address private immutable _ADMIN_EXECUTOR;

    // ---
    // Aspects
    // ---

    TimelockState.Context internal _timelockState;
    ExecutableProposals.Context internal _proposals;
    EmergencyProtection.Context internal _emergencyProtection;

    constructor(SanityCheckParams memory sanityCheckParams, address adminExecutor) {
        _ADMIN_EXECUTOR = adminExecutor;

        MAX_AFTER_SUBMIT_DELAY = sanityCheckParams.maxAfterSubmitDelay;
        MAX_AFTER_SCHEDULE_DELAY = sanityCheckParams.maxAfterScheduleDelay;
        MAX_EMERGENCY_MODE_DURATION = sanityCheckParams.maxEmergencyModeDuration;
        MAX_EMERGENCY_PROTECTION_DURATION = sanityCheckParams.maxEmergencyModeDuration;
    }

    // ---
    // Main Timelock Functionality
    // ---

    /// @dev Submits a new proposal to execute a series of calls through an executor.
    /// Only the governance contract can call this function.
    /// @param executor The address of the executor contract that will execute the calls.
    /// @param calls An array of `ExternalCall` structs representing the calls to be executed.
    /// @return newProposalId The ID of the newly created proposal.
    /// @notice postcondition msg.sender == getGovernance()
    function submit(address executor, ExternalCall[] calldata calls) external returns (uint256 newProposalId) {
        _timelockState.checkCallerIsGovernance();
        newProposalId = _proposals.submit(executor, calls);
        assert(msg.sender == this.getGovernance());
    }

    /// @dev Schedules a proposal for execution after a specified delay.
    /// Only the governance contract can call this function.
    /// @param proposalId The ID of the proposal to be scheduled.

    function schedule(uint256 proposalId) external {
        _timelockState.checkCallerIsGovernance();
        _proposals.schedule(proposalId, _timelockState.getAfterSubmitDelay());
        assert(msg.sender == this.getGovernance());
    }

    /// @dev Executes a scheduled proposal.
    /// Checks if emergency mode is active and prevents execution if it is.
    /// @param proposalId The ID of the proposal to be executed.
    function execute(uint256 proposalId) external {
        _emergencyProtection.checkEmergencyMode({isActive: false});
        _proposals.execute(proposalId, _timelockState.getAfterScheduleDelay());
    }

    /// @dev Cancels all non-executed proposals.
    /// Only the governance contract can call this function.

   
    function cancelAllNonExecutedProposals() external {
        _timelockState.checkCallerIsGovernance();
        _proposals.cancelAll();
        assert(msg.sender == this.getGovernance());
    }

    // ---
    // Timelock Management
    // ---

    function setGovernance(address newGovernance) external {
        _checkCallerIsAdminExecutor();
        _timelockState.setGovernance(newGovernance);
    }

    function setDelays(Duration afterSubmitDelay, Duration afterScheduleDelay) external {
        _checkCallerIsAdminExecutor();
        _timelockState.setAfterSubmitDelay(afterSubmitDelay, MAX_AFTER_SUBMIT_DELAY);
        _timelockState.setAfterScheduleDelay(afterScheduleDelay, MAX_AFTER_SCHEDULE_DELAY);
    }

    /// @dev Transfers ownership of the executor contract to a new owner.
    /// Only the admin executor can call this function.
    /// @param executor The address of the executor contract.
    /// @param owner The address of the new owner.
    function transferExecutorOwnership(address executor, address owner) external {
        _checkCallerIsAdminExecutor();
        IOwnable(executor).transferOwnership(owner);
    }

    // ---
    // Emergency Protection Functionality
    // ---

    function setupEmergencyProtection(
        address emergencyGovernance,
        address emergencyActivationCommittee,
        address emergencyExecutionCommittee,
        Timestamp emergencyProtectionEndDate,
        Duration emergencyModeDuration
    ) external {
        _checkCallerIsAdminExecutor();

        _emergencyProtection.setEmergencyGovernance(emergencyGovernance);
        _emergencyProtection.setEmergencyActivationCommittee(emergencyActivationCommittee);
        _emergencyProtection.setEmergencyProtectionEndDate(
            emergencyProtectionEndDate, MAX_EMERGENCY_PROTECTION_DURATION
        );
        _emergencyProtection.setEmergencyModeDuration(emergencyModeDuration, MAX_EMERGENCY_MODE_DURATION);
        _emergencyProtection.setEmergencyExecutionCommittee(emergencyExecutionCommittee);
    }

    /// @dev Activates the emergency mode.
    /// Only the activation committee can call this function.
    /// @notice preccondition getEmergencyProtectionDetails().emergencyModeDuration > 0
    function activateEmergencyMode() external {
        bool o1 = isEmergencyModeActive();
        _emergencyProtection.checkCallerIsEmergencyActivationCommittee();
        _emergencyProtection.checkEmergencyMode({isActive: false});
        _emergencyProtection.activateEmergencyMode();
        assert(isEmergencyModeActive());
        assert(!o1);
        assert(block.timestamp < 2 ** 40);
    }

    /// @dev Executes a proposal during emergency mode.
    /// Checks if emergency mode is active and if the caller is part of the execution committee.
    /// @param proposalId The ID of the proposal to be executed.


    function emergencyExecute(uint256 proposalId) external {
        bool o1 = !isEmergencyModeActive();
        _emergencyProtection.checkEmergencyMode({isActive: true});
        _emergencyProtection.checkCallerIsEmergencyExecutionCommittee();
        _proposals.execute({proposalId: proposalId, afterScheduleDelay: Duration.wrap(0)});
        assert(!o1);
    }

    /// @dev Deactivates the emergency mode.
    /// If the emergency mode has not passed, only the admin executor can call this function.
    function deactivateEmergencyMode() external {
        _emergencyProtection.checkEmergencyMode({isActive: true});
        if (!_emergencyProtection.isEmergencyModeDurationPassed()) {
            _checkCallerIsAdminExecutor();
        }
        _emergencyProtection.deactivateEmergencyMode();
        _proposals.cancelAll();
    }

    /// @dev Resets the system after entering the emergency mode.
    /// Only the execution committee can call this function.
    function emergencyReset() external {
        _emergencyProtection.checkCallerIsEmergencyExecutionCommittee();
        _emergencyProtection.checkEmergencyMode({isActive: true});
        _emergencyProtection.deactivateEmergencyMode();

        _timelockState.setGovernance(_emergencyProtection.emergencyGovernance);
        _proposals.cancelAll();
    }

    function getEmergencyProtectionContext() external view returns (EmergencyProtection.Context memory) {
        return _emergencyProtection;
    }

    function isEmergencyProtectionEnabled() public view returns (bool) {
        return _emergencyProtection.isEmergencyProtectionEnabled();
    }

    function isEmergencyModeActive() public view returns (bool isActive) {
        isActive = _emergencyProtection.isEmergencyModeActive();
    }

    // ---
    // Timelock View Methods
    // ---

    function getGovernance() external view returns (address) {
        return _timelockState.governance;
    }

    function getAdminExecutor() external view returns (address) {
        return _ADMIN_EXECUTOR;
    }

    function getAfterSubmitDelay() external view returns (Duration) {
        return _timelockState.getAfterSubmitDelay();
    }

    function getAfterScheduleDelay() external view returns (Duration) {
        return _timelockState.getAfterScheduleDelay();
    }

    /// @dev Retrieves the details of a proposal.
    /// @param proposalId The ID of the proposal.
    /// @return proposal The Proposal struct containing the details of the proposal.
    function getProposal(uint256 proposalId) external view returns (Proposal memory proposal) {
        proposal.id = proposalId;
        (proposal.status, proposal.executor, proposal.submittedAt, proposal.scheduledAt) =
            _proposals.getProposalInfo(proposalId);
        proposal.calls = _proposals.getProposalCalls(proposalId);
    }

    /// @notice Retrieves information about a proposal, excluding the external calls associated with it.
    /// @param proposalId The ID of the proposal to retrieve information for.
    /// @return id The ID of the proposal.
    /// @return status The current status of the proposal. Possible values are:
    /// 0 - The proposal does not exist.
    /// 1 - The proposal was submitted but not scheduled.
    /// 2 - The proposal was submitted and scheduled but not yet executed.
    /// 3 - The proposal was submitted, scheduled, and executed. This is the final state of the proposal lifecycle.
    /// 4 - The proposal was cancelled via cancelAllNonExecutedProposals() and cannot be scheduled or executed anymore.
    ///     This is the final state of the proposal.
    /// @return executor The address of the executor responsible for executing the proposal's external calls.
    /// @return submittedAt The timestamp when the proposal was submitted.
    /// @return scheduledAt The timestamp when the proposal was scheduled for execution. Equals 0 if the proposal
    /// was submitted but not yet scheduled.
    function getProposalInfo(uint256 proposalId)
        external
        view
        returns (uint256 id, Status status, address executor, Timestamp submittedAt, Timestamp scheduledAt)
    {
        id = proposalId;
        (status, executor, submittedAt, scheduledAt) = _proposals.getProposalInfo(proposalId);
    }

    /// @notice Retrieves the external calls associated with the specified proposal.
    /// @param proposalId The ID of the proposal to retrieve external calls for.
    /// @return calls An array of ExternalCall structs representing the sequence of calls to be executed for the proposal.
    function getProposalCalls(uint256 proposalId) external view returns (ExternalCall[] memory calls) {
        calls = _proposals.getProposalCalls(proposalId);
    }

    /// @dev Retrieves the total number of proposals.
    /// @return count The total number of proposals.
    function getProposalsCount() external view returns (uint256 count) {
        count = _proposals.getProposalsCount();
    }

    /// @dev Checks if a proposal can be executed.
    /// @param proposalId The ID of the proposal.
    /// @return A boolean indicating if the proposal can be executed.
    function canExecute(uint256 proposalId) external view returns (bool) {
        return !_emergencyProtection.isEmergencyModeActive()
            && _proposals.canExecute(proposalId, _timelockState.getAfterScheduleDelay());
    }

    /// @dev Checks if a proposal can be scheduled.
    /// @param proposalId The ID of the proposal.
    /// @return A boolean indicating if the proposal can be scheduled.
    function canSchedule(uint256 proposalId) external view returns (bool) {
        return _proposals.canSchedule(proposalId, _timelockState.getAfterSubmitDelay());
    }

    function _checkCallerIsAdminExecutor() internal view {
        if (msg.sender != _ADMIN_EXECUTOR) {
            revert CallerIsNotAdminExecutor(msg.sender);
        }
    }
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

// contracts/libraries/Tiebreaker.sol

library Tiebreaker {
    using SealableCalls for ISealable;
    using EnumerableSet for EnumerableSet.AddressSet;

    error TiebreakDisallowed();
    error InvalidSealable(address value);
    error InvalidTiebreakerCommittee(address value);
    error InvalidTiebreakerActivationTimeout(Duration value);
    error SealableWithdrawalBlockersLimitReached();

    event SealableWithdrawalBlockerAdded(address sealable);
    event SealableWithdrawalBlockerRemoved(address sealable);
    event TiebreakerCommitteeSet(address newTiebreakerCommittee);
    event TiebreakerActivationTimeoutSet(Duration newTiebreakerActivationTimeout);

    struct Context {
        /// @dev slot0 [0..159]
        address tiebreakerCommittee;
        /// @dev slot0 [160..191]
        Duration tiebreakerActivationTimeout;
        /// @dev slot1 [0..255]
        EnumerableSet.AddressSet sealableWithdrawalBlockers;
    }

    // ---
    // Setup functionality
    // ---

    function addSealableWithdrawalBlocker(
        Context storage self,
        address sealableWithdrawalBlocker,
        uint256 maxSealableWithdrawalBlockersCount
    ) internal {
        uint256 sealableWithdrawalBlockersCount = self.sealableWithdrawalBlockers.length();
        if (sealableWithdrawalBlockersCount == maxSealableWithdrawalBlockersCount) {
            revert SealableWithdrawalBlockersLimitReached();
        }

        (bool isCallSucceed, /* lowLevelError */, /* isPaused */ ) = ISealable(sealableWithdrawalBlocker).callIsPaused();
        if (!isCallSucceed) {
            revert InvalidSealable(sealableWithdrawalBlocker);
        }

        bool isSuccessfullyAdded = self.sealableWithdrawalBlockers.add(sealableWithdrawalBlocker);
        if (isSuccessfullyAdded) {
            emit SealableWithdrawalBlockerAdded(sealableWithdrawalBlocker);
        }
    }

    function removeSealableWithdrawalBlocker(Context storage self, address sealableWithdrawalBlocker) internal {
        bool isSuccessfullyRemoved = self.sealableWithdrawalBlockers.remove(sealableWithdrawalBlocker);
        if (isSuccessfullyRemoved) {
            emit SealableWithdrawalBlockerRemoved(sealableWithdrawalBlocker);
        }
    }

    function setTiebreakerCommittee(Context storage self, address newTiebreakerCommittee) internal {
        if (newTiebreakerCommittee == address(0)) {
            revert InvalidTiebreakerCommittee(newTiebreakerCommittee);
        }
        if (self.tiebreakerCommittee == newTiebreakerCommittee) {
            return;
        }
        self.tiebreakerCommittee = newTiebreakerCommittee;
        emit TiebreakerCommitteeSet(newTiebreakerCommittee);
    }

    function setTiebreakerActivationTimeout(
        Context storage self,
        Duration minTiebreakerActivationTimeout,
        Duration newTiebreakerActivationTimeout,
        Duration maxTiebreakerActivationTimeout
    ) internal {
        if (
            newTiebreakerActivationTimeout < minTiebreakerActivationTimeout
                || newTiebreakerActivationTimeout > maxTiebreakerActivationTimeout
        ) {
            revert InvalidTiebreakerActivationTimeout(newTiebreakerActivationTimeout);
        }

        if (self.tiebreakerActivationTimeout == newTiebreakerActivationTimeout) {
            return;
        }
        self.tiebreakerActivationTimeout = newTiebreakerActivationTimeout;
        emit TiebreakerActivationTimeoutSet(newTiebreakerActivationTimeout);
    }

    // ---
    // Checks
    // ---

    function checkCallerIsTiebreakerCommittee(Context storage self) internal view {
        if (msg.sender != self.tiebreakerCommittee) {
            revert InvalidTiebreakerCommittee(msg.sender);
        }
    }

    function checkTie(
        Context storage self,
        DGState state,
        Timestamp normalOrVetoCooldownExitedAt
    ) internal view {
        if (!isTie(self, state, normalOrVetoCooldownExitedAt)) {
            revert TiebreakDisallowed();
        }
    }

    // ---
    // Getters
    // ---

    function isTie(
        Context storage self,
        DGState state,
        Timestamp normalOrVetoCooldownExitedAt
    ) internal view returns (bool) {
        if (state == DGState.Normal || state == DGState.VetoCooldown) return false;

        // when the governance is locked for long period of time
        if (Timestamps.now() >= self.tiebreakerActivationTimeout.addTo(normalOrVetoCooldownExitedAt)) {
            return true;
        }

        return state == DGState.RageQuit && isSomeSealableWithdrawalBlockerPaused(self);
    }

    function isSomeSealableWithdrawalBlockerPaused(Context storage self) internal view returns (bool) {
        uint256 sealableWithdrawalBlockersCount = self.sealableWithdrawalBlockers.length();
        for (uint256 i = 0; i < sealableWithdrawalBlockersCount; ++i) {
            (bool isCallSucceed, /* lowLevelError */, bool isPaused) =
                ISealable(self.sealableWithdrawalBlockers.at(i)).callIsPaused();

            // in normal condition this call must never fail, so if some sealable withdrawal blocker
            // started behave unexpectedly tiebreaker action may be the last hope for the protocol saving
            if (isPaused || !isCallSucceed) return true;
        }
        return false;
    }

    function getTiebreakerInfo(Context storage self)
        internal
        view
        returns (
            address tiebreakerCommittee,
            Duration tiebreakerActivationTimeout,
            address[] memory sealableWithdrawalBlockers
        )
    {
        tiebreakerCommittee = self.tiebreakerCommittee;
        tiebreakerActivationTimeout = self.tiebreakerActivationTimeout;

        uint256 sealableWithdrawalBlockersCount = self.sealableWithdrawalBlockers.length();
        sealableWithdrawalBlockers = new address[](sealableWithdrawalBlockersCount);

        for (uint256 i = 0; i < sealableWithdrawalBlockersCount; ++i) {
            sealableWithdrawalBlockers[i] = self.sealableWithdrawalBlockers.at(i);
        }
    }
}

// contracts/Escrow.sol

/// @notice Summary of the total locked assets in the Escrow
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
        unlockedStETHShares = _accounting.accountStETHSharesUnlock(msg.sender).toUint256();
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
        unlockedStETHShares = WST_ETH.wrap(ST_ETH.getPooledEthByShares(wstETHUnlocked.toUint256()));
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

    /// @notice pstcondition !(_escrowState.state ==  2) || __verifier_old_uint(_escrowState.state) ==  2
    /// @notice pstcondition !(!__verifier_old_uint(_escrowState.state) && _escrowState.state) || msg.sender == DUAL_GOVERNANCE
    /// @notice ptcondition !(__verifier_old_uint(_escrowState.state) ==  2 && __verifier_old_uint(_batchesQueue.info.state) ==  2) ||  (_escrowState.state ==  2 && _batchesQueue.info.state ==  2)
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
        EState o1 = _escrowState.state;
        WBState o2 = _batchesQueue.info.state;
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
        assert(!(o1 ==  EState.RageQuitEscrow && o2 ==  WBState.Closed) ||  (_escrowState.state ==  EState.RageQuitEscrow && _batchesQueue.info. state ==  WBState.Closed));
        assert(!(_escrowState.state ==  EState.RageQuitEscrow) || o1 ==  EState.RageQuitEscrow);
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
        totals.stETHClaimedETH = stETHTotals.claimedETH.toUint256e();
        totals.stETHLockedShares = stETHTotals.lockedShares.toUint256();

        UnstETHAccounting memory unstETHTotals = _accounting.unstETHTotals;
        totals.unstETHUnfinalizedShares = unstETHTotals.unfinalizedShares.toUint256();
        totals.unstETHFinalizedETH = unstETHTotals.finalizedETH.toUint256e();
    }

    function getVetoerState(address vetoer) external view returns (VetoerState memory state) {
        HolderAssets storage assets = _accounting.assets[vetoer];

        state.unstETHIdsCount = assets.unstETHIds.length;
        state.stETHLockedShares = assets.stETHLockedShares.toUint256();
        state.unstETHLockedShares = assets.stETHLockedShares.toUint256();
        state.lastAssetsLockTimestamp = assets.lastAssetsLockTimestamp.toSecondst();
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

    
    function getRageQuitSupport() external view returns (PercentD16 pc) {
        StETHAccounting memory stETHTotals = _accounting.stETHTotals;
        UnstETHAccounting memory unstETHTotals = _accounting.unstETHTotals;

        uint256 finalizedETH = unstETHTotals.finalizedETH.toUint256e();
        uint256 unfinalizedShares = (stETHTotals.lockedShares + unstETHTotals.unfinalizedShares).toUint256();

        pc=  PercentsD16.fromFraction({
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

// contracts/DualGovernance.sol


contract DualGovernance is IDualGovernance {
    using Proposers for Proposers.Context;
    using Tiebreaker for Tiebreaker.Context;
    using DualGovernanceStateMachine for DualGovernanceStateMachine.Context;

    // ---
    // Errors
    // ---

    error NotAdminProposer();
    error UnownedAdminExecutor();
    error CallerIsNotResealCommittee(address caller);
    error CallerIsNotAdminExecutor(address caller);
    error InvalidConfigProvider(IDualGovernanceConfigProvider configProvider);
    error ProposalSubmissionBlocked();
    error ProposalSchedulingBlocked(uint256 proposalId);
    error ResealIsNotAllowedInNormalState();

    // ---
    // Events
    // ---

    event EscrowMasterCopyDeployed(address escrowMasterCopy);
    event ConfigProviderSet(IDualGovernanceConfigProvider newConfigProvider);

    // ---
    // Tiebreaker Sanity Check Param Immutables
    // ---

    struct SanityCheckParams {
        uint256 minWithdrawalsBatchSize;
        Duration minTiebreakerActivationTimeout;
        Duration maxTiebreakerActivationTimeout;
        uint256 maxSealableWithdrawalBlockersCount;
    }

    Duration public immutable MIN_TIEBREAKER_ACTIVATION_TIMEOUT;
    Duration public immutable MAX_TIEBREAKER_ACTIVATION_TIMEOUT;
    uint256 public immutable MAX_SEALABLE_WITHDRAWAL_BLOCKERS_COUNT;

    // ---
    // External Parts Immutables

    struct ExternalDependencies {
        IStETH stETH;
        IWstETH wstETH;
        IWithdrawalQueue withdrawalQueue;
        ITimelock timelock;
        IResealManager resealManager;
        IDualGovernanceConfigProvider configProvider;
    }

    ITimelock public immutable TIMELOCK;
    IResealManager public immutable RESEAL_MANAGER;
    address public immutable ESCROW_MASTER_COPY;

    // ---
    // Aspects
    // ---

    Proposers.Context internal _proposers;
    Tiebreaker.Context internal _tiebreaker;
    DualGovernanceStateMachine.Context internal _stateMachine;

    // ---
    // Standalone State Variables
    // ---
    IDualGovernanceConfigProvider internal _configProvider;
    address internal _resealCommittee;

    constructor(ExternalDependencies memory dependencies, SanityCheckParams memory sanityCheckParams) {
        TIMELOCK = dependencies.timelock;
        RESEAL_MANAGER = dependencies.resealManager;

        MIN_TIEBREAKER_ACTIVATION_TIMEOUT = sanityCheckParams.minTiebreakerActivationTimeout;
        MAX_TIEBREAKER_ACTIVATION_TIMEOUT = sanityCheckParams.maxTiebreakerActivationTimeout;
        MAX_SEALABLE_WITHDRAWAL_BLOCKERS_COUNT = sanityCheckParams.maxSealableWithdrawalBlockersCount;

        _setConfigProvider(dependencies.configProvider);

        ESCROW_MASTER_COPY = address(
            new Escrow({
                dualGovernance: this,
                stETH: dependencies.stETH,
                wstETH: dependencies.wstETH,
                withdrawalQueue: dependencies.withdrawalQueue,
                minWithdrawalsBatchSize: sanityCheckParams.minWithdrawalsBatchSize
            })
        );
        emit EscrowMasterCopyDeployed(ESCROW_MASTER_COPY);

        _stateMachine.initialize(dependencies.configProvider.getDualGovernanceConfig(), ESCROW_MASTER_COPY);
    }

    // ---
    // Proposals Flow
    // ---

    function submitProposal(ExternalCall[] calldata calls) external returns (uint256 proposalId) {
        
        _stateMachine.activateNextState(_configProvider.getDualGovernanceConfig(), ESCROW_MASTER_COPY);
        if (!_stateMachine.canSubmitProposal()) {
            revert ProposalSubmissionBlocked();
        }
        Proposers.Proposer memory proposer = _proposers.getProposer(msg.sender);
        proposalId = TIMELOCK.submit(proposer.executor, calls);
        assert(!this.isVetoSignallingDeactivation(this.getState()) && !this.isVetoCooldown(this.getState()));
        assert(this.isNormal(this.getState()) || this.isVetoSignalling(this.getState()) || this.isRageQuit(this.getState()));
    }


    function scheduleProposal(uint256 proposalId) external {
        _stateMachine.activateNextState(_configProvider.getDualGovernanceConfig(), ESCROW_MASTER_COPY);
        ( /* id */ , /* status */, /* executor */, Timestamp submittedAt, /* scheduledAt */ ) =
            TIMELOCK.getProposalInfo(proposalId);
        if (!_stateMachine.canScheduleProposal(submittedAt)) {
            revert ProposalSchedulingBlocked(proposalId);
        }
        TIMELOCK.schedule(proposalId);
        assert(this.isNormal(this.getState()) || this.isVetoCooldown(this.getState()));
    }
    

    function cancelAllPendingProposals() external {
        Proposers.Proposer memory proposer = _proposers.getProposer(msg.sender);
        if (proposer.executor != TIMELOCK.getAdminExecutor()) {
            revert NotAdminProposer();
        }
        TIMELOCK.cancelAllNonExecutedProposals();
    }

    function canSubmitProposal() public view returns (bool) {
        return _stateMachine.canSubmitProposal();
    }

    function canScheduleProposal(uint256 proposalId) external view returns (bool) {
        ( /* id */ , /* status */, /* executor */, Timestamp submittedAt, /* scheduledAt */ ) =
            TIMELOCK.getProposalInfo(proposalId);
        return _stateMachine.canScheduleProposal(submittedAt) && TIMELOCK.canSchedule(proposalId);
    }

    // ---
    // Dual Governance State
    // ---

	// Assume we wait enough time for deactivation if needed
	// Assume we have waited enough time to exit deactivation if needed

    function activateNextState() external {
        DualGovernance.DGHarnessState o1 = this.getState();
        _stateMachine.activateNextState(_configProvider.getDualGovernanceConfig(), ESCROW_MASTER_COPY);
        assert(!this.isNormal(o1) || this.isVetoSignalling(this.getState()));
        assert(!this.isVetoSignalling(o1) || (this.isRageQuit(this.getState()) || this.isVetoSignallingDeactivation(this.getState())));
        assert(!this.isVetoCooldown(o1) || (isNormal(this.getState()) || isVetoSignalling(this.getState())));
    }

    function setConfigProvider(IDualGovernanceConfigProvider newConfigProvider) external {
        _checkCallerIsAdminExecutor();
        _setConfigProvider(newConfigProvider);

        /// @dev the minAssetsLockDuration is kept as a storage variable in the signalling Escrow instance
        /// to sync the new value with current signalling escrow, it's value must be manually updated
        _stateMachine.signallingEscrow.setMinAssetsLockDuration(
            newConfigProvider.getDualGovernanceConfig().minAssetsLockDuration
        );
    }

    function getConfigProvider() external view returns (IDualGovernanceConfigProvider) {
        return _configProvider;
    }

    function getVetoSignallingEscrow() external view returns (address) {
        return address(_stateMachine.signallingEscrow);
    }

    function getRageQuitEscrow() external view returns (address) {
        return address(_stateMachine.rageQuitEscrow);
    }

    function getCurrentState() external view returns (DGState currentState) {
        currentState = _stateMachine.getCurrentState();
    }

    function getCurrentStateContext() external view returns (DualGovernanceStateMachine.Context memory) {
        return _stateMachine.getCurrentContext();
    }

    function getDynamicDelayDuration() external view returns (Duration) {
        return _stateMachine.getDynamicDelayDuration(_configProvider.getDualGovernanceConfig());
    }

    // ---
    // Proposers & Executors Management
    // ---

    function registerProposer(address proposer, address executor) external {
        _checkCallerIsAdminExecutor();
        _proposers.register(proposer, executor);
    }

    function unregisterProposer(address proposer) external {
        _checkCallerIsAdminExecutor();
        _proposers.unregister(proposer);

        /// @dev after the removal of the proposer, check that admin executor still belongs to some proposer
        if (!_proposers.isExecutor(TIMELOCK.getAdminExecutor())) {
            revert UnownedAdminExecutor();
        }
    }

    function isProposer(address account) external view returns (bool) {
        return _proposers.isProposer(account);
    }

    function getProposer(address account) external view returns (Proposers.Proposer memory proposer) {
        proposer = _proposers.getProposer(account);
    }

    function getProposers() external view returns (Proposers.Proposer[] memory proposers) {
        proposers = _proposers.getAllProposers();
    }

    function isExecutor(address account) external view returns (bool) {
        return _proposers.isExecutor(account);
    }

    // ---
    // Tiebreaker Protection
    // ---

    function addTiebreakerSealableWithdrawalBlocker(address sealableWithdrawalBlocker) external {
        _checkCallerIsAdminExecutor();
        _tiebreaker.addSealableWithdrawalBlocker(sealableWithdrawalBlocker, MAX_SEALABLE_WITHDRAWAL_BLOCKERS_COUNT);
    }

    function removeTiebreakerSealableWithdrawalBlocker(address sealableWithdrawalBlocker) external {
        _checkCallerIsAdminExecutor();
        _tiebreaker.removeSealableWithdrawalBlocker(sealableWithdrawalBlocker);
    }

    function setTiebreakerCommittee(address tiebreakerCommittee) external {
        _checkCallerIsAdminExecutor();
        _tiebreaker.setTiebreakerCommittee(tiebreakerCommittee);
    }

    function setTiebreakerActivationTimeout(Duration tiebreakerActivationTimeout) external {
        _checkCallerIsAdminExecutor();
        _tiebreaker.setTiebreakerActivationTimeout(
            MIN_TIEBREAKER_ACTIVATION_TIMEOUT, tiebreakerActivationTimeout, MAX_TIEBREAKER_ACTIVATION_TIMEOUT
        );
    }

    function tiebreakerResumeSealable(address sealable) external {
        _tiebreaker.checkCallerIsTiebreakerCommittee();
        _tiebreaker.checkTie(_stateMachine.getCurrentState(), _stateMachine.getNormalOrVetoCooldownStateExitedAt());
        RESEAL_MANAGER.resume(sealable);
    }

    function tiebreakerScheduleProposal(uint256 proposalId) external {
        _tiebreaker.checkCallerIsTiebreakerCommittee();
        _tiebreaker.checkTie(_stateMachine.getCurrentState(), _stateMachine.getNormalOrVetoCooldownStateExitedAt());
        TIMELOCK.schedule(proposalId);
    }

    struct TiebreakerState {
        address tiebreakerCommittee;
        Duration tiebreakerActivationTimeout;
        address[] sealableWithdrawalBlockers;
    }

    function getTiebreakerState() external view returns (TiebreakerState memory tiebreakerState) {
        (
            tiebreakerState.tiebreakerCommittee,
            tiebreakerState.tiebreakerActivationTimeout,
            tiebreakerState.sealableWithdrawalBlockers
        ) = _tiebreaker.getTiebreakerInfo();
    }

    // ---
    // Reseal executor
    // ---

    function resealSealable(address sealable) external {
        if (msg.sender != _resealCommittee) {
            revert CallerIsNotResealCommittee(msg.sender);
        }
        if (_stateMachine.getCurrentState() == DGState.Normal) {
            revert ResealIsNotAllowedInNormalState();
        }
        RESEAL_MANAGER.reseal(sealable);
    }

    function setResealCommittee(address resealCommittee) external {
        _checkCallerIsAdminExecutor();
        _resealCommittee = resealCommittee;
    }

    // ---
    // Private methods
    // ---

    function _setConfigProvider(IDualGovernanceConfigProvider newConfigProvider) internal {
        if (address(newConfigProvider) == address(0)) {
            revert InvalidConfigProvider(newConfigProvider);
        }

        if (newConfigProvider == _configProvider) {
            return;
        }

        _configProvider = IDualGovernanceConfigProvider(newConfigProvider);
        emit ConfigProviderSet(newConfigProvider);
    }

    function _checkCallerIsAdminExecutor() internal view {
        if (TIMELOCK.getAdminExecutor() != msg.sender) {
            revert CallerIsNotAdminExecutor(msg.sender);
        }
    }
    using Proposers for Proposers.Context;
    using Proposers for Proposers.Proposer;
    using Tiebreaker for Tiebreaker.Context;
    using DualGovernanceStateMachine for DualGovernanceStateMachine.Context;
    using DualGovernanceConfig for DualGovernanceConfig.Context;

    // Needed because DualGovernanceStateMachine.State is not
    // referrable without redeclaring this here.
    enum DGHarnessState {
        Unset,
        Normal,
        VetoSignalling,
        VetoSignallingDeactivation,
        VetoCooldown,
        RageQuit
    }

    function getProposerIndexFromExecutor(address proposer) external view returns (uint32) {
        return IndexOneBased.unwrap(_proposers.executors[proposer].proposerIndex);
    }

    function getProposalInfoHarnessed(uint256 proposalId)
        external
        view
        returns (uint256 id, Status status, address executor, Timestamp submittedAt, Timestamp scheduledAt)
    {

        ITimelock.Proposal memory proposalDetails = getProposalHarnessed(proposalId);
        (id, status, executor, submittedAt, scheduledAt) = (
            proposalDetails.id,
            proposalDetails.status,
            proposalDetails.executor,
            proposalDetails.submittedAt,
            proposalDetails.scheduledAt
        );
    }

    function getProposalHarnessed(uint256 proposalId) public view returns (ITimelock.Proposal memory proposal) {
        ITimelock.Proposal memory defaultProposalDetails;
        try TIMELOCK.getProposal(proposalId) returns (ITimelock.Proposal memory proposal) {
            return proposal;
        } catch {
            return defaultProposalDetails;
        }
    }

    function getVetoSignallingActivatedAt() external view returns (Timestamp) {
        return _stateMachine.vetoSignallingActivatedAt;
    }

    function asDGHarnessState(DGState state) public returns (DGHarnessState) {
        uint256 state_underlying = uint256(state);
        return DGHarnessState(state_underlying);
    }

    function getState() external returns (DGHarnessState) {
        return asDGHarnessState(_stateMachine.state);
    }

    function getFirstSeal() external view returns (uint256) {
        return PercentD16.unwrap(_stateMachine.configProvider.getDualGovernanceConfig().firstSealRageQuitSupport);
    }

    
    function getSecondSeal() external returns (uint256) {
        //assert (!isVetoSignalling(this.getState()) && !isRageQuit(this.getState()) && !isVetoSignallingDeactivation(this.getState()));
        return PercentD16.unwrap(_stateMachine.configProvider.getDualGovernanceConfig().secondSealRageQuitSupport);
    }


    function getRageQuitSupportHarnessed() external view returns (PercentD16) {
        return _stateMachine.signallingEscrow.getRageQuitSupport();
    }

    

    function isVetoSignallingReactivationPassed() public view returns (bool) {
        return _stateMachine.configProvider.getDualGovernanceConfig().isVetoSignallingReactivationDurationPassed(
            Timestamps.max(_stateMachine.vetoSignallingReactivationTime, _stateMachine.vetoSignallingActivatedAt)
        );
    }

    function isVetoSignallingDeactivationPassed() public view returns (bool) {
        return _stateMachine.configProvider.getDualGovernanceConfig().isVetoSignallingDeactivationMaxDurationPassed(
            _stateMachine.enteredAt
        );
    }

    function isVetoSignallingDeactivationMaxDurationPassed() public view returns (bool) {
        return _stateMachine.configProvider.getDualGovernanceConfig().isVetoSignallingDeactivationMaxDurationPassed(
            _stateMachine.enteredAt
        );
    }

    function isVetoCooldownDurationPassed() public view returns (bool) {
        return
            _stateMachine.configProvider.getDualGovernanceConfig().isVetoCooldownDurationPassed(_stateMachine.enteredAt);
    }

    function isUnset(DGHarnessState state) public view returns (bool) {
        return state == DGHarnessState.Unset;
    }

    function isNormal(DGHarnessState state) public view returns (bool) {
        return state == DGHarnessState.Normal;
    }

    function isVetoSignalling(DGHarnessState state) public view returns (bool) {
        return state == DGHarnessState.VetoSignalling;
    }

    function isVetoSignallingDeactivation(DGHarnessState state) public view returns (bool) {
        return state == DGHarnessState.VetoSignallingDeactivation;
    }

    function isVetoCooldown(DGHarnessState state) public view returns (bool) {
        return state == DGHarnessState.VetoCooldown;
    }

    function isRageQuit(DGHarnessState state) public view returns (bool) {
        return state == DGHarnessState.RageQuit;
    }
}

// certora/harnesses/DualGovernanceHarness.sol

// This is to make a type available for a NONDET summary

// The following are for methods about checking if max durations have passed



