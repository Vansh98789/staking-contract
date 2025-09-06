// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract StakingContract is ReentrancyGuard {
    IERC20 public vcoin;
    uint256 public totalAmount;

    struct StakingInfo {
        uint256 amount;
        uint256 stakingTime;
    }

    mapping(address => StakingInfo) public stakes;

    event Staked(address indexed user, uint256 amount, uint256 time);
    event Unstaked(address indexed user, uint256 amount, uint256 reward, uint256 time);
    event RewardClaimed(address indexed user, uint256 reward, uint256 time);

    constructor(address _token) {
        vcoin = IERC20(_token);
    }


    function stake(uint256 _amount) external nonReentrant {
        require(_amount > 0, "Amount must be greater than zero");
        require(vcoin.transferFrom(msg.sender, address(this), _amount), "Stake transfer failed");

        stakes[msg.sender].amount += _amount;
        stakes[msg.sender].stakingTime = block.timestamp;

        totalAmount += _amount;

        emit Staked(msg.sender, _amount, block.timestamp);
    }

    function calculateReward(address user) public view returns (uint256) {
        StakingInfo memory info = stakes[user];
        if (info.amount == 0) return 0;

        uint256 time = block.timestamp - info.stakingTime;
        uint256 daysStaked = time / 1 days;

        uint256 rewardRate = 10; // 10%
        uint256 reward = (info.amount * rewardRate * daysStaked) / 100;

        return reward;
    }

    function claimReward() external nonReentrant {
        uint256 reward = calculateReward(msg.sender);
        require(reward > 0, "No rewards to claim");

        stakes[msg.sender].stakingTime = block.timestamp; 
        require(vcoin.transfer(msg.sender, reward), "Reward transfer failed");

        emit RewardClaimed(msg.sender, reward, block.timestamp);
    }

    function unStake() external nonReentrant {
        StakingInfo memory info = stakes[msg.sender];
        require(info.amount > 0, "Nothing staked");

        uint256 reward = calculateReward(msg.sender);
        uint256 unstakeAmount = info.amount;

        totalAmount -= unstakeAmount;

        stakes[msg.sender].amount = 0;
        stakes[msg.sender].stakingTime = 0;

        require(vcoin.transfer(msg.sender, unstakeAmount + reward), "Unstake transfer failed");

        emit Unstaked(msg.sender, unstakeAmount, reward, block.timestamp);
    }
}
