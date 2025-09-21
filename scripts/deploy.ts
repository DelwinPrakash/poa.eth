import { network } from "hardhat";

async function main() {
  const { ethers } = await network.connect({
    network: "sepolia",
    chainType: "l1",
  })

  const [deployer] = await ethers.getSigners();
  console.log("Deploying from:", deployer.address);

  const HackathonNFT = await ethers.getContractFactory("HackathonNFT");
  const hackathonNFT = await HackathonNFT.deploy();
  await hackathonNFT.waitForDeployment();

  console.log("HackathonNFT deployed to:", await hackathonNFT.getAddress());

  const claimCode = "HACKATHON2025";
  const tx = await hackathonNFT.setClaimCode(claimCode);
  await tx.wait();
  console.log("Claim code set successfully");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});