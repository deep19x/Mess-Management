-- Create Tables with Normalization

-- Student Table (1NF, 2NF, 3NF)
CREATE TABLE Student (
    student_id NUMBER PRIMARY KEY,
    student_name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE,
    contact_number VARCHAR2(15),
    branch CHAR(3),
    semester CHAR(2)
);

-- Mess Membership Table
CREATE TABLE Mess_Membership (
    membership_id NUMBER PRIMARY KEY,
    student_id NUMBER,
    membership_start_date DATE,
    membership_end_date DATE,
    membership_type CHAR(10),
    monthly_fees NUMBER(10,2),
    CONSTRAINT fk_student FOREIGN KEY (student_id) REFERENCES Student(student_id)
);

-- Meal Transaction Table
CREATE TABLE Meal_Transaction (
    transaction_id NUMBER PRIMARY KEY,
    membership_id NUMBER,
    transaction_date DATE,
    meals_consumed NUMBER,
    total_amount NUMBER(10,2),
    meal_type CHAR(10),
    CONSTRAINT fk_membership FOREIGN KEY (membership_id) REFERENCES Mess_Membership(membership_id)
);

-- Mess Staff Table
CREATE TABLE Mess_Staff (
    staff_id NUMBER PRIMARY KEY,
    staff_name VARCHAR2(100),
    designation VARCHAR2(50),
    contact_number VARCHAR2(15),
    salary NUMBER(10,2)
);

-- Sequence for generating unique IDs
CREATE SEQUENCE student_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE membership_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE transaction_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE staff_seq START WITH 1 INCREMENT BY 1;

-- Trigger 1: Automatically generate student ID
CREATE OR REPLACE TRIGGER student_id_trigger
BEFORE INSERT ON Student
FOR EACH ROW
BEGIN
    SELECT student_seq.NEXTVAL
    INTO :NEW.student_id
    FROM dual;
END;
/

-- Trigger 2: Validate Mess Membership Dates
CREATE OR REPLACE TRIGGER membership_date_trigger
BEFORE INSERT OR UPDATE ON Mess_Membership
FOR EACH ROW
BEGIN
    IF :NEW.membership_end_date <= :NEW.membership_start_date THEN
        RAISE_APPLICATION_ERROR(-20001, 'Membership end date must be after start date');
    END IF;
END;
/

-- Trigger 3: Automatically calculate total amount for meal transactions
CREATE OR REPLACE TRIGGER meal_transaction_trigger
BEFORE INSERT ON Meal_Transaction
FOR EACH ROW
DECLARE
    v_meal_rate NUMBER;
BEGIN
    -- Define meal rates based on meal type
    CASE :NEW.meal_type
        WHEN 'BREAKFAST' THEN v_meal_rate := 50;
        WHEN 'LUNCH' THEN v_meal_rate := 80;
        WHEN 'DINNER' THEN v_meal_rate := 70;
        ELSE v_meal_rate := 0;
    END CASE;
    
    :NEW.total_amount := :NEW.meals_consumed * v_meal_rate;
END;
/

-- Function 1: Calculate Monthly Mess Fees
CREATE OR REPLACE FUNCTION calculate_monthly_fees(
    p_membership_id IN NUMBER
) RETURN NUMBER
IS
    v_total_fees NUMBER;
BEGIN
    SELECT SUM(total_amount)
    INTO v_total_fees
    FROM Meal_Transaction
    WHERE membership_id = p_membership_id;
    
    RETURN v_total_fees;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END;
/

-- Function 2: Get Student Meal Consumption
CREATE OR REPLACE FUNCTION get_student_meal_consumption(
    p_student_id IN NUMBER,
    p_month IN NUMBER,
    p_year IN NUMBER
) RETURN NUMBER
IS
    v_total_meals NUMBER;
BEGIN
    SELECT SUM(meals_consumed)
    INTO v_total_meals
    FROM Meal_Transaction mt
    JOIN Mess_Membership mm ON mt.membership_id = mm.membership_id
    WHERE mm.student_id = p_student_id
    AND EXTRACT(MONTH FROM mt.transaction_date) = p_month
    AND EXTRACT(YEAR FROM mt.transaction_date) = p_year;
    
    RETURN NVL(v_total_meals, 0);
END;
/

-- Procedure: Generate Monthly Mess Report
CREATE OR REPLACE PROCEDURE generate_monthly_report(
    p_month IN NUMBER,
    p_year IN NUMBER
)
IS
    CURSOR c_student_meals IS
        SELECT 
            s.student_name,
            COUNT(mt.transaction_id) AS total_transactions,
            SUM(mt.meals_consumed) AS total_meals,
            SUM(mt.total_amount) AS total_amount
        FROM Student s
        JOIN Mess_Membership mm ON s.student_id = mm.student_id
        JOIN Meal_Transaction mt ON mm.membership_id = mt.membership_id
        WHERE EXTRACT(MONTH FROM mt.transaction_date) = p_month
        AND EXTRACT(YEAR FROM mt.transaction_date) = p_year
        GROUP BY s.student_name;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Monthly Mess Report for Month: ' || p_month || ', Year: ' || p_year);
    
    FOR rec IN c_student_meals LOOP
        DBMS_OUTPUT.PUT_LINE(
            'Student: ' || rec.student_name || 
            ', Transactions: ' || rec.total_transactions ||
            ', Total Meals: ' || rec.total_meals ||
            ', Total Amount: ' || rec.total_amount
        );
    END LOOP;
END;
/