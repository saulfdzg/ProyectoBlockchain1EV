// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.7.0
pragma solidity ^0.8.27;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {JoyfeWhitelist} from "./JoyfeWhitelist.sol";
import {JoyfeToken} from "./JoyfeToken.sol";

/// @title JoyfeGame
/// @author Saúl Fernández García
/// @notice Contrato principal del juego: registro, swap ETH->JOY, tienda de ítems y retirada automática


contract JoyfeGame is Ownable {
  struct Player {
    string nick;
    string registerDate;
    uint256 items;
  }
  struct Item{
    string name;
    uint256 price;
    uint256 stock;
  }


  // Permitir y Banear Jugadores 


  // Registro de jugadores


  // Swap ETH -> JOY 



  // Comprar Items


  // Consultas. Obtener el perfil de un jugador y su inventario de ítems a partir de su address.

  // Funcionalidad libre



}