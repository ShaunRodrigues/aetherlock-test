// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract VulnerableVault {
    mapping(address => uint256) public balances;

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() public {
        uint256 bal = balances[msg.sender];
        require(bal > 0, "Insufficent balance");

        // VULNERABILITY: External call happens BEFORE state update
        (bool sent, ) = msg.sender.call{value: bal}(""); 
        require(sent, "Failed to send Ether");

        // This line is never reached if the attacker re-enters!
        balances[msg.sender] = 0;
        assert(balances[msg.sender] >= 0);
    }

    // Helper to check the vault's total ETH
    function getBalance() public view returns (uint256) {
    	assert(balances[msg.sender] >= 0);
        return address(this).balance;
    }
}
