// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;
import "./DeployHelpers.s.sol";
import "../contracts/CLAWDBadge.sol";

contract DeployCLAWDBadge is ScaffoldETHDeploy {
    function run() external ScaffoldEthDeployerRunner {
        CLAWDBadge b = new CLAWDBadge(
            0x9f86dB9fc6f7c9408e8Fda3Ff8ce4e78ac7a6b07,
            0x11ce532845cE0eAcdA41f72FDc1C88c335981442
        );
        console.logString(string.concat("CLAWDBadge deployed at: ", vm.toString(address(b))));
    }
}
