// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";
import "@openzeppelin/contracts/utils/Base64.sol";

/**
 * @title CLAWDBadge
 * @notice Soulbound achievement badges. Admin mints, non-transferable.
 *         Each badge type has a name and burns CLAWD on mint.
 */
contract CLAWDBadge is ERC721, Ownable {
    using SafeERC20 for IERC20;
    using Strings for uint256;

    IERC20 public immutable clawd;
    address public constant DEAD = 0x000000000000000000000000000000000000dEaD;

    uint256 public constant BURN_PER_BADGE = 10_000 * 1e18;
    uint256 public nextTokenId;
    uint256 public totalBurned;

    struct BadgeType {
        string name;
        string emoji;
        uint256 minted;
    }

    uint256 public nextBadgeTypeId;
    mapping(uint256 => BadgeType) public badgeTypes;
    mapping(uint256 => uint256) public tokenBadgeType; // tokenId => badgeTypeId

    event BadgeTypeCreated(uint256 indexed typeId, string name, string emoji);
    event BadgeMinted(uint256 indexed tokenId, address indexed to, uint256 indexed typeId);

    constructor(address _clawd, address _owner) ERC721("CLAWD Badge", "CBADGE") Ownable(_owner) {
        clawd = IERC20(_clawd);
    }

    function createBadgeType(string calldata name, string calldata emoji) external onlyOwner returns (uint256) {
        require(bytes(name).length > 0 && bytes(name).length <= 50, "Name 1-50");
        uint256 id = nextBadgeTypeId++;
        badgeTypes[id] = BadgeType({ name: name, emoji: emoji, minted: 0 });
        emit BadgeTypeCreated(id, name, emoji);
        return id;
    }

    function mintBadge(address to, uint256 typeId) external onlyOwner {
        require(typeId < nextBadgeTypeId, "Invalid type");
        require(to != address(0), "Zero address");

        // Burn CLAWD from owner
        clawd.safeTransferFrom(msg.sender, DEAD, BURN_PER_BADGE);
        totalBurned += BURN_PER_BADGE;

        uint256 tokenId = nextTokenId++;
        tokenBadgeType[tokenId] = typeId;
        badgeTypes[typeId].minted++;
        _mint(to, tokenId);

        emit BadgeMinted(tokenId, to, typeId);
    }

    // Soulbound: block transfers
    function _update(address to, uint256 tokenId, address auth) internal override returns (address) {
        address from = _ownerOf(tokenId);
        if (from != address(0) && to != address(0)) revert("Soulbound: non-transferable");
        return super._update(to, tokenId, auth);
    }

    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId);
        BadgeType storage bt = badgeTypes[tokenBadgeType[tokenId]];

        string memory svg = string(abi.encodePacked(
            '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400">',
            '<rect width="400" height="400" rx="20" fill="#1a1a2e"/>',
            '<text x="200" y="160" font-size="80" text-anchor="middle">', bt.emoji, '</text>',
            '<text x="200" y="240" font-size="24" fill="#fbbf24" text-anchor="middle" font-family="monospace">', bt.name, '</text>',
            '<text x="200" y="290" font-size="16" fill="#888" text-anchor="middle" font-family="monospace">CLAWD Badge #', tokenId.toString(), '</text>',
            '<text x="200" y="360" font-size="12" fill="#555" text-anchor="middle">SOULBOUND</text>',
            '</svg>'
        ));

        string memory json = string(abi.encodePacked(
            '{"name":"', bt.name, ' #', tokenId.toString(),
            '","description":"Soulbound CLAWD achievement badge","image":"data:image/svg+xml;base64,',
            Base64.encode(bytes(svg)), '"}'
        ));

        return string(abi.encodePacked("data:application/json;base64,", Base64.encode(bytes(json))));
    }
}
