// // SPDX-License-Identifier: MIT
// pragma solidity ^0.8.0;

// import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import "@openzeppelin/contracts/access/Ownable.sol";

// contract WeightedStaking is Ownable {
//     IERC20 public stakingToken;
//     IERC20 public rewardToken;

//     struct StakeInfo {
//         uint256 amount;
//         uint256 weight;  // multiplier (e.g., 1 = 1x, 2 = 2x)
//     }

//     mapping(address => StakeInfo) public stakes;
//     uint256 public totalEffectiveStake;

//     constructor(address _stakingToken, address _rewardToken) Ownable(msg.sender) {
//         stakingToken = IERC20(_stakingToken);
//         rewardToken = IERC20(_rewardToken);
//     }

//     // Set user's weight (onlyOwner for manual control)
//     function setWeight(address user, uint256 weight) external onlyOwner {
//         StakeInfo storage stake = stakes[user];
//         // Adjust totalEffectiveStake if user already staked
//         if (stake.amount > 0) {
//             totalEffectiveStake -= stake.amount * stake.weight;
//             stake.weight = weight;
//             totalEffectiveStake += stake.amount * stake.weight;
//         } else {
//             stake.weight = weight;
//         }
//     }

//     // Stake tokens
//     function stake(uint256 amount) external {
//         require(amount > 0, "Amount must be > 0");
//         StakeInfo storage stake = stakes[msg.sender];

//         stakingToken.transferFrom(msg.sender, address(this), amount);

//         uint256 prevEffective = stake.amount * stake.weight;
//         stake.amount += amount;
//         totalEffectiveStake = totalEffectiveStake - prevEffective + (stake.amount * stake.weight);
//     }

//     // Example reward function: distribute a fixed amount proportionally
//     function claimReward(uint256 rewardPool) external {
//         StakeInfo storage stake = stakes[msg.sender];
//         require(stake.amount > 0, "No stake");

//         uint256 effectiveStake = stake.amount * stake.weight;
//         uint256 reward = (rewardPool * effectiveStake) / totalEffectiveStake;

//         rewardToken.transfer(msg.sender, reward);
//     }

//     // For demo: unstake (no lock)
//     function unstake() external {
//         StakeInfo storage stake = stakes[msg.sender];
//         require(stake.amount > 0, "Nothing to unstake");

//         uint256 amount = stake.amount;
//         totalEffectiveStake -= amount * stake.weight;
//         stake.amount = 0;

//         stakingToken.transfer(msg.sender, amount);
//     }
// }
