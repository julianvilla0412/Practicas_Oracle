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

--EJERCICIOS DE PROCEDIMIENTOS ALMACENADOS PRIMERO CREAMOS LA BASE DE DATOS 
CREATE TABLE CLIENTES_CONTA
(
    CLIENTE_ID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    NOMBRE VARCHAR2(50) NOT NULL,
    SALDO NUMBER(10,2) NOT NULL
);

CREATE TABLE PAGOS_CONTA
(
    PAGO_ID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    CLIENTE_ID NUMBER NOT NULL,
    MONTO NUMBER(10,2) NOT NULL,
    FECHA_PAGO DATE NOT NULL,
    FOREIGN KEY (CLIENTE_ID)
        REFERENCES CLIENTES_CONTA(CLIENTE_ID)
);

CREATE TABLE PRESTAMOS_CONTA
(
    PRESTAMO_ID NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    CLIENTE_ID NUMBER NOT NULL,
    MONTO_PRESTAMO NUMBER(10,2) NOT NULL,
    TASA_INTERES NUMBER(5,2) NOT NULL,
    FECHA_PRESTAMO DATE NOT NULL,
    FOREIGN KEY (CLIENTE_ID)
        REFERENCES CLIENTES_CONTA(CLIENTE_ID)
);

INSERT INTO CLIENTES_CONTA(NOMBRE,SALDO)
VALUES('Juan Perez',5000);

INSERT INTO CLIENTES_CONTA(NOMBRE,SALDO)
VALUES('Ana Lopez',3500);

INSERT INTO CLIENTES_CONTA(NOMBRE,SALDO)
VALUES('Carlos Ramirez',7000);

COMMIT;

--crea un procedimiento llamado:
--registrar_pago_cliente
--El procedimiento debe recibir:
--CLIENTE_ID
--MONTO
--Y debe hacer esto:
--Verificar que el cliente exista.
--Verificar que el monto del pago no sea mayor que el saldo.
--Insertar el pago en la tabla PAGOS.
--Restar el monto pagado al saldo del cliente.
--Ejemplo:
--Si el cliente debe Q1000 y paga Q300, el nuevo saldo debe quedar en:
--Q700

CREATE OR REPLACE PROCEDURE REGISTRO_DE_PAGO(
  CLIENTE_ID_P IN OUT NUMBER,
  MONTO_PRESTAMO_P IN NUMBER,
  FECHA_DE_PAGO_P IN DATE
  )
  AS
  validate_id NUMBER;
  Validor_prestamo NUMBER;
  cantidad_usuario NUMBER;
  saldo_ac NUMBER;
  BEGIN
  
   SELECT COUNT(CLIENTES_CONTA.cliente_id) INTO validate_id-- ESTA consulta revisa si el id que estamos ingresando esta en la tabla 
        FROM CLIENTES_CONTA -- si esta el valor va a ser 1 porque encontro 1 0 si no encuentra el registro
        WHERE CLIENTES_CONTA.cliente_id = CLIENTE_ID_P;
        
        SELECT SALDO INTO saldo_ac FROM CLIENTES_CONTA WHERE cliente_id = CLIENTE_ID_P;
        
        
        Validor_prestamo := saldo_ac - MONTO_PRESTAMO_P;
        
        IF (validate_id > 0)  AND (Validor_prestamo > 0) then
        
        
        UPDATE CLIENTES_CONTA SET SALDO = saldo_ac WHERE CLIENTE_ID = CLIENTE_ID_P; 
        
        
        INSERT INTO PAGOS_CONTA (MONTO_PRESTAMO,FECHA_PAGO)
        VALUES (PRESTAMOS_CONTA_P,SELECT sysdate From dual);
        
    end if;
  
  
  
  END;
  /





