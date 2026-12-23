# buds-switch

Pasa tus audífonos Bluetooth de una PC Linux a otra con un comando. Para audífonos sin conexión a varios dispositivos: la PC que los tiene los suelta cuando otra los pide.

## Instalar (en cada PC)

```sh
curl -fsSL https://raw.githubusercontent.com/laopro/buds-switch/main/install.sh | sh
```

Al terminar muestra un código de 4 dígitos. En las demás PCs, únete con el código de la primera:

```sh
buds join 1234
```

Los audífonos deben estar emparejados en cada PC.

## Usar

| Comando | Qué hace |
|---|---|
| `buds` | Trae los audífonos a esta PC |
| `buds release` | Los suelta |
| `buds status` | Muestra audífonos, código y las otras PCs |
| `buds update` | Actualiza |
| `buds uninstall` | Lo quita de esta PC |

También aparece como **Traer audífonos aquí** en el menú de aplicaciones. En labwc, el instalador agrega el atajo `Super+B` si está libre.

Requiere Python 3.12+, BlueZ (`bluetoothctl`), `iproute2` y systemd. Usa el puerto UDP 47800 en la red local. El código corto evita confusiones, no ataques: alguien en tu red podría adivinarlo y hacer que sueltes los audífonos.
