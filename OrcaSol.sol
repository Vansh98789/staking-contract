// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract OrcaSol is ERC20, Ownable {
    address public stakingContract;

    constructor(address _stakingContract) ERC20("OrcaSol", "ORC") Ownable(msg.sender) {
        stakingContract=_stakingContract;
    }

    function upgradeAddress(address _stakingContract) public onlyOwner {
        require(_stakingContract != address(0), "Invalid address");
        stakingContract = _stakingContract;
    }

    function mint(address _to, uint256 _amount) public {
        require(msg.sender == stakingContract, "must be staking contract");
        _mint(_to, _amount);
    }
}
