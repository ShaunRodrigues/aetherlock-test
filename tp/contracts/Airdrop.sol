pragma solidity ^0.8.0;

contract AirDrop {
    
  constructor() public payable {}

  
  function sendEth(address payable[] memory addresses) public payable returns (bool) {
      for (uint i = 0; i < addresses.length; i++) {
          addresses[i].send(1);
      }
      for (uint i = 0; i < addresses.length; i++) {
          assert(addresses[i]!=address(0));
      }
  }
}
