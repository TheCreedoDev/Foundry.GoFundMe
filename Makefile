-include .env

build:; forge build

deploy-sepolia:
	forge script script/FundMe.s.sol:FundMeDeploy --rpc-url $(SEPOLIA_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvv