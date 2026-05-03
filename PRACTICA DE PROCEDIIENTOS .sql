--manejo de triggers 

--crear un triggers que permita validar si una edad es correcta o caso contrario generar un exeption error 

CREATE OR REPLACE TRIGGER tr_validate_age-- le ponemos el nombre al trigger|
BEFORE INSERT ON PATIENTS -- en que momento va actuar el trigger por ejemplo aqui seria cuando vayamos a insertar 
FOR EACH ROW --aqui va a hacer campo por campo toda la tabla
DECLARE--creamos variables 
age_value NUMBER :=0;--edad 
BEGIN 

SELECT TRUNC(MONTHS_BETWEEN(SYSDATE, TO_DATE(:NEW.PATIENT_DATE_OF_BIRTH))/12)
INTO age_value FROM DUAL;--se revisa la fecha que se obtiene 

if age_value != :NEW.PATIENTS_AGE-- se validad que este correcto 
then
RAISE_APPLICATION_ERROR(-20001,'EL VALOR DE LA EDAD ES INCORRECTO');-- guardamos el error 
end if;

END;
/

declare 
 new_ID NUMBER := 1;
 begin
 patients_row_create(new_ID,'m',DATE '2001-06-10','Silvana','Diaz',160,200,'1234567',24);
 end;

SELECT * FROM PATIENTS;

--crear un trigger de auditorio ejemplo 2

CREATE TABLE audit_doctors
(
USER_NAME VARCHAR2(25),
SERVER_HOST VARCHAR2(25),
DATE_ACTION VARCHAR2(25),
EVENT_NAME VARCHAR2(25),
DOCTOR_NAME VARCHAR2(25),
DOCTOR_LASTNAME VARCHAR(25)
);


CREATE OR REPLACE TRIGGER tr_audit_doctors--creamos el trigger 
    BEFORE UPDATE OR DELETE ON DOCTORS-- aqui ponemos la accion como queremeos que se ejecute 
    FOR EACH ROW-- va a recorrer toda la tabla 
    DECLARE -- la variables para empezar a usar 
        user_name_value VARCHAR2(25);
        server_host_value VARCHAR2(25);
        sys_date_value VARCHAR2(25);
        event_name VARCHAR2(25);
    BEGIN
        SELECT USER INTO user_name_value FROM DUAL;--donde guardamos las variables 
        SELECT sys_context('USERENV', 'SERVER_HOST') INTO server_host_value FROM DUAL;
        SELECT to_char(SYSDATE) INTO sys_date_value FROM DUAL;

        event_name := CASE-- donde guardamos el caso que vamos a usar 
            WHEN DELETING THEN 'DELETE'
            WHEN UPDATING THEN 'UPDATE'
        END;

        INSERT INTO audit_doctors (USER_NAME, SERVER_HOST, DATE_ACTION, EVENT_NAME, DOCTOR_NAME, DOCTOR_LASTNAME)
        VALUES (user_name_value, server_host_value, sys_date_value, event_name, :OLD.DOCTOR_NAME, :OLD.DOCTOR_LASTNAME);

    END;
/

--ejercicios 
--depositos
CREATE OR REPLACE PROCEDURE DEPOSITO(DINERO IN NUMBER, ID_ IN NUMBER, ESTADO IN CLOB)
IS
    MOVIMIENTO_ID NUMBER;
    CLIENTE_ID NUMBER;
    TIPO CLOB;
    MONTO NUMBER;
    FECHA DATE;

    MONTO_AC NUMBER;
    sql_string VARCHAR2(800);

