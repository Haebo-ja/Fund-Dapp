//SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Fund {
   address public owner;
  


  address[] public Funders;
  mapping(address => bool) public hasFunded;
  mapping(address => uint256) public addresstoAmountofEth;
 

  constructor(){
    owner = msg.sender;

  }

function getFundersLength() public view returns (uint256) {
    return Funders.length;
}

// address _funder, uint256 _amount
    function fund() public payable { 
        
      
        addresstoAmountofEth[msg.sender] += msg.value;
       
      if (!hasFunded[msg.sender]) {
        Funders.push(address(msg.sender));
        hasFunded[msg.sender] = true;

      }
       
     
        
       
    }


//  function checking() public view returns (uint256) {
//   return address(this).balance;

//  }

     function refund() public {
       uint256 amount =  addresstoAmountofEth[msg.sender];
       require(amount > 0, "No funds to refund");
       addresstoAmountofEth[msg.sender] = 0;

      (bool success,) = payable(msg.sender).call{value: amount}("");
      require(success,"Refund failed");


     }



    function withdraw() public onlyOwner {
      
      (bool success,) = payable(owner).call{value : address(this).balance}("");
      require(success, "Transfer Failed");

        
       for(uint256 i = 0; i <  Funders.length; i ++) {
         address funder =  Funders[i];
         addresstoAmountofEth[funder] = 0;
       }

           
        }



modifier onlyOwner() {
    require (owner == msg.sender);
    _;

 }  



}





