import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("HackathonNFTModule", (m) => {
  const hackathonNFT = m.contract("HackathonNFT");

  m.call(hackathonNFT, "setClaimCode", ["HACKATHON2025"]);

  return { hackathonNFT };
});