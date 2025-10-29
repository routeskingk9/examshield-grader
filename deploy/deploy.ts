// deploy/001_deploy_two_key_secret.ts
import { DeployFunction } from "hardhat-deploy/types";
import { HardhatRuntimeEnvironment } from "hardhat/types";

const func: DeployFunction = async (hre: HardhatRuntimeEnvironment) => {
  const { deployments, getNamedAccounts, network } = hre;
  const { deploy, log, read } = deployments;
  const { deployer } = await getNamedAccounts();

  log("----------------------------------------------------");
  log(`Network: ${network.name}`);
  log(`Deployer: ${deployer}`);

  const res = await deploy("FHEExamGrader", {
    from: deployer,
    // 👇 без contract/FQN
    args: [],
    log: true,
  });

  log(`✅ FHEExamGrader deployed at: ${res.address}`);

  try {
    const version: string = await read("FHEExamGrader", "version");
    log(`ℹ️ version(): ${version}`);
  } catch (e) {
    log(`(warn) version() read failed: ${(e as Error).message}`);
  }

  log("----------------------------------------------------");
};

export default func;
func.id = "deploy_FHEExamGrader";
func.tags = ["FHEExamGrader"];
