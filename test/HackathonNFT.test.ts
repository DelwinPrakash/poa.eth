const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("HackathonNFT", function () {
  let HackathonNFT: any;
  let hackathonNFT: any;
  let owner: any;
  let addr1: any;
  let addr2: any;
  const secretCode = "HACKATHON2025";
  const tokenURI = "ipfs://QmTestURI";

  beforeEach(async function () {
    [owner, addr1, addr2] = await ethers.getSigners();

    HackathonNFT = await ethers.getContractFactory("HackathonNFT");
    hackathonNFT = await HackathonNFT.deploy();
  });

  describe("Deployment", function () {
    it("Should set the right name and symbol", async function () {
      expect(await hackathonNFT.name()).to.equal("Hackathon NFT");
      expect(await hackathonNFT.symbol()).to.equal("HACK");
    });

    it("Should set the owner correctly", async function () {
      expect(await hackathonNFT.owner()).to.equal(owner.address);
    });

    it("Counter should start at 0", async function () {
      expect(await hackathonNFT.getCount()).to.equal(0);
    });
  });

  describe("setClaimCode", function () {
    it("Should allow owner to set claim code hash", async function () {
      await hackathonNFT.setClaimCode(secretCode);
      const hash = ethers.keccak256(ethers.toUtf8Bytes(secretCode));
      expect(await hackathonNFT.claimCodeHash()).to.equal(hash);
    });

    it("Should revert if non-owner tries to set claim code", async function () {
      await expect(
        hackathonNFT.connect(addr1).setClaimCode(secretCode)
      ).to.be.revertedWith("Ownable: caller is not the owner");
    });
  });

  describe("claimWithCode", function () {
    beforeEach(async function () {
      await hackathonNFT.setClaimCode(secretCode);
    });

    it("Should revert if no claim code is set", async function () {
      const newNFT = await HackathonNFT.deploy();
      await expect(
        newNFT.connect(addr1).claimWithCode(secretCode, tokenURI)
      ).to.be.revertedWith("No claim code set");
    });

    it("Should revert if invalid code is provided", async function () {
      await expect(
        hackathonNFT.connect(addr1).claimWithCode("wrongcode", tokenURI)
      ).to.be.revertedWith("Invalid claim code!");
    });

    it("Should revert if address has already claimed", async function () {
      await hackathonNFT.connect(addr1).claimWithCode(secretCode, tokenURI);
      await expect(
        hackathonNFT.connect(addr1).claimWithCode(secretCode, tokenURI)
      ).to.be.revertedWith("Already claimed!");
    });

    it("Should mint NFT correctly with valid code", async function () {
      await expect(hackathonNFT.connect(addr1).claimWithCode(secretCode, tokenURI))
        .to.emit(hackathonNFT, "NFTMinted")
        .withArgs(addr1.address, 1, tokenURI);

      expect(await hackathonNFT.balanceOf(addr1.address)).to.equal(1);
      expect(await hackathonNFT.ownerOf(1)).to.equal(addr1.address);
      expect(await hackathonNFT.tokenURI(1)).to.equal(tokenURI);
      expect(await hackathonNFT.hasClaimed(addr1.address)).to.equal(true);
      expect(await hackathonNFT.getCount()).to.equal(1);
    });

    it("Should increment token ID correctly for multiple claims", async function () {
      await hackathonNFT.connect(addr1).claimWithCode(secretCode, tokenURI);
      await hackathonNFT.connect(addr2).claimWithCode(secretCode, tokenURI);

      expect(await hackathonNFT.getCount()).to.equal(2);
      expect(await hackathonNFT.ownerOf(2)).to.equal(addr2.address);
    });
  });

  describe("Counter Integration", function () {
    it("incrementTokenID should increment and return count", async function () {
      expect(await hackathonNFT.incrementTokenID()).to.equal(1);
      expect(await hackathonNFT.getCount()).to.equal(1);
      expect(await hackathonNFT.incrementTokenID()).to.equal(2);
      expect(await hackathonNFT.getCount()).to.equal(2);
    });
  });
});