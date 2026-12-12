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
    uint256 registerDate;
    uint256 countItems;
    bool isRegistered;
  }
  struct Item{
    string name;
    uint256 price;
    uint256 stock;
    bool active;
  }

  JoyfeWhitelist private whitelist;
  JoyfeToken private joyToken;

  uint256 public constant EXCHANGE_RATE = 1000; // 1 ETH = 1.000 JOY
  uint256 public withdrawThreshold;
  uint256 public itemCount;

  mapping(address => Player) private players;
  mapping(address => string[]) private playerInventory;
  mapping(uint256 => Item) private catalog;

  // Errores
  error InvalidAddress();
  error NotAllowed();
  error PlayerBanned();
  error AlreadyRegistered();
  error NotRegistered();
  error EmptyText();
  error InvalidAmount();
  error ItemDoesNotExist();
  error ItemNotActive();
  error OutOfStock();
  error TransferFailed();

  // Eventos
  event PlayerAllowed(address indexed _account);
  event PlayerBannedEvent(address indexed _account);
  event PlayerRegistered(address indexed _player, string _nick, uint256 _date);
  event TokensSwapped(address indexed _player, uint256 _ethSent, uint256 _joyMinted);
  event ItemCreated(uint256 indexed _itemId, string _name, uint256 _price, uint256 _stock);
  event ItemStatusChanged(uint256 indexed _itemId, bool _active);
  event ItemPurchased(address indexed _player, uint256 indexed _itemId, string _itemName);
  event AutoWithdraw(address indexed _owner, uint256 _amount);
  event PlayerRewarded(address indexed _player, uint256 _joyAmount);

  // Modificador propio: comprueba que el jugador esté registrado y no baneado
  modifier onlyActivePlayer() {
      if (!players[msg.sender].isRegistered) revert NotRegistered();
      if (whitelist.isBanned(msg.sender)) revert PlayerBanned();
      _;
  }

  constructor(
      address initialOwner,
      address _whitelistAddress,
      address _tokenAddress,
      uint256 _withdrawThreshold
  ) Ownable(initialOwner) {
      if (_whitelistAddress == address(0) || _tokenAddress == address(0)) revert InvalidAddress();
      if (_withdrawThreshold == 0) revert InvalidAmount();

      whitelist = JoyfeWhitelist(_whitelistAddress);
      joyToken = JoyfeToken(_tokenAddress);
      withdrawThreshold = _withdrawThreshold;
  }

  /// @notice Permite a un jugador en la whitelist desde JoyfeGame
  function allowPlayer(address account) external onlyOwner {
      if (account == address(0)) revert InvalidAddress();

      whitelist.allowAddress(account);
      emit PlayerAllowed(account);
  }

  /// @notice Banea a un jugador en la whitelist desde JoyfeGame
  function banPlayer(address account) external onlyOwner {
      if (account == address(0)) revert InvalidAddress();

      whitelist.banAddress(account);
      emit PlayerBannedEvent(account);
  }

  /// @notice Registra al jugador que llama si está permitido y no baneado
  function registerPlayer(string calldata _nick) external {
      if (bytes(_nick).length == 0) revert EmptyText();
      if (players[msg.sender].isRegistered) revert AlreadyRegistered();
      if (!whitelist.isAllowed(msg.sender)) revert NotAllowed();
      if (whitelist.isBanned(msg.sender)) revert PlayerBanned();

      players[msg.sender] = Player({
          nick: _nick,
          registerDate: block.timestamp,
          countItems: 0,
          isRegistered: true
      });

      emit PlayerRegistered(msg.sender, _nick, block.timestamp);
  }

  /// @notice Recibe ETH y mintea tokens JOY al jugador según EXCHANGE_RATE
  function swapEthForJoy() external payable onlyActivePlayer {
      if (msg.value == 0) revert InvalidAmount();

      uint256 joyAmount = msg.value * EXCHANGE_RATE;
      joyToken.mint(msg.sender, joyAmount);

      emit TokensSwapped(msg.sender, msg.value, joyAmount);

      _checkAndWithdraw();
  }

  /// @notice Transfiere el ETH al owner automáticamente si se alcanza el umbral
  function _checkAndWithdraw() private {
      uint256 contractBalance = address(this).balance;
      if (contractBalance >= withdrawThreshold) {
          (bool success, ) = payable(owner()).call{value: contractBalance}("");
          if (!success) revert TransferFailed();

          emit AutoWithdraw(owner(), contractBalance);
      }
  }

  /// @notice Crea un nuevo ítem en el catálogo
  function createItem(string calldata _name, uint256 _price, uint256 _stock) external onlyOwner {
      if (bytes(_name).length == 0) revert EmptyText();
      if (_price == 0) revert InvalidAmount();

      itemCount++;
      catalog[itemCount] = Item({
          name: _name,
          price: _price,
          stock: _stock,
          active: true
      });

      emit ItemCreated(itemCount, _name, _price, _stock);
  }

  /// @notice Activa o desactiva un ítem existente
  function setItemActive(uint256 _itemId, bool _active) external onlyOwner {
      if (_itemId == 0 || _itemId > itemCount) revert ItemDoesNotExist();

      catalog[_itemId].active = _active;
      emit ItemStatusChanged(_itemId, _active);
  }

  /// @notice Compra un ítem pagando con JOY (requiere approve previo en JoyfeToken)
  function buyItem(uint256 _itemId) external onlyActivePlayer {
      if (_itemId == 0 || _itemId > itemCount) revert ItemDoesNotExist();

      Item storage item = catalog[_itemId];
      if (!item.active) revert ItemNotActive();
      if (item.stock == 0) revert OutOfStock();

      bool paid = joyToken.transferFrom(msg.sender, address(this), item.price);
      if (!paid) revert TransferFailed();

      item.stock--;
      players[msg.sender].countItems++;
      playerInventory[msg.sender].push(item.name);

      emit ItemPurchased(msg.sender, _itemId, item.name);
  }

  /// @notice Devuelve el perfil de un jugador y su inventario de ítems
  function getPlayerProfile(address _player) external view returns (
      string memory nick,
      uint256 registerDate,
      uint256 countItems,
      string[] memory items,
      bool isRegistered
  ) {
      if (_player == address(0)) revert InvalidAddress();
      Player storage p = players[_player];
      return (p.nick, p.registerDate, p.countItems, playerInventory[_player], p.isRegistered);
  }

  /// @notice Consulta los datos de un ítem del catálogo por su ID
  function getItem(uint256 _itemId) external view returns (
      string memory name,
      uint256 price,
      uint256 stock,
      bool active
  ) {
      if (_itemId == 0 || _itemId > itemCount) revert ItemDoesNotExist();
      Item storage item = catalog[_itemId];
      return (item.name, item.price, item.stock, item.active);
  }

  /// @notice El owner premia con tokens JOY a un jugador activo
  function rewardPlayer(address _player, uint256 _joyAmount) external onlyOwner {
      if (_player == address(0)) revert InvalidAddress();
      if (!players[_player].isRegistered) revert NotRegistered();
      if (whitelist.isBanned(_player)) revert PlayerBanned();
      if (_joyAmount == 0) revert InvalidAmount();

      joyToken.mint(_player, _joyAmount);
      emit PlayerRewarded(_player, _joyAmount);
  }
}
