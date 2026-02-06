//SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;
import "./DeployHelpers.s.sol";
import { DeployCLAWDBadge } from "./DeployCLAWDBadge.s.sol";
contract DeployScript is ScaffoldETHDeploy {
  function run() external { DeployCLAWDBadge d = new DeployCLAWDBadge(); d.run(); }
}
