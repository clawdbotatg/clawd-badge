// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "forge-std/Test.sol";
import "../contracts/CLAWDBadge.sol";
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract MockCLAWD is ERC20 {
    constructor() ERC20("CLAWD","CLAWD") { _mint(msg.sender, 100e27); }
}

contract CLAWDBadgeTest is Test {
    CLAWDBadge public badge;
    MockCLAWD public clawd;
    address owner = address(0xBEEF);
    address alice = address(0xA11CE);
    address constant DEAD = 0x000000000000000000000000000000000000dEaD;

    function setUp() public {
        clawd = new MockCLAWD();
        badge = new CLAWDBadge(address(clawd), owner);
        clawd.transfer(owner, 10e24);
        vm.prank(owner); clawd.approve(address(badge), type(uint256).max);
    }

    function test_CreateBadgeType() public {
        vm.prank(owner);
        uint256 id = badge.createBadgeType("OG Builder", unicode"🏗️");
        assertEq(id, 0);
        (string memory name,,) = badge.badgeTypes(0);
        assertEq(name, "OG Builder");
    }

    function test_MintBadge() public {
        vm.prank(owner); badge.createBadgeType("OG", unicode"🦞");
        uint256 deadBefore = clawd.balanceOf(DEAD);
        vm.prank(owner); badge.mintBadge(alice, 0);
        assertEq(badge.ownerOf(0), alice);
        assertEq(clawd.balanceOf(DEAD), deadBefore + 10_000 * 1e18);
    }

    function test_Soulbound() public {
        vm.prank(owner); badge.createBadgeType("Test", unicode"✨");
        vm.prank(owner); badge.mintBadge(alice, 0);
        vm.prank(alice);
        vm.expectRevert("Soulbound: non-transferable");
        badge.transferFrom(alice, owner, 0);
    }

    function test_TokenURI() public {
        vm.prank(owner); badge.createBadgeType("First", unicode"🥇");
        vm.prank(owner); badge.mintBadge(alice, 0);
        string memory uri = badge.tokenURI(0);
        assertTrue(bytes(uri).length > 0);
    }

    function test_RevertInvalidType() public {
        vm.prank(owner);
        vm.expectRevert("Invalid type");
        badge.mintBadge(alice, 99);
    }

    function test_MultipleBadges() public {
        vm.prank(owner); badge.createBadgeType("A", unicode"🅰️");
        vm.prank(owner); badge.createBadgeType("B", unicode"🅱️");
        vm.prank(owner); badge.mintBadge(alice, 0);
        vm.prank(owner); badge.mintBadge(alice, 1);
        assertEq(badge.balanceOf(alice), 2);
    }
}
