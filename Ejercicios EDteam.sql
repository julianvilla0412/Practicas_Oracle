--Ejercicio 1: Calcular IVA de una factura
--Objetivo: crear una función que reciba el subtotal de una factura y devuelva el IVA del 12%.
SET SERVEROUTPUT ON;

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
  CLIENTE_ID_P IN  NUMBER,
  MONTO_PRESTAMO_P IN NUMBER
  )
  AS
  validate_id NUMBER;
  Validor_prestamo NUMBER;
  cantidad_usuario NUMBER;
  saldo_ac NUMBER;
  FECHA_AC DATE;
  BEGIN
  
  SELECT SYSDATE INTO FECHA_AC FROM DUAL;
  
   SELECT COUNT(CLIENTES_CONTA.cliente_id) INTO validate_id-- ESTA consulta revisa si el id que estamos ingresando esta en la tabla 
        FROM CLIENTES_CONTA -- si esta el valor va a ser 1 porque encontro 1 0 si no encuentra el registro
        WHERE CLIENTES_CONTA.cliente_id = CLIENTE_ID_P;
        
        SELECT SALDO INTO saldo_ac FROM CLIENTES_CONTA WHERE CLIENTE_ID = CLIENTE_ID_P;
        
        Validor_prestamo := saldo_ac - MONTO_PRESTAMO_P;
        
        if (validate_id > 0) AND (Validor_prestamo > 0) then
        
        
        UPDATE CLIENTES_CONTA SET SALDO = Validor_prestamo WHERE CLIENTE_ID = CLIENTE_ID_P; 
        
        
        INSERT INTO PAGOS_CONTA (CLIENTE_ID,MONTO,FECHA_PAGO)
        VALUES (CLIENTE_ID_P,MONTO_PRESTAMO_P,FECHA_AC);
        
      elsif MONTO_PRESTAMO_P > saldo_ac then
      
        DBMS_OUTPUT.PUT_LINE('MUCHO DINERO');
       
       elsif validate_id = 0 then
       
        DBMS_OUTPUT.PUT_LINE('NO EXISTE EL CLIENTE');
       
       end if;
        
        
  
  
  END;
  /

begin
REGISTRO_DE_PAGO(3,500);
END;

SELECT * FROM CLIENTES_CONTA;
SELECT * FROM PAGOS_CONTA;

--Registra_Prestamos
--Verificar que el cliente exista en CLIENTES_CONTA.
--Si el cliente no existe, mostrar mensaje.
--Si existe, insertar el préstamo en PRESTAMOS_CONTA.
--Calcular el interés del préstamo.
--Sumar al saldo del cliente:

CREATE OR REPLACE PROCEDURE registro_prestamos(clientes_id_p IN NUMBER,dinero_p IN NUMBER, interes_p IN NUMBER)
AS
saldo_ac NUMBER;
fecha_ac DATE;
validate_id NUMBER;
saldo_nuevo NUMBER;
nuevo_interes NUMBER;
BEGIN 

 SELECT COUNT(CLIENTES_CONTA.cliente_id) INTO validate_id-- ESTA consulta revisa si el id que estamos ingresando esta en la tabla 
        FROM CLIENTES_CONTA -- si esta el valor va a ser 1 porque encontro 1 0 si no encuentra el registro
        WHERE CLIENTES_CONTA.cliente_id = clientes_id_p;        

        SELECT SYSDATE INTO fecha_ac FROM DUAL;       
        if validate_id > 0 then 
        SELECT SALDO INTO saldo_ac FROM CLIENTES_CONTA WHERE CLIENTE_ID = clientes_id_p;
        nuevo_interes:= dinero_p * (interes_p/100);
        saldo_nuevo := (saldo_ac + dinero_p) + nuevo_interes; 
            UPDATE CLIENTES_CONTA SET SALDO = saldo_nuevo WHERE CLIENTE_ID = clientes_id_p;
            
         INSERT INTO PRESTAMOS_CONTA (CLIENTE_ID,MONTO_PRESTAMO,TASA_INTERES,FECHA_PRESTAMO)
            VALUES(clientes_id_p,dinero_p,interes_p,fecha_ac);
    
        ELSE 
          DBMS_OUTPUT.PUT_LINE('NO EXISTE EL CLIENTE');
        end if;
        
        
        
END;

/
begin 
registro_prestamos(1,2000,10);
END;

SELECT * FROM CLIENTES_CONTA;





