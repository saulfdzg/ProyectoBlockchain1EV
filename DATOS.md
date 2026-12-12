# Datos del Proyecto — JoyfeGame

- **Red utilizada:** Ethereum Sepolia Testnet (`Chain ID: 11155111`)
- **Cuenta Owner (despliegue):** `0xfEb4cD2fA45Ae8aFabf672B1a04D011ef7C0DDbC`
- **Umbral de retirada (`withdrawThreshold`):** `0.009 ETH` (`9000000000000000` wei)

## 1. Contratos Desplegados y Verificados

| Contrato | Address | TX Despliegue | Verificado (enlace) |
| :--- | :--- | :--- | :--- |
| JoyfeToken | `0xeaCDEa995Fb303fb2aac73bDe25e08309aF89fAC` | `0x9fee46a303851903486411d5c24f0320e7cf84118a01c7afd73d31fe229ac0ad` | [Ver en Etherscan](https://sepolia.etherscan.io/address/0xeaCDEa995Fb303fb2aac73bDe25e08309aF89fAC#code) |
| JoyfeWhitelist | `0x06B4F4751561882F9B4d977453A934D441cBc234` | `0xe4e858337add4c0654a93370e70270195b6d13e92342b86f19db9d86a5ba7845` | [Ver en Etherscan](https://sepolia.etherscan.io/address/0x06B4F4751561882F9B4d977453A934D441cBc234#code) |
| JoyfeGame | `0xfe8d11b0ded8e980b4137db4e10cbf64890088b1` | [Ver en Etherscan](https://sepolia.etherscan.io/address/0xfe8d11b0ded8e980b4137db4e10cbf64890088b1#code) |

### Capturas de verificación en Etherscan
- `Evidencias/EtherscanVerify(JoyfeToken).png`
- `Evidencias/EtherscanVerify(JoyfeWhitelist).png`
- `Evidencias/EtherscanVerify(JoyfeGame).png`

---

## 2. Evidencias de Requisitos Funcionales (F-1 a F-10)

| Requisito | Acción realizada | TX Hash | Captura |
| :--- | :--- | :--- | :--- |
| **F-1** | Mint no autorizado en `JoyfeToken` (revert) | Bloqueada por simulación RPC antes de minar (revert en Remix) | `Evidencias/F-01_mint_no_autorizado.png` |
| **F-2** | Gestión de estados en `JoyfeWhitelist` (`allowAddress`, `banAddress`, `isBanned` view, `unBanAddress`) | `allowAddress`: `0x942d520623ed5dcb5cd79602ce60038655719369692e39697784a1b0c9ddadb4` <br> `banAddress`: `0x2e04a12503baf5bb1e72cee333476b03365becc1fd40bd21bf10fd3306ab09b9` <br> `isBanned`: Llamada `view` (sin TX) <br> `unBanAddress`: `0xe4080dc70e767146c29791df93c2d49074e555914ef76f9459860a7ac9efabd6` | `Evidencias/F-2_AllowAddress.png` <br> `Evidencias/F-2_BanAddress.png` <br> `Evidencias/F-2_IsBanned.png` <br> `Evidencias/F-2_unBanAddress.png` |
| **F-3** | `banPlayer` desde `JoyfeGame` | `0xf06f777759163f7078709f1cea4f867bfae547fa8e41c5bad0b68455e2e6c660` | `Evidencias/F-3_BanPlayer.png` |
| **F-4** | Registro de jugador permitido (`registerPlayer`) y rechazo de cuenta no permitida | Válido: `0x77dcf54ec6598514124b572dd90b203428d0a7f804040492976acd4d709df615` <br> Rechazo: `0xab1b3303199b442a6568936e21bac248ae8f74ab06431b674b9ceaa2e0b07c80` | `Evidencias/F-4_RegisterPlayer.png` <br> `Evidencias/F-4_CantRegisterPlayer.png` |
| **F-5** | Intercambio de ETH por tokens JOY (`swapEthForJoy`) | `0x0c5c01b24c428e9800708b6938196e3df600990f37058a21c7a8659f6c4abc18` | `Evidencias/F-5_SwapETHaJOY.png` |
| **F-6** | Creación, desactivación y activación de ítems (`createItem`, `setItemActive`) | `createItem`: `0x65eda12612fb1fabed9fbc02a9725fb3a040a4c8211375cbdd254a6a58ed9bb5` <br> Desactivar: `0x8cd87e7122c9220bf7ccb690d55d4304715bb113707873b1539e154e32aa867e` <br> Activar: `0xcf37e234930966ac963f42ea3649d8d560f904dc54230a9122852ad10cff6c35` | `Evidencias/F-6_CrearItem.png` <br> `Evidencias/F-6_desactivaritem.png` <br> `Evidencias/F-6_ActivarItem.png` |
| **F-7** | Aprobación ERC-20 (`approve`), compra (`buyItem`) y reducción de stock | `approve`: `0x7a2daa664e716777b4c072127cf1ac55df8c3ce5e226d1a50ee1005303a8e6ba` <br> `buyItem`: `0x106dd33d89819db7e1f492ff2d6d3a2372d69b36fa4e62f01277a09ea4b6fea2` <br> `getItem`: Llamada `view` (sin TX) | `Evidencias/F-7_Approve.png` <br> `Evidencias/F-7_BuyItem.png` <br> `Evidencias/F-7_GetItem(Stock_baja_a_2).png` |
| **F-8** | Consulta de perfil de jugador (`getPlayerProfile`) | Llamada `view` (sin TX en cadena) | `Evidencias/F-8_GetPlayerProfile.png` |
| **F-10** | Funcionalidad libre: recompensa directa de JOY (`rewardPlayer`) | `0x5250306015cc76a99a2391af66737be17b3af2fde0234db34a746acf770fe98d` | `Evidencias/F-10_rewardPlalyer.png` |