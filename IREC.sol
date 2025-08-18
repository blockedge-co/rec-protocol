// SPDX-License-Identifier: MIT

pragma solidity 0.8.28;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "@openzeppelin/contracts/utils/Context.sol";

/**
 * @title IREC Token
 * @dev ERC20 token with additional features:
 * - Role-based access control (MINTER, BURNER, PAUSER, ADMIN)
 * - Account freezing capability
 * - Pausable transfers
 * - Burnable tokens with enhanced controls
 */
contract IREC is ERC20Burnable, AccessControl, Pausable {
    // Define MINTER_ROLE, BURNER_ROLE, and PAUSER_ROLE
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant BURNER_ROLE = keccak256("BURNER_ROLE");
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");

    // Mapping to store the freeze status of each address
    mapping(address => bool) private _frozenAccounts;

    // Custom events for role management
    event RoleGrantedCustom(
        bytes32 indexed role,
        address indexed account,
        address indexed sender
    );
    event RoleRevokedCustom(
        bytes32 indexed role,
        address indexed account,
        address indexed sender
    );

    // Events for tracking freeze/unfreeze status
    event AccountFrozen(address indexed account);
    event AccountUnfrozen(address indexed account);

    /**
     * @dev Modifier to check for zero address
     * @param account The address to check
     */
    modifier notZeroAddress(address account) {
        require(account != address(0), "IREC: zero address not allowed");
        _;
    }

    /**
     * @dev Constructor that sets up the token with initial roles
     * @param _name The name of the token
     * @param _symbol The symbol of the token
     * @param _admin The address that will receive all initial roles
     */
    constructor(
        string memory _name,
        string memory _symbol,
        address _admin
    ) ERC20(_name, _symbol) notZeroAddress(_admin) {
        // Grant DEFAULT_ADMIN_ROLE, MINTER_ROLE, BURNER_ROLE, and PAUSER_ROLE to the specified address
        _grantRole(DEFAULT_ADMIN_ROLE, _admin);
        _grantRole(MINTER_ROLE, _admin);
        _grantRole(BURNER_ROLE, _admin);
        _grantRole(PAUSER_ROLE, _admin);
        _grantRole(MINTER_ROLE, 0xa5a22d4d8Fc9395A5c7E075e8Fd9929d702F585D); // RECMinter CO2e chain
    }

    /**
     * @dev Mints tokens to a specified address
     * @param _to The address to mint tokens to
     * @param _value The amount of tokens to mint
     */
    function mint(
        address _to,
        uint256 _value
    ) external onlyRole(MINTER_ROLE) notZeroAddress(_to) {
        _mint(_to, _value);
    }

    /**
     * @dev Grants MINTER_ROLE to an account
     * @param account The address to grant the role to
     */
    function grantMinter(
        address account
    ) external onlyRole(DEFAULT_ADMIN_ROLE) notZeroAddress(account) {
        _grantRole(MINTER_ROLE, account);
        emit RoleGrantedCustom(MINTER_ROLE, account, msg.sender);
    }

    /**
     * @dev Revokes MINTER_ROLE from an account
     * @param account The address to revoke the role from
     */
    function revokeMinter(
        address account
    ) external onlyRole(DEFAULT_ADMIN_ROLE) notZeroAddress(account) {
        _revokeRole(MINTER_ROLE, account);
        emit RoleRevokedCustom(MINTER_ROLE, account, msg.sender);
    }

    /**
     * @dev Grants BURNER_ROLE to an account
     * @param account The address to grant the role to
     */
    function grantBurner(
        address account
    ) external onlyRole(DEFAULT_ADMIN_ROLE) notZeroAddress(account) {
        _grantRole(BURNER_ROLE, account);
        emit RoleGrantedCustom(BURNER_ROLE, account, msg.sender);
    }

    /**
     * @dev Revokes BURNER_ROLE from an account
     * @param account The address to revoke the role from
     */
    function revokeBurner(
        address account
    ) external onlyRole(DEFAULT_ADMIN_ROLE) notZeroAddress(account) {
        _revokeRole(BURNER_ROLE, account);
        emit RoleRevokedCustom(BURNER_ROLE, account, msg.sender);
    }

    /**
     * @dev Burns tokens from a specified address
     * @param account The address to burn tokens from
     * @param value The amount of tokens to burn
     *
     * Enhanced burnFrom that maintains ERC20 compatibility:
     * - BURNER_ROLE can burn from any account without allowance
     * - Other addresses must have sufficient allowance (standard ERC20 behavior)
     */
    function burnFrom(
        address account,
        uint256 value
    ) public virtual override notZeroAddress(account) {
        if (!hasRole(BURNER_ROLE, msg.sender)) {
            // Use standard ERC20 allowance mechanism for non-burners
            uint256 currentAllowance = allowance(account, msg.sender);
            require(currentAllowance >= value, "ERC20: insufficient allowance");
            _approve(account, msg.sender, currentAllowance - value);
        }
        // Burn the tokens
        _burn(account, value);
    }

    /**
     * @dev Freezes token transfers for a specified address
     * @param account The address to freeze
     */
    function freezeAccount(
        address account
    ) external onlyRole(DEFAULT_ADMIN_ROLE) notZeroAddress(account) {
        require(!_frozenAccounts[account], "IREC: account is already frozen");
        _frozenAccounts[account] = true;
        emit AccountFrozen(account);
    }

    /**
     * @dev Unfreezes token transfers for a specified address
     * @param account The address to unfreeze
     */
    function unfreezeAccount(
        address account
    ) external onlyRole(DEFAULT_ADMIN_ROLE) notZeroAddress(account) {
        require(_frozenAccounts[account], "IREC: account is not frozen");
        _frozenAccounts[account] = false;
        emit AccountUnfrozen(account);
    }

    /**
     * @dev Checks if an account is frozen
     * @param account The address to check
     * @return bool True if the account is frozen, false otherwise
     */
    function isFrozen(address account) external view returns (bool) {
        return _frozenAccounts[account];
    }

    /**
     * @dev Grants PAUSER_ROLE to an account
     * @param account The address to grant the role to
     */
    function grantPauser(
        address account
    ) external onlyRole(DEFAULT_ADMIN_ROLE) notZeroAddress(account) {
        _grantRole(PAUSER_ROLE, account);
        emit RoleGrantedCustom(PAUSER_ROLE, account, msg.sender);
    }

    /**
     * @dev Revokes PAUSER_ROLE from an account
     * @param account The address to revoke the role from
     */
    function revokePauser(
        address account
    ) external onlyRole(DEFAULT_ADMIN_ROLE) notZeroAddress(account) {
        _revokeRole(PAUSER_ROLE, account);
        emit RoleRevokedCustom(PAUSER_ROLE, account, msg.sender);
    }

    /**
     * @dev Pauses all token transfers
     * Only addresses with PAUSER_ROLE can call this function
     */
    function pause() external onlyRole(PAUSER_ROLE) {
        _pause();
    }

    /**
     * @dev Unpauses all token transfers
     * Only addresses with PAUSER_ROLE can call this function
     */
    function unpause() external onlyRole(PAUSER_ROLE) {
        _unpause();
    }

    /**
     * @dev Override the _update function to check freeze and pause status before transfer
     * @param from The address tokens are transferred from
     * @param to The address tokens are transferred to
     * @param amount The amount of tokens to transfer
     */
    function _update(
        address from,
        address to,
        uint256 amount
    ) internal virtual override {
        // Check if the contract is paused
        require(!paused(), "ERC20Pausable: token transfer when paused");

        // Check if the 'from' address is frozen (skip for minting)
        if (from != address(0)) {
            require(
                !_frozenAccounts[from],
                "IREC: transfer from frozen account"
            );
        }

        // Check if the 'to' address is frozen (skip for burning)
        if (to != address(0)) {
            require(!_frozenAccounts[to], "IREC: transfer to frozen account");
        }

        super._update(from, to, amount);
    }
}
