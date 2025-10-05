# KipuBank Smart Contract 🏦

Este repositorio contiene el código fuente del contrato inteligente **KipuBank**, desarrollado como **trabajo práctico/ejercicio de código** en Solidity.

> **⚠️ Advertencia: Contrato de Pruebas ⚠️** <br/>

> **ESTE CONTRATO ES DE PRUEBA Y NO DEBE SER IMPLEMENTADO EN PRODUCCIÓN.** <br />
> Fue diseñado para demostrar el conocimiento de conceptos avanzados de Solidity, seguridad y buenas prácticas de desarrollo, no para manejar fondos reales.

---

## 📝 Descripción General del Contrato

El contrato `KipuBank` actúa como una **bóveda de custodia** que permite a los usuarios depositar y retirar **Ether (ETH)**, utilizando **Wei** como unidad principal para todas las cantidades. El contrato está diseñado con **prácticas de seguridad** robustas, como el manejo seguro de transferencias y la implementación del patrón **Checks-Effects-Interactions (CEI)**.

### Características Clave

| Característica                        | Detalle                                                                                                                                                                      |
| :------------------------------------ | :--------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Bóveda Personal**                   | Cada usuario tiene un saldo individual (`accounts[msg.sender]`) para depositar ETH.                                                                                          |
| **Límite de Retiro por Transacción**  | Existe un límite inmutable (`maximumWithdrawalPerTransaction` = 650000000000000000 wei) que no puede ser excedido en una única operación de retiro.                          |
| **Límite Global de Fondos (BankCap)** | El contrato tiene un límite total de fondos (`bankCap`) que puede contener. Una vez que la suma de todos los depósitos alcanza este límite, no se permiten nuevos depósitos. |
| **Seguridad**                         | Se utilizan **errores personalizados** para todas las reversiones y el método `.call` para la transferencia de Ether, previniendo riesgos de ataques de reentrada.           |

---

## 🛠️ Instrucciones de Despliegue (Sepolia Testnet)

El contrato `KipuBank` debe ser desplegado en la **Sepolia Testnet**.

### 1. Requisito del Constructor

El contrato requiere un único parámetro **obligatorio** al ser desplegado: el `bankCap`.<br/>

| Parámetro  | Tipo      | Descripción                                                            | Unidad  |
| :--------- | :-------- | :--------------------------------------------------------------------- | :------ |
| `_bankCap` | `uint256` | El límite máximo de **fondos totales** que el contrato puede contener. | **WEI** |

**Ejemplo de Despliegue:**

Si deseas que el límite máximo del banco sea de **10 ETH**, debes pasar el valor en WEI:

$$10 \text{ ETH} = 10 \times 10^{18} \text{ WEI} = 10000000000000000000$$

## 🤝 Interacción con el Contrato

Podés interactuar con el contrato que ha sido desplegado en Sepolia utilizando herramientas como [**Sepolia Etherscan**](https://sepolia.etherscan.io/address/0x813dc320a0a01bd5a8bced730fa6acbfdea68f73) o **Remix**. <br/>
**Importante:** El `bankCap` del contrato que ya ha sido mismo ha sido seteado en 1000000000000000000 wei. <br/>
[Para ver conversiones usamos Eth-converter](https://eth-converter.com/)

### 1. Dirección del Contrato Desplegado

La dirección del contrato desplegado en Sepolia es:

| Red                 | Dirección del Contrato                       |
| :------------------ | :------------------------------------------- |
| **Sepolia Testnet** | `0x813dc320a0a01bd5a8bCEd730fa6aCBFdeA68F73` |

---

### 2. Depositar Fondos (`deposit`)

La función `deposit()` es `external payable` y recibe el Ether directamente a través de la transacción.

| Parámetro | Valor a Enviar                           | Acción                                                              |
| :-------- | :--------------------------------------- | :------------------------------------------------------------------ |
| (Ninguno) | **WEI** (a través del campo **`Value`**) | Envía la cantidad deseada de WEI. Se suma a `accounts[msg.sender]`. |

**Importante:** El depósito fallará si el monto enviado hace que `totalDepositsFunds` exceda el `bankCap`.

### 3. Retirar Fondos (`withdraw`)

La función `withdraw()` permite al usuario retirar su saldo, sujeto a límites.

| Parámetro | Tipo      | Descripción                               | Unidad  |
| :-------- | :-------- | :---------------------------------------- | :------ |
| `_amount` | `uint256` | La cantidad que el usuario desea retirar. | **WEI** |

**Verificaciones de Seguridad:**

1.  **Límite de Retiro:** El `_amount` debe ser menor o igual a `maximumWithdrawalPerTransaction` (650000000000000000 wei).
2.  **Saldo:** El `msg.sender` debe tener suficiente saldo en `accounts[msg.sender]`.

### 4. Funciones de Lectura (`view` Functions)

Puedes consultar el estado del banco utilizando estas funciones (gratuitas, no requieren gas):

- **`accounts(address)`**: Consulta el saldo de un usuario específico.
- **`bankCap`**: Muestra el límite global máximo de fondos (en WEI).
- **`totalDepositsFunds`**: Muestra la cantidad total actual de Ether en el contrato (en WEI).
- **`getTotalDepositOperations()`**: Muestra el número total de transacciones de depósito realizadas.
- **`getTotalWithdrawlsOperations()`**: Muestra el número total de transacciones de retiro realizadas.

### Protips

- Si deseas saber si puedes depositar dinero o no, basta con consultar el valor de `bankCap` y luego chequear el `totalDepositsFunds` y calcular la diferencia.
  i.e. Si el `bankCap` fuera 1000 y el valor actual de `totalDepositsFunds` es de 900, solo podrias depositar 100 en ese momento.

- Si ambos valores son iguales, significa que el bankCap ha sido llenado y hasta que alguien no retire dinero, no se podrá depositar más dinero.

- Si quieres consultar tu saldo actual debes poner la `address` con la que has ingresado dinero y ejecutar la funcion `accounts`
