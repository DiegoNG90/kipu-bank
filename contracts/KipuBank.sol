// SPDX-License-Identifier: MIT
pragma solidity > 0.7.0 < 0.9.0;

/*
    @title KipuBank smart contract.
    @author DiegoNG90. Contact through Github https://github.com/DiegoNG90
    @notice This is a smart contract that let's you deposit and withdrawl ether from your account. 
    There is a limit of withdrawal per transaction and a global limit for deposits (bankcap).
    The main unit is wei. 
    @custom::security This is a hands-on/practical work. It's not intended to be deployed in production.
*/

contract KipuBank {
    /// @notice accounts variable is a map that saves each kipubank user deposit to his/her address.
    mapping (address => uint256) public accounts;
    /*
        @notice maximumWithdrawalPerTransaction immutable variable sets a fixed amount of 6500000000000000000 wei per transaction 
        @dev It is public so Kipubank users can see the maximum withdrawal per transaction in case the transaction reverts and want to know the limit per transaction.
    */
    uint256 public immutable maximumWithdrawalPerTransaction = 650000000000000000 wei;  
    /// @notice bankCap variable sets during deployment time a eligible amount of global deposit (bankcap) 
    uint256 public immutable bankCap;
    /*
        @notice totalDepositsFunds variable keeps track of the current amount of global deposit (bankcap) 
        @dev It is public so Kipubank users can see the maximum permited (bankCap) and the current totalDepositosFunds so be able to calculate how much money can deposit.
    */
    uint256 public totalDepositsFunds;
    /// @notice totalDepositOperations variable is a uint256 that works as a counter of the deposit operations that happened.
    uint256 private totalDepositOperations;
    /// @notice totalWithdrawlsOperations variable is a uint256 that works as a counter of the withdrawal operations.  
    uint256 private totalWithdrawlsOperations;

    /*
        @notice SuccessfulWithdrawal is event that fires when a withdrawal has been made succesfully.  
        @params sender address type input, amount uint256 type input
    */
    event SuccessfulWithdrawal(address indexed sender, uint256 amount);
    /*
        @notice SuccessfulDeposit is event that fires when a deposit has been made succesfully.  
        @params sender address type input, deposit uint256 type input
    */
    event SuccessfulDeposit(address sender, uint256 deposit);

    /*
        @notice InvalidAmount is a custom error that tells KipuBank user that a certain amount is invalid.  
    */
    error InvalidAmount(); 
    /*
        @notice BankCapReached is a custom error that tells KipuBank user that a the bankCap has been reached and no more deposits are allowed.  
    */
    error BankCapReached(); 
    /*
        @notice FailureWithdrawal is a custom error that tells KipuBank user that a withrawal attemp has failed.  
        @params error bytes type input
    */
    error FailureWithdrawal(bytes error);

    /*
        @notice isValidWithdrawal is modifier that controls if a incoming withdrawal amount is not bigger than the maximumWithdrawalPerTransacion value. If it is, it revers
        with custom InvalidAmount error.  
        @params _amount uint256 type input
    */
    modifier isValidWithdrawal(uint256 _amount) {
        if(_amount > maximumWithdrawalPerTransaction) {
            revert InvalidAmount();
        }
        _;
    }

    /*
        @notice constructor function sets the bankCap variable by incoming param. 
        @params _bankCap uint256 type input
        @dev The bankCap limits the maximum Ether held by the contract, acting as a simple risk management measure.
        The value is set once and stored in the immutable variable `bankCap`.
    */
    constructor(uint256 _bankCap){
        bankCap = _bankCap;
    }

    /// @notice deposit is a function that manage the process of depositing money into an account by following CEI (checks-effects-interactions) pattern.
    function deposit() external payable {
        uint256 _totalDepositsFunds = totalDepositsFunds;
        /* * @dev Checks for bankCap reached. A local variable is used to read 'totalDepositsFunds' only once for optimization reason.
           * The second condition inside if statement ensures that the deposit itself does not breach the cap.
        */
        if(_totalDepositsFunds >= bankCap || _totalDepositsFunds + msg.value >= bankCap) revert BankCapReached();
        if(msg.value <= 0) revert InvalidAmount();

        emit SuccessfulDeposit(msg.sender, msg.value);

        incrementDepositsOperations();
        incrementDepositsFunds(msg.value);
        accounts[msg.sender] += msg.value;
    }

    /*
        @notice withdraw is a function that manage the process of withdrawing an amount of money from the user account. 
        @params _amount uint256 type input
        @dev Follows the Checks-Effects-Interactions (CEI) pattern. User balance is read once (for optimization reasons), 
        updated before the external call, and handles reentrancy risk by sending Ether last.
        Uses the isValidWithdrawal modifier to check if the amount is not bigger than the maximumWithdrawalPerTransacion value.  
    */
    function withdraw(uint256 _amount) external isValidWithdrawal(_amount) {
        uint256 userBalance = accounts[msg.sender];
        if(userBalance < _amount) revert InvalidAmount();

        emit SuccessfulWithdrawal(msg.sender, _amount);
        incrementWithdrwawlsOperations();
        decrementDepositsFunds(_amount);
        accounts[msg.sender] = userBalance - _amount;
        (bool success, bytes memory error) = msg.sender.call{value: _amount}("");
        if(!success) revert FailureWithdrawal(error);
    }


    /// @notice incrementWithdrwawlsOperations is a function that handles the totalWithdrawlsOperations increase.
    function incrementWithdrwawlsOperations() private {
        ++totalWithdrawlsOperations;
    }

    /* 
        @notice incrementDepositsOperations is a function that handles the totalDepositOperations increase.
        @dev Implemented with 'unchecked' block to bypass default Solidity >= 0.8.0 overflow checks. This is a safe gas optimization, 
        as 'totalDepositOperations' is a simple uint256 counter, making overflow virtually impossible to reach in practice.
    */
    function incrementDepositsOperations() private{
        unchecked {
            ++totalDepositOperations;
        }
    }

    /* 
        @notice incrementDepositsFunds is a function that handles the totalDepositsFunds increase.
        @params _amount uint256
    */
    function incrementDepositsFunds(uint256 _amount) private{
        totalDepositsFunds += _amount;
    }

    /// @notice decrementDepositsFunds is a function that handles the totalDepositsFunds decrease.
    function decrementDepositsFunds(uint256 _amount) private{
        totalDepositsFunds -= _amount;
    }


    /*
        @notice getTotalDepositOperations is a getter function for the totalDepositOperations.
        @return totalDepositOperations uint256 
    */
    function getTotalDepositOperations() external view returns(uint256){
        return totalDepositOperations;
    }

    /* 
        @notice getTotalWithdrawlsOperations is a getter function for the totalWithdrawlsOperations.
        @return totalWithdrawlsOperations uint256
    */
    function getTotalWithdrawlsOperations() external view returns(uint256){
        return totalWithdrawlsOperations;
    }

}
