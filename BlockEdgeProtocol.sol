// SPDX-License-Identifier: BUSL-1.1

pragma solidity 0.8.28;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/utils/structs/EnumerableSet.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract BlockEdgeProtocol is
    ERC20Burnable,
    AccessControl,
    Pausable,
    ReentrancyGuard
{
    using EnumerableSet for EnumerableSet.AddressSet;
    using SafeERC20 for IERC20;

    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");

    error PoolTokenNotSupported(address token);
    error PoolTokenInsufficient();
    error InvalidTokenAddress();
    error InvalidRecipientAddress();
    error InsufficientBalance();

    mapping(address => bool) public supportedTokens;
    EnumerableSet.AddressSet private holdTokens;

    // Events
    event Deposit(address indexed user, address indexed token, uint256 amount);
    event Redeem(address indexed user, uint256 amount);
    event TokenAdded(address indexed token);
    event TokenRemoved(address indexed token);
    event EmergencyWithdraw(
        address indexed token,
        address indexed to,
        uint256 amount
    );
    event EmergencyWithdrawNative(address indexed to, uint256 amount);
    event EmergencyBurn(address indexed from, uint256 amount, string reason);

    modifier onlyAdmin() {
        require(
            hasRole(DEFAULT_ADMIN_ROLE, _msgSender()),
            "Caller is not an admin"
        );
        _;
    }

    constructor(
        string memory _name,
        string memory _symbol,
        address _admin
    ) ERC20(_name, _symbol) {
        require(_admin != address(0), "Admin cannot be zero address");

        _grantRole(DEFAULT_ADMIN_ROLE, _admin);
        _grantRole(PAUSER_ROLE, _admin);
        _grantRole(BURNER_ROLE, _admin);
    }

    /// @notice Allows users to deposit supported ERC20 tokens and receive pool tokens
    /// @param _token The address of the ERC20 token to deposit
    /// @param _amount The amount of tokens to deposit
    function deposit(IERC20 _token, uint256 _amount) external whenNotPaused {
        if (!supportedTokens[address(_token)]) {
            revert PoolTokenNotSupported(address(_token));
        }
        require(_amount > 0, "Amount must be greater than zero");

        _token.safeTransferFrom(_msgSender(), address(this), _amount);

        if (!holdTokens.contains(address(_token))) {
            holdTokens.add(address(_token));
        }

        _mint(_msgSender(), _amount);
        emit Deposit(_msgSender(), address(_token), _amount);
    }

    /// @notice Allows users to redeem pool tokens for underlying assets
    /// @param _amount The amount of pool tokens to redeem
    function redeem(uint256 _amount) external nonReentrant {
        require(_amount > 0, "Amount must be greater than zero");

        _burn(_msgSender(), _amount);
        _redeem(_amount);
        emit Redeem(_msgSender(), _amount);
    }

    /// @notice Internal function to handle redemption logic using iterative approach
    /// @param _amount The amount to redeem
    function _redeem(uint256 _amount) internal {
        uint256 remainingAmount = _amount;

        while (remainingAmount > 0 && holdTokens.length() > 0) {
            IERC20 currentToken = IERC20(holdTokens.at(0));
            uint256 balance = currentToken.balanceOf(address(this));

            // Skip tokens with zero balance
            if (balance == 0) {
                holdTokens.remove(address(currentToken));
                continue;
            }

            if (remainingAmount <= balance) {
                // Token has enough balance to fulfill remaining request
                currentToken.safeTransfer(_msgSender(), remainingAmount);

                // Remove token from holdTokens if completely depleted
                if (balance == remainingAmount) {
                    holdTokens.remove(address(currentToken));
                }
                remainingAmount = 0;
            } else {
                // Token doesn't have enough balance, take all and continue
                currentToken.safeTransfer(_msgSender(), balance);
                remainingAmount -= balance;
                holdTokens.remove(address(currentToken));
            }
        }

        // If we couldn't fulfill the full redemption request
        if (remainingAmount > 0) {
            revert PoolTokenInsufficient();
        }
    }

    /// @notice Adds a new token to the list of supported tokens
    /// @param token The address of the token to add
    function addSupportedToken(address token) external onlyAdmin {
        if (token == address(0)) {
            revert InvalidTokenAddress();
        }
        require(!supportedTokens[token], "Token already supported");

        supportedTokens[token] = true;
        emit TokenAdded(token);
    }

    /// @notice Removes a token from the list of supported tokens
    /// @param token The address of the token to remove
    function removeSupportedToken(address token) external onlyAdmin {
        if (token == address(0)) {
            revert InvalidTokenAddress();
        }
        require(supportedTokens[token], "Token not supported");

        supportedTokens[token] = false;

        // Clean up holdTokens if token has zero balance
        if (IERC20(token).balanceOf(address(this)) == 0) {
            holdTokens.remove(token);
        }

        emit TokenRemoved(token);
    }

    /// @notice Pauses the contract, preventing deposits
    function pause() external onlyRole(PAUSER_ROLE) {
        _pause();
    }

    /// @notice Unpauses the contract, allowing deposits again
    function unpause() external onlyRole(PAUSER_ROLE) {
        _unpause();
    }

    /// @notice Grants PAUSER_ROLE to an account
    /// @param account The address to grant the role to
    function grantPauser(address account) external onlyAdmin {
        require(account != address(0), "Invalid account address");
        _grantRole(PAUSER_ROLE, account);
    }

    /// @notice Revokes PAUSER_ROLE from an account
    /// @param account The address to revoke the role from
    function revokePauser(address account) external onlyAdmin {
        require(account != address(0), "Invalid account address");
        _revokeRole(PAUSER_ROLE, account);
    }

    /// @notice Grants BURNER_ROLE to an account
    /// @param account The address to grant the role to
    function grantBurner(address account) external onlyAdmin {
        require(account != address(0), "Invalid account address");
        _grantRole(BURNER_ROLE, account);
    }

    /// @notice Revokes BURNER_ROLE from an account
    /// @param account The address to revoke the role from
    function revokeBurner(address account) external onlyAdmin {
        require(account != address(0), "Invalid account address");
        _revokeRole(BURNER_ROLE, account);
    }

    /// @notice Returns the number of tokens currently held in the contract's pool
    /// @return The total number of unique tokens held
    function getHoldTokensCount() external view returns (uint256) {
        return holdTokens.length();
    }

    /// @notice Returns the address of a token at a specific index in the holdTokens set
    /// @param _index The index of the token to retrieve
    /// @return The address of the token
    function getHoldTokenAtIndex(
        uint256 _index
    ) external view returns (address) {
        require(_index < holdTokens.length(), "Index out of bounds");
        return holdTokens.at(_index);
    }

    /// @notice Checks if a specific token is currently held in the contract's pool
    /// @param _token The address of the token to check
    /// @return True if the token is held, false otherwise
    function isTokenHeld(address _token) external view returns (bool) {
        return holdTokens.contains(_token);
    }

    /// @notice Returns all tokens currently held in the pool
    /// @return An array of token addresses
    function getAllHeldTokens() external view returns (address[] memory) {
        uint256 length = holdTokens.length();
        address[] memory tokens = new address[](length);

        for (uint256 i = 0; i < length; i++) {
            tokens[i] = holdTokens.at(i);
        }

        return tokens;
    }

    /// @notice Returns the balance of a specific token held by the contract
    /// @param _token The address of the token to check
    /// @return The balance of the token
    function getTokenBalance(address _token) external view returns (uint256) {
        return IERC20(_token).balanceOf(address(this));
    }

    /// @notice Emergency function to remove a token from holdTokens if it has zero balance
    /// @param _token The address of the token to clean up
    function cleanupEmptyToken(address _token) external onlyAdmin {
        require(
            IERC20(_token).balanceOf(address(this)) == 0,
            "Token balance is not zero"
        );
        holdTokens.remove(_token);
    }

    /// @notice Emergency function to withdraw any ERC20 token (including unsupported ones)
    /// @param _token The address of the ERC20 token to withdraw
    /// @param _to The address of the recipient
    /// @param _amount The amount of tokens to withdraw
    function emergencyWithdrawErc20(
        IERC20 _token,
        address _to,
        uint256 _amount
    ) external onlyAdmin {
        if (address(_token) == address(0)) {
            revert InvalidTokenAddress();
        }
        if (_to == address(0)) {
            revert InvalidRecipientAddress();
        }
        require(_amount > 0, "Amount must be greater than zero");

        uint256 balance = _token.balanceOf(address(this));
        if (balance < _amount) {
            revert InsufficientBalance();
        }

        _token.safeTransfer(_to, _amount);

        // Remove token from holdTokens if it exists and is completely depleted
        if (
            holdTokens.contains(address(_token)) &&
            _token.balanceOf(address(this)) == 0
        ) {
            holdTokens.remove(address(_token));
        }

        emit EmergencyWithdraw(address(_token), _to, _amount);
    }

    /// @notice Emergency function to withdraw native tokens (ETH)
    /// @param _to The address of the recipient
    /// @param _amount The amount of native tokens to withdraw
    function emergencyWithdrawNative(
        address payable _to,
        uint256 _amount
    ) external onlyAdmin {
        if (_to == address(0)) {
            revert InvalidRecipientAddress();
        }
        require(_amount > 0, "Amount must be greater than zero");
        require(
            address(this).balance >= _amount,
            "Insufficient native balance"
        );

        (bool success, ) = _to.call{value: _amount}("");
        require(success, "Native token transfer failed");

        emit EmergencyWithdrawNative(_to, _amount);
    }

    /// @notice Emergency function to burn tokens from any address (for fraud/error cases)
    /// @param _from The address to burn tokens from
    /// @param _amount The amount of tokens to burn
    /// @param _reason The reason for emergency burn (for transparency)
    function emergencyBurn(
        address _from,
        uint256 _amount,
        string memory _reason
    ) external onlyRole(BURNER_ROLE) {
        require(_from != address(0), "Cannot burn from zero address");
        require(_amount > 0, "Amount must be greater than zero");
        require(bytes(_reason).length > 0, "Reason cannot be empty");
        require(balanceOf(_from) >= _amount, "Insufficient balance to burn");

        _burn(_from, _amount);
        emit EmergencyBurn(_from, _amount, _reason);
    }

    /// @notice Allows the contract to receive native tokens
    receive() external payable {}
}
