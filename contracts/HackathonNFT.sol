// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./utils/Counter.sol";

contract HackathonNFT is ERC721URIStorage, Ownable{
    Counter public counter;

    function getCount() public view returns (uint64){
        return counter.count();
    }

    function incrementTokenID() public returns (uint64){
        return counter.incrementCount();
    }

    mapping(address => bool) public hasClaimed;
    bytes32 public claimCodeHash;

    event NFTMinted(address indexed to, uint64 counter, string tokenURI);

    constructor() ERC721("Hackathon NFT", "HACK") Ownable(msg.sender){
        counter = new Counter();
    }

    function setClaimCode(string memory code) external onlyOwner {
        claimCodeHash = keccak256(abi.encodePacked(code));
    }

    function claimWithCode(string calldata code, string calldata tokenURI) external {
        require(!hasClaimed[msg.sender], "Already claimed!");
        require(claimCodeHash != bytes32(0), "No claim code set");
        require(keccak256(abi.encodePacked(code)) == claimCodeHash, "Invalid claim code!");
        _mintNFT(msg.sender, tokenURI);
    }

    function _mintNFT(address to, string memory tokenURI) internal{
        incrementTokenID();
        uint64 tokenId = getCount();
        _safeMint(to, tokenId);
        _setTokenURI(tokenId, tokenURI);
        hasClaimed[to] = true;
        emit NFTMinted(to, tokenId, tokenURI);
    }
}