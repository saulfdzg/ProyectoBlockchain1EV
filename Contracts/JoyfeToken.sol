// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.7.0
pragma solidity ^0.8.27;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title JoyfeToken
/// @author Saúl Fernández García
/// @notice Este contrato sigue las cumple las caracteristicas logicas para ser catalogado como token fungible.

contract JoyfeToken is ERC20, Ownable {
    address private joyfeGame;

    // Errores
    error NotJoyfeGame();
    error InvalidAddress();

    // Eventos
    event JoyfeGameUpdate(address _newJoyfeGame);

    modifier onlyJoyfeGame(){
      if( msg.sender != joyfeGame ) revert NotJoyfeGame();
      _; 
    }

    constructor(address initialOwner)
        ERC20("JoyfeToken", "JOY")
        Ownable(initialOwner)
    {}

    /// @param _newJoyfeGame  address con el que se registra o se actualiza el contrato(JoyfeGame) ya desplegado.
    /// @notice función que permite únicamente al owner registrar o actualizar la dirección del contrato JoyfeGame 
    function newJoyfeGame(address _newJoyfeGame) external onlyOwner {
      if(_newJoyfeGame == address(0)) revert InvalidAddress();

      joyfeGame = _newJoyfeGame;

      emit JoyfeGameUpdate(joyfeGame);
    }

    /// @param to address a la que se envian los joyfetoken
    /// @param amount cantidad de tokens que envian 
    /// @notice Funcion mint es la que crea y envia el joyfeToken
    function mint(address to, uint256 amount) external onlyJoyfeGame {
        _mint(to, amount);
    }



}