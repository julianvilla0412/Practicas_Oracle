--Ejercicio 1: Calcular IVA de una factura
--Objetivo: crear una función que reciba el subtotal de una factura y devuelva el IVA del 12%.

CREATE OR REPLACE FUNCTION calculate_iva (VENTA IN NUMERIC) -- AQUI PUSE UN PARAMETRO DE ENTRADA 
RETURN NUMERIC IS --RETORNAMOS UN VALOR NUMERICO
RESULTADO NUMERIC:=0;--CREE UNA VARIABLE PARA  HACER LOS CALCULOS
BEGIN 
RESULTADO := VENTA*0.12;
return RESULTADO;
END;
/
SELECT  calculate_iva(1000) FROM DUAL; -- CON ESTO LO PROBAMOS 

--Ejercicio 2: Calcular saldo pendiente de un cliente
--Crear una función llamada calcular_saldo_pendiente que reciba dos parámetros:
--El monto total de una factura.
--El monto que el cliente ya ha pagado

CREATE OR REPLACE FUNCTION CALCULADOR_PENDIENTE(FACTURA IN NUMERIC,ABONO IN NUMERIC)
RETURN NUMERIC IS 
TOTAL NUMERIC:=0;
BEGIN
TOTAL:= FACTURA - ABONO;

RETURN TOTAL;
END;
/
SELECT CALCULADOR_PENDIENTE(5000,1500) FROM DUAL;


--Ejercicio 3: Calcular interés de un préstamo
--Crear una función llamada calcular_interes_prestamo que reciba:
--El monto del préstamo.
--El porcentaje de interés.
--La función debe retornar únicamente el valor del interés generado.

CREATE OR REPLACE FUNCTION INTERES_PRESTAMO(CANTIDAD IN NUMERIC,INTERES IN NUMERIC)
RETURN NUMERIC IS 
CALCULADOR NUMERIC:=0;
BEGIN
CALCULADOR:= CANTIDAD*(INTERES/100);
RETURN CALCULADOR;
END;
/
SELECT INTERES_PRESTAMO(10000,6) FROM DUAL;
