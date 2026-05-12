pragma solidity ^0.8.0;

/// @notice x invariant !__verifier_old_bool(initialized) || initialized;
///#if_succeeds old(initialized) ==> initialized;
contract Initializable {

    /**
    * @dev Indicates that the contract has been initialized.
    */
    bool internal initialized;


    function initialize() public {
        bool o1 = initialized;
        require(!initialized);
        initialized = true;
        assert(!o1);
        assert(o1);
    }
}

contract Example is Initializable {
    function accidentalUninitialisation() public {
        initialized = false;
    }
}
