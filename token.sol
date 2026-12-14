pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";


contract token {

constructor(address _owner) ERC20 (address _owner){}

constructor(address tom, addrees ben){
    _mint(mgs.sender, 80000 * 10 ** 12);
    _mint(tom, 10000 * 10 **  12);
    _mint(ben, 10000 * 10 **  12);

} 

function transfer(address from, address to, uint amont) public {
    _transfer(from,to,amont); 
}





}


