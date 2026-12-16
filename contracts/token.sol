// SPDX-License-Identifier: MIT
pragma solidity ^0.9.0;
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";


contract Proficoin is ERC20 {

Proficoin public token;

constructor(address tom, address ben, address tokenAddress) ERC20("Proficoin", "PROF") {
    _mint(msg.sender, 80000 * 10 ** decimals());
    _mint(tom, 10000 * 10 ** decimals());
    _mint(ben, 10000 * 10 ** decimals());
    token = Proficoin(tokenAddress);
    }

function decimals() public pure override returns (uint8) {
    return 12;
}

function transfer(address from, address to, uint amount ) public {
    _transfer(from,to,amount);
}

function mint (address to, uint amount) public {
    _mint(to, amount);

}

function burn (address to, uint amount) public {
    _burn(to, amount);

}


}