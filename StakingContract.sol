// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

interface IOrcaSol {
    function mint(address to, uint256 amount) external;
}

contract StakingContract is Ownable {
    IERC20 public stakingToken;
    IOrcaSol public rewardToken;

    uint256 public rewardRatePerDay = 1; // 1% daily
    uint256 constant SECONDS_IN_DAY = 86400;

    struct StakeRecord {
        uint256 amount;
        uint256 timestamp; // when staked or last reward claimed for this record
    }

    // User address => list of stakes
    mapping(address => StakeRecord[]) public stakes;

    event Staked(address indexed user, uint256 amount);
    event Unstaked(address indexed user, uint256 amount);
    event RewardClaimed(address indexed user, uint256 reward);

    constructor(address _stakingToken, address _rewardToken) Ownable(msg.sender) {
        stakingToken = IERC20(_stakingToken);
        rewardToken = IOrcaSol(_rewardToken);
    }

    function setRewardRate(uint256 _newRate) external onlyOwner {
        rewardRatePerDay = _newRate;
    }

    function stake(uint256 amount) external {
        require(amount > 0, "Amount must be > 0");

        stakingToken.transferFrom(msg.sender, address(this), amount);

        // Add a new stake record with current timestamp
        stakes[msg.sender].push(StakeRecord({
            amount: amount,
            timestamp: block.timestamp
        }));

        emit Staked(msg.sender, amount);
    }

    function unstake(uint256 amount) external {
        require(amount > 0, "Amount must be > 0");

        uint256 totalStaked = getTotalStaked(msg.sender);
        require(totalStaked >= amount, "Not enough staked");

        // Claim rewards before unstaking
        _claimReward(msg.sender);

        uint256 remaining = amount;
        StakeRecord[] storage userStakes = stakes[msg.sender];

        // Remove tokens from oldest stakes first (FIFO)
        uint256 i = 0;
        while (remaining > 0 && i < userStakes.length) {
            StakeRecord storage record = userStakes[i];

            if (record.amount <= remaining) {
                // Remove entire stake record
                remaining -= record.amount;
                record.amount = 0;
            } else {
                // Partial removal
                record.amount -= remaining;
                remaining = 0;
            }
            i++;
        }

        // Clean up zero-amount stakes to save gas in future
        _cleanupZeroAmountStakes(msg.sender);

        stakingToken.transfer(msg.sender, amount);
        emit Unstaked(msg.sender, amount);
    }

    function claimReward() external {
        _claimReward(msg.sender);
    }

    function _claimReward(address user) internal {
        StakeRecord[] storage userStakes = stakes[user];
        require(userStakes.length > 0, "No stakes");

        uint256 totalReward = 0;

        for (uint256 i = 0; i < userStakes.length; i++) {
            StakeRecord storage record = userStakes[i];

            if (record.amount == 0) continue; // skip empty stakes

            uint256 stakingDuration = block.timestamp - record.timestamp;
            uint256 daysStaked = stakingDuration / SECONDS_IN_DAY;

            if (daysStaked > 0) {
                uint256 reward = (record.amount * rewardRatePerDay * daysStaked) / 100;
                totalReward += reward;

                // Reset timestamp to now so rewards are not double counted
                record.timestamp = block.timestamp;
            }
        }

        require(totalReward > 0, "No rewards available");

        rewardToken.mint(user, totalReward);
        emit RewardClaimed(user, totalReward);
    }

    // View function to get total staked by user
    function getTotalStaked(address user) public view returns (uint256) {
        StakeRecord[] storage userStakes = stakes[user];
        uint256 total = 0;
        for (uint256 i = 0; i < userStakes.length; i++) {
            total += userStakes[i].amount;
        }
        return total;
    }

    // Internal cleanup function to remove zero-amount stakes from array
    function _cleanupZeroAmountStakes(address user) internal {
        StakeRecord[] storage userStakes = stakes[user];
        uint256 length = userStakes.length;

        uint256 writeIndex = 0;
        for (uint256 readIndex = 0; readIndex < length; readIndex++) {
            if (userStakes[readIndex].amount > 0) {
                if (writeIndex != readIndex) {
                    userStakes[writeIndex] = userStakes[readIndex];
                }
                writeIndex++;
            }
        }
        // Delete extra elements from the end
        while (userStakes.length > writeIndex) {
            userStakes.pop();
        }
    }
}
