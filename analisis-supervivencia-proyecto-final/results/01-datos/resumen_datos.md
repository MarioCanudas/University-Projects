# Resumen de datos (salida cruda de R)

```text
=== 1. VERIFICACIÓN Y ESTRUCTURA DE DATOS ===
Valores faltantes (NA): 0 
n = 1000 | Eventos (muerte) = 801 (80.10%) | Censuras = 199 (19.90%)

Resumen del tiempo de vida observado (meses):
   Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
  0.050   7.348  13.735  15.364  20.957  58.720 

Frecuencias por covariable categórica:
Edad
60-65 66-70 71-75 76-80 81-85 
  717   199    58    24     2 
Genero
Masculino  Femenino 
      732       268 
Fumador
 No fumador     Fumador Desconocido 
        811          62         127 
Producto
      Temporal    Vida entera Vida universal           Otro 
           271             61             45            623 

Tabla cruzada Edad de emisión vs estatus (0 = Censura, 1 = Muerte):
       Estatus
Edad       0    1  Sum
  60-65  160  557  717
  66-70   34  165  199
  71-75    2   56   58
  76-80    3   21   24
  81-85    0    2    2
  Sum    199  801 1000
```