BEGIN 

    SELECT TRUNC(DBMS_RANDOM.VALUE(1,100)) INTO MOVIMIENTO_ID FROM DUAL;
    SELECT ID_ INTO CLIENTE_ID FROM DUAL;
    SELECT ESTADO INTO TIPO FROM DUAL;
    SELECT DINERO INTO MONTO FROM DUAL;
    SELECT TO_CHAR(SYSDATE,'YY-MM-DD') INTO FECHA FROM DUAL;

    SELECT saldo INTO MONTO_AC 
    FROM clientes_finanzas 
    WHERE cliente_id = ID_;

    UPDATE clientes_finanzas 
    SET saldo = (SELECT (DINERO + MONTO_AC) FROM DUAL) 
    WHERE cliente_id = ID_; 

    sql_string := 'INSERT INTO movimientos_finanzas(movimiento_id,cliente_id,tipo,monto,fecha) VALUES(:1,:2,:3,:4,:5)';

    EXECUTE IMMEDIATE sql_string 
    USING MOVIMIENTO_ID,CLIENTE_ID,TIPO,MONTO,FECHA;

END;
/

--Deposito 
CREATE OR REPLACE PROCEDURE RETIRO (DINERO IN NUMBER, ID_ IN NUMBER)
IS 

DINERO_AC NUMBER;
MENSAJE CLOB;

BEGIN 

SELECT saldo INTO DINERO_AC FROM clientes_finanzas WHERE cliente_id = ID_;

IF (DINERO_AC - DINERO) >= 0 THEN

UPDATE clientes_finanzas SET saldo =(DINERO_AC - DINERO) WHERE cliente_id = ID_; 

ELSE 
  DBMS_OUTPUT.PUT_LINE('Saldo insuficiente');
   RETURN;
END IF;

INSERT INTO movimientos_finanzas( movimiento_id,cliente_id,tipo,monto,fecha)
VALUES((SELECT TRUNC(DBMS_RANDOM.VALUE(1,100)) FROM DUAL),ID_,'RETIRO',DINERO,SYSDATE); 

END;
/

--retiro  
CREATE OR REPLACE PROCEDURE RETIRO (DINERO IN NUMBER, ID_ IN NUMBER)
IS 

DINERO_AC NUMBER;
MENSAJE CLOB;

BEGIN 

SELECT saldo INTO DINERO_AC FROM clientes_finanzas WHERE cliente_id = ID_;

IF (DINERO_AC - DINERO) >= 0 THEN

UPDATE clientes_finanzas SET saldo =(DINERO_AC - DINERO) WHERE cliente_id = ID_; 

ELSE 
  DBMS_OUTPUT.PUT_LINE('Saldo insuficiente');
   RETURN;
END IF;

INSERT INTO movimientos_finanzas( movimiento_id,cliente_id,tipo,monto,fecha)
VALUES((SELECT TRUNC(DBMS_RANDOM.VALUE(1,100)) FROM DUAL),ID_,'RETIRO',DINERO,SYSDATE); 

END;
/

CREATE OR REPLACE PROCEDURE TRANSFERENCIA(DINERO IN NUMBER, ID_ORIGEN IN NUMBER , ID_DESTINO IN NUMBER)

IS 

DINERO_OR NUMBER;
id_salida NUMBER;
id_entrada NUMBER;

BEGIN 

-- VALIDADOR 

SELECT saldo INTO DINERO_OR FROM clientes_finanzas WHERE cliente_id = ID_ORIGEN;

IF DINERO_OR < DINERO THEN
DBMS_OUTPUT.PUT_LINE('SALDO INSUFICIENTE');
RETURN;
END IF;

UPDATE clientes_finanzas SET saldo = (DINERO + SALDO) WHERE cliente_id = ID_DESTINO;
UPDATE clientes_finanzas SET saldo = (SALDO - DINERO) WHERE cliente_id = ID_ORIGEN;

SELECT seq_movimientos.NEXTVAL INTO id_salida FROM DUAL;
SELECT seq_movimientos.NEXTVAL INTO id_entrada FROM DUAL;

INSERT INTO movimientos_finanzas 
(movimiento_id,cliente_id,tipo,monto,fecha) 
VALUES (id_salida,ID_ORIGEN,'SALIDA',DINERO,SYSDATE);

INSERT INTO movimientos_finanzas 
(movimiento_id,cliente_id,tipo,monto,fecha) 
VALUES (id_entrada,ID_DESTINO,'ENTRADA',DINERO,SYSDATE);

EXCEPTION
   WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('Cliente no existe');

END;
/




















