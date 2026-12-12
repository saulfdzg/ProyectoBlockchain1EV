# JoyfeGame

## 1. Descripción general y contratos
Este proyecto simula la economía de un videojuego on-chain dividida en tres smart contracts:
- **JoyfeToken:** Joy es el token ERC-20 del juego, tiene 18 decimales y solo `JoyfeGame` puede mintearlo, ya que se comprueba que la dirección del contrato sea `JoyfeGame`.
- **JoyfeWhitelist:** Los estados que puede tener una dirección son, No registrado, permitido y baneado. Si una cuenta es baneada solo el owner podrá desbanearla explícitamente.
- **JoyfeGame:** un jugador puede permitir  un jugador, banear un jugador, comprar ítems, crear ítems, registrar un jugador, cambiar ether por Joy.

## 2. Comunicación entre contratos
Para que el sistema funcione, el orden de despliegue que seguí fue primero desplegue `JoyfeToken`, segundo `JoyfeWhitelist` y por último `JoyfeGame`. Después, desde la cuenta owner tuve que llamar a `newJoyfeGame` en `JoyfeToken` y `setJoyfeGame` en `JoyfeWhitelist` pasándoles la dirección de `JoyfeGame` para que tuviera permisos.

Además, para que un jugador pueda comprar un ítem en `JoyfeGame`, primero debe ejecutar `approve` en `JoyfeToken` porque los tokens JOY están en la cartera del jugador, no en `JoyfeGame`. Con `approve`, el jugador autoriza a `JoyfeGame` a gastar esa cantidad exacta de sus tokens para que `buyItems` pueda ejecutar `transferForm` y cobrárselos.

## 3. Retirada automática de ETH (F-9)
El contrato acumula el ETH que los jugadores envían cuando llaman a `swapEthForJoy`. Justo dentro de esa misma función, al recibir `msg.value`, el contrato comprueba si el saldo acumulado del contrato iguala o supera el umbral. Si se cumple, transfiere el ETH automáticamente a la cuenta del `owner` sin usar scripts ni oráculos externos.

En las pruebas de testnet configuré en el constructor un umbral bajo de 0.009 ETH debido a la escasez de ETH en los faucets, pero en un entorno real de producción el umbral sería de 10 ETH.

## 4. Funcionalidad libre (F-10)
Como funcionalidad adicional implementé la función `rewardPlayer`, que solo puede ejecutar el `owner` y sirve para premiar con tokens Joy a un jugador activo.