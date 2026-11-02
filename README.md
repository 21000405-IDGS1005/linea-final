# Línea Final (Beta)

Marble run 3D estilo neón tipo Tron, hecho en Godot 4.7 (Forward+).

## Abrir y ejecutar
1. Abre Godot 4.7, elige Importar y selecciona `project.godot`.
2. Ejecuta con F5. La primera vez Godot importa los recursos (fuentes, texturas y sonidos).

## Controles
| Acción | Teclas |
|---|---|
| Acelerar / Frenar (sin detenerse) | W, S o Flecha arriba, Flecha abajo |
| Moverse a los lados | A, D o Flecha izquierda, Flecha derecha |
| Saltar | Espacio |
| Usar habilidad | E |
| Pausa | Esc o P |
| Menús | Flechas, Enter y Esc, o el mouse |

## Modos
- **Historia:** 4 niveles. Se desbloquea el siguiente al quedar en 1er lugar. Al ganar el nivel 4 se muestra el final.
- **Carrera libre:** las 4 pistas disponibles desde el inicio.
- En ambos modos hay 3 dificultades (Fácil, Normal, Difícil) y cronómetro, y se guarda el mejor tiempo por pista y dificultad.

## Reglas
- 6 canicas por carrera: tú y 5 rivales con IA. Cada una inicia con 3 vidas, con un máximo de 4.
- Se pierde 1 vida al caer de la pista, al chocar con un obstáculo o al recibir una perla. Quien llega a 0 vidas queda eliminado.
- Tras perder una vida hay 2 segundos de invulnerabilidad.

## Estrellas-cristal (item aleatorio)
| Item | Efecto |
|---|---|
| Boost | +50 % de velocidad durante 5 s |
| Avance | Un clon tuyo se adelanta hasta el rival que va delante de ti y tomas su lugar |
| Corazón | +1 vida (máximo 4) |
| Haz de luz | Durante 5 s dejas una estela tipo Tron; quien la toca queda ralentizado |
| Perla roja | Persigue al rival de adelante a ras de pista. Si te persigue a ti, salta para esquivarla |
| Perla morada | Disparo recto hacia adelante, con 2 usos |

## Obstáculos
- **Bloque rojo:** esquívalo por un lado.
- **Brazo giratorio naranja:** sáltalo.
- **Muro móvil morado:** se mueve de lado a lado. Sáltalo o esquívalo.

## Estructura
- `nucleo/`: estado global y guardado (`Juego`), sonido (`Sonido`), transiciones y rutas.
- `comun/`: componentes reutilizables (canica y pilotos, cámara, HUD, items, obstáculos, escenario, UI).
- `pistas/`: generador de pistas (`pista.gd`) y las 4 pistas.
- `pantallas/`: menú principal, personalizar, selector y carrera (gestor de items y pausa).

## Editar o crear pistas
Cada pista (`pistas/pista_N.tscn`) se describe en el Inspector con dos textos.

**Trazado:** una pieza por línea, en metros.
- `recta largo caida`, por ejemplo `recta 40 -3`. Agrega `pared` al final para ponerle muros.
- `curva angulo radio caida`, por ejemplo `curva 90 35 -4`. Un ángulo positivo gira a la izquierda. Las curvas llevan muros.
- `hueco largo caida`, por ejemplo `hueco 10 -3`, es un salto. Conviene poner antes una rampa, como `recta 8 1`.

**Elementos:** uno por línea. El metro se mide desde el inicio del trazado.
- `estrellas metro`: fila de 3 estrellas-cristal.
- `estrella metro lateral`: una sola estrella.
- `bloque metro lateral`, `giratorio metro`, `movil metro`: obstáculos. El lateral negativo va a la izquierda.
- `torre metro lateral`: torre decorativa.

## Créditos
Fuentes Orbitron y Rajdhani (SIL Open Font License). La música y los efectos se generaron por síntesis para este proyecto.
