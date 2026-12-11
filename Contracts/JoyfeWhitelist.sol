// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.7.0
pragma solidity ^0.8.27;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title JoyfeWhitelist
/// @author Saúl Fernández García
/// @notice 

contract JoyfeWhitelist is Ownable {
    address private joyfeGame;

    enum Status{
      UnRegistered,
      Allowed,
      Banned
    }

    mapping (address => Status) addressStatus;

    // Errores
    error UnAuthorized();
    error InvalidAddress();
    error AddressIsBanned();
    error IsNotBanned();

    // Eventos
    /// @notice indexed: permite que exploradores como Etherscan o Polygonscan puedan filtrar rapidamente las veces que cambio el estado
    event AddressAllowed(address indexed _account);
    event AddressBanned(address indexed _account);
    event AddressUnBanned(address indexed _account);
    event JoyfeGameUpdate(address _newJoyfeGame);

    modifier onlyOwnerOrGame(){
      if(msg.sender != owner() && msg.sender != joyfeGame) revert UnAuthorized();
      _;
    }

    constructor(address initialOwner)
        Ownable(initialOwner)
    {}
    
    // Funciones
    /// @notice función que permite únicamente al owner registrar o actualizar la dirección del contrato JoyfeGame
    function setJoyfeGame(address _newJoyfeGame) external onlyOwner {
      if(_newJoyfeGame == address(0)) revert InvalidAddress();

      joyfeGame = _newJoyfeGame;

      emit JoyfeGameUpdate(joyfeGame);
    }
    
    /// @param account direccion que se quiere permitir
    /// @notice funcion isAllowed: consulta si el estado de la direccion es permitido
    function isAllowed(address account) public view returns (bool) {
      if(account == address(0)) revert InvalidAddress();

      return addressStatus[account] == Status.Allowed;
    }

    /// @notice funcion isBanned: consulta si el estado de la direccion es baneado
    function isBanned(address account) public view returns (bool) {
      if(account == address(0)) revert InvalidAddress();

      return addressStatus[account] == Status.Banned;
    }

    /// @notice funcion para permitir una direccion (Owner/en caso de que la direccion este baneada habra que permitirla explicitamente en unBanAddress(solo el owner))
    function allowAddress(address account) external onlyOwnerOrGame{
      if(account == address(0)) revert InvalidAddress();
      if(isBanned(account)) revert AddressIsBanned();

      addressStatus[account] = Status.Allowed;
      emit AddressAllowed(account);
    }

    /// @notice funcion permite al owner o joyfeGame banear una direccion 
    function banAddress(address account) external onlyOwnerOrGame{
      if(account == address(0)) revert InvalidAddress();

      addressStatus[account] = Status.Banned;
      emit AddressBanned(account);
    }

    /// @notice funcion permite solo al owner desbanear una direccion baneada
    function unBanAddress(address account) external onlyOwner{
      if(account == address(0)) revert InvalidAddress();
      if(!isBanned(account)) revert IsNotBanned();

      addressStatus[account] = Status.Allowed;
      emit AddressUnBanned(account);
    }
}