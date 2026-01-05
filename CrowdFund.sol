// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "./PriceConverter.sol";

error Required100UsdOrMore();
error NotOwner();
error WithdrwalFailed();

contract CrowdFund{
    using PriceConverter for uint256;
    // minimum of 10USD is required
    uint256 public constant MIN_USD = 90e18;

    // List and store the funders
    address[] public funders;

    //owner address
    address public immutable i_owner;

    //map the funders to the amount they fund us
    mapping (address funder => uint256 amount) public addressToAmount;

    //set the owner
    constructor() { i_owner = msg.sender;}

    // this function should allow users to send funds to our contract
    function sendFunds() public payable {
        if (msg.value.getConversionRate() < MIN_USD){revert Required100UsdOrMore();}
        addressToAmount[msg.sender] += msg.value;
        funders.push(msg.sender);

    }

    function withdrawFunds() public onlyOwner {
        //we can transfar -  payable(msg.sender).transfar(address(this).balance);
        //we can send - bool isSucess = payable(msg.sender).send(address(this).balance);
        //most apropriate way to withdraw is using call function

        (bool isSuccess,) = payable(msg.sender).call{value: address(this).balance}("");
        if(isSuccess ==  false){revert WithdrwalFailed();}

    }

    //modifier to check if the sender is owner.
    modifier  onlyOwner(){
        if (msg.sender != i_owner){revert NotOwner();}
        _;
    }

    receive() external payable {sendFunds();}

    fallback() external payable {sendFunds();}

}