--ejercicios de funciones numero 1
--crea una función que calcule el iva reciba el monto de venta, calcule el 12% de iba y devuelva el valor del iva

CREATE OR REPLACE FUNCTION calculate_iva (VENTA IN NUMERIC)
return NUMERIC is

BEGIN 

