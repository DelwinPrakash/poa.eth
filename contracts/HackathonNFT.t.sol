// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import "forge-std/Test.sol";
import "./HackathonNFT.sol";

contract HackathonNFTTest is Test {
    HackathonNFT public hackathonNFT;
    address public owner = address(0x1);
    address public user1 = address(0x2);
    address public user2 = address(0x3);
    string public secretCode = "HACKATHON2025";
    string public tokenURI = "ipfs://QmTestURI";

    function setUp() public {
        // Set up the test environment
        vm.startPrank(owner);
        hackathonNFT = new HackathonNFT();
        vm.stopPrank();
    }

    function testDeployment() public view {
        // Test that the contract is deployed with correct name and symbol
        assertEq(hackathonNFT.name(), "Hackathon NFT");
        assertEq(hackathonNFT.symbol(), "HACK");
        assertEq(hackathonNFT.owner(), owner);
        assertEq(hackathonNFT.getCount(), 0);
    }

    function testSetClaimCodeByOwner() public {
        // Test that owner can set claim code
        vm.startPrank(owner);
        hackathonNFT.setClaimCode(secretCode);
        
        bytes32 expectedHash = keccak256(abi.encodePacked(secretCode));
        assertEq(hackathonNFT.claimCodeHash(), expectedHash);
        vm.stopPrank();
    }

    function testSetClaimCodeByNonOwner() public {
        // Test that non-owner cannot set claim code
        vm.startPrank(user1);
        vm.expectRevert("Ownable: caller is not the owner");
        hackathonNFT.setClaimCode(secretCode);
        vm.stopPrank();
    }

    function testClaimWithValidCode() public {
        // Set up claim code
        vm.startPrank(owner);
        hackathonNFT.setClaimCode(secretCode);
        vm.stopPrank();

        // Test claiming with valid code
        vm.startPrank(user1);
        
        // Expect NFTMinted event
        vm.expectEmit(true, true, true, true);
        // emit NFTMinted(user1, 1, tokenURI);
        
        hackathonNFT.claimWithCode(secretCode, tokenURI);
        
        // Verify NFT was minted correctly
        assertEq(hackathonNFT.balanceOf(user1), 1);
        assertEq(hackathonNFT.ownerOf(1), user1);
        assertEq(hackathonNFT.tokenURI(1), tokenURI);
        assertTrue(hackathonNFT.hasClaimed(user1));
        assertEq(hackathonNFT.getCount(), 1);
        vm.stopPrank();
    }

    function testClaimWithoutCodeSet() public {
        // Test claiming when no code is set
        vm.startPrank(user1);
        vm.expectRevert("No claim code set");
        hackathonNFT.claimWithCode(secretCode, tokenURI);
        vm.stopPrank();
    }

    function testClaimWithInvalidCode() public {
        // Set up claim code
        vm.startPrank(owner);
        hackathonNFT.setClaimCode(secretCode);
        vm.stopPrank();

        // Test claiming with invalid code
        vm.startPrank(user1);
        vm.expectRevert("Invalid claim code!");
        hackathonNFT.claimWithCode("wrongcode", tokenURI);
        vm.stopPrank();
    }

    function testDoubleClaim() public {
        // Set up claim code
        vm.startPrank(owner);
        hackathonNFT.setClaimCode(secretCode);
        vm.stopPrank();

        // Claim once
        vm.startPrank(user1);
        hackathonNFT.claimWithCode(secretCode, tokenURI);
        vm.stopPrank();

        // Try to claim again
        vm.startPrank(user1);
        vm.expectRevert("Already claimed!");
        hackathonNFT.claimWithCode(secretCode, tokenURI);
        vm.stopPrank();
    }

    function testMultipleClaims() public {
        // Set up claim code
        vm.startPrank(owner);
        hackathonNFT.setClaimCode(secretCode);
        vm.stopPrank();

        // First user claims
        vm.startPrank(user1);
        hackathonNFT.claimWithCode(secretCode, tokenURI);
        vm.stopPrank();

        // Second user claims
        vm.startPrank(user2);
        hackathonNFT.claimWithCode(secretCode, "ipfs://QmAnotherURI");
        vm.stopPrank();

        // Verify both NFTs were minted correctly
        assertEq(hackathonNFT.getCount(), 2);
        assertEq(hackathonNFT.ownerOf(1), user1);
        assertEq(hackathonNFT.ownerOf(2), user2);
        assertTrue(hackathonNFT.hasClaimed(user1));
        assertTrue(hackathonNFT.hasClaimed(user2));
    }

    function testIncrementTokenID() public {
        // Test the incrementTokenID function
        assertEq(hackathonNFT.incrementTokenID(), 1);
        assertEq(hackathonNFT.getCount(), 1);
        assertEq(hackathonNFT.incrementTokenID(), 2);
        assertEq(hackathonNFT.getCount(), 2);
    }

    function testCounterIntegration() public {
        // Test that the counter integration works correctly
        vm.startPrank(owner);
        hackathonNFT.setClaimCode(secretCode);
        vm.stopPrank();

        vm.startPrank(user1);
        hackathonNFT.claimWithCode(secretCode, tokenURI);
        vm.stopPrank();

        // Verify counter was incremented
        assertEq(hackathonNFT.getCount(), 1);
    }
}