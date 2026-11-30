import csv
import io

from functools import wraps
from flask import Flask, render_template, request, redirect, session, flash, make_response
from database import get_db_connection
from mysql.connector.errors import IntegrityError
from werkzeug.security import generate_password_hash, check_password_hash

app = Flask(__name__)

# Secret key for Flask sessions
app.secret_key = "medicare_hospital_secret_key_2026"

# Login Required Decorator
def login_required(route_function):
    @wraps(route_function)
    def wrapper(*args, **kwargs):
        if "user_id" not in session:
            return redirect("/login")

        return route_function(*args, **kwargs)

    return wrapper

# Home Page - Dashboard
@app.route("/")
@login_required
def home():
    connection = get_db_connection()
    cursor = connection.cursor()

    # Total Patients
    cursor.execute("SELECT COUNT(*) FROM patients")
    patient_count = cursor.fetchone()[0]

    # Total Doctors
    cursor.execute("SELECT COUNT(*) FROM doctors")
    doctor_count = cursor.fetchone()[0]

    # Total Appointments
    cursor.execute("SELECT COUNT(*) FROM appointments")
    appointment_count = cursor.fetchone()[0]

    # Total Revenue (Paid Bills Only)
    cursor.execute("""
        SELECT SUM(total_amount) FROM billing
        WHERE payment_status = 'Paid'
    """)
    total_revenue = cursor.fetchone()[0] or 0

    # Available Rooms
    cursor.execute("""
        SELECT COUNT(*) FROM rooms
        WHERE room_status = 'Available'
    """)
    available_rooms = cursor.fetchone()[0]

    # Occupied Rooms
    cursor.execute("""
        SELECT COUNT(*) FROM rooms
        WHERE room_status = 'Occupied'
    """)
    occupied_rooms = cursor.fetchone()[0]

    # Today's Appointments
    cursor.execute("""
        SELECT COUNT(*) FROM appointments
        WHERE appointment_date = CURDATE()
    """)
    today_appointments = cursor.fetchone()[0]

    # Pending Payments Amount
    cursor.execute("""
        SELECT SUM(total_amount) FROM billing
        WHERE payment_status = 'Pending'
    """)
    pending_payments = cursor.fetchone()[0] or 0

    # Partial Payments Amount
    cursor.execute("""
        SELECT SUM(total_amount) FROM billing
        WHERE payment_status = 'Partial'
    """)
    partial_payments = cursor.fetchone()[0] or 0

    cursor.close()
    connection.close()

    return render_template(
        "dashboard.html",
        patient_count=patient_count,
        doctor_count=doctor_count,
        appointment_count=appointment_count,
        total_revenue=total_revenue,
        available_rooms=available_rooms,
        occupied_rooms=occupied_rooms,
        today_appointments=today_appointments,
        pending_payments=pending_payments,
        partial_payments=partial_payments
    )

# Patient Details Page
@app.route("/patients", methods=["GET", "POST"])
@login_required
def patients():

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        first_name = request.form["first_name"]
        last_name = request.form["last_name"]
        date_of_birth = request.form["date_of_birth"]
        gender = request.form["gender"]
        phone = request.form["phone"]
        address = request.form["address"]

        query = """
            INSERT INTO patients
            (first_name, last_name, date_of_birth, gender, phone, address)
            VALUES (%s, %s, %s, %s, %s, %s)
        """

        values = (
            first_name,
            last_name,
            date_of_birth,
            gender,
            phone,
            address
        )

        cursor.execute(query, values)
        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/patients")

    cursor.execute("SELECT * FROM patients")
    patients = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template("patients.html", patients=patients)

# Edit Patient
@app.route("/edit_patient/<int:patient_id>", methods=["GET", "POST"])
@login_required
def edit_patient(patient_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        first_name = request.form["first_name"]
        last_name = request.form["last_name"]
        date_of_birth = request.form["date_of_birth"]
        gender = request.form["gender"]
        phone = request.form["phone"]
        address = request.form["address"]

        query = """
            UPDATE patients
            SET first_name=%s,
                last_name=%s,
                date_of_birth=%s,
                gender=%s,
                phone=%s,
                address=%s
            WHERE patient_id=%s
        """

        values = (
            first_name,
            last_name,
            date_of_birth,
            gender,
            phone,
            address,
            patient_id
        )

        cursor.execute(query, values)
        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/patients")

    cursor.execute(
        "SELECT * FROM patients WHERE patient_id = %s",
        (patient_id,)
    )

    patient = cursor.fetchone()

    cursor.close()
    connection.close()

    if patient is None:
        return "Patient not found", 404

    return render_template("edit_patient.html", patient=patient)


# Delete Patient
@app.route("/delete_patient/<int:patient_id>", methods=["POST"])
@login_required
def delete_patient(patient_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute(
        "DELETE FROM patients WHERE patient_id = %s",
        (patient_id,)
    )

    connection.commit()

    cursor.close()
    connection.close()

    return redirect("/patients")


# Patient History
@app.route("/patient_history/<int:patient_id>")
@login_required
def patient_history(patient_id):

    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)

    # Get Patient Details
    cursor.execute("""
        SELECT *
        FROM patients
        WHERE patient_id = %s
    """, (patient_id,))

    patient = cursor.fetchone()

    if patient is None:
        cursor.close()
        connection.close()
        return "Patient not found", 404

    # Get Appointment History
    cursor.execute("""
        SELECT
            a.*,
            d.first_name AS doctor_first_name,
            d.last_name AS doctor_last_name
        FROM appointments a
        LEFT JOIN doctors d
            ON a.doctor_id = d.doctor_id
        WHERE a.patient_id = %s
        ORDER BY a.appointment_date DESC
    """, (patient_id,))

    appointments = cursor.fetchall()

    # Get Medical Records
    cursor.execute("""
        SELECT
            mr.*,
            d.first_name AS doctor_first_name,
            d.last_name AS doctor_last_name
        FROM medical_records mr
        LEFT JOIN doctors d
            ON mr.doctor_id = d.doctor_id
        WHERE mr.patient_id = %s
        ORDER BY mr.visit_date DESC
    """, (patient_id,))

    medical_records = cursor.fetchall()

    # Get Prescriptions
    cursor.execute("""
        SELECT
            p.*,
            mr.visit_date,
            mr.diagnosis
        FROM prescriptions p
        JOIN medical_records mr
            ON p.record_id = mr.record_id
        WHERE mr.patient_id = %s
        ORDER BY mr.visit_date DESC
    """, (patient_id,))

    prescriptions = cursor.fetchall()

    # Get Billing History
    cursor.execute("""
        SELECT *
        FROM billing
        WHERE patient_id = %s
        ORDER BY bill_date DESC
    """, (patient_id,))

    billing = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "patient_history.html",
        patient=patient,
        appointments=appointments,
        medical_records=medical_records,
        prescriptions=prescriptions,
        billing=billing
    )


# Doctor Details Page
@app.route("/doctors", methods=["GET", "POST"])
@login_required
def doctors():

    connection = get_db_connection()
    cursor = connection.cursor()

    # Add Doctor
    if request.method == "POST":

        first_name = request.form["first_name"]
        last_name = request.form["last_name"]
        specialization = request.form["specialization"]
        phone = request.form["phone"]
        department_id = request.form["department_id"]

        query = """
            INSERT INTO doctors
            (first_name, last_name, specialization, phone, department_id)
            VALUES (%s, %s, %s, %s, %s)
        """

        values = (
            first_name,
            last_name,
            specialization,
            phone,
            department_id
        )

        cursor.execute(query, values)
        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/doctors")

    # Display Doctors with Department Names
    cursor.execute("""
        SELECT d.doctor_id,
               d.first_name,
               d.last_name,
               d.specialization,
               d.phone,
               d.department_id,
               dep.department_name
        FROM doctors d
        LEFT JOIN departments dep
        ON d.department_id = dep.department_id
    """)

    doctors = cursor.fetchall()

    # Get Departments for Add Doctor Form
    cursor.execute("SELECT department_id, department_name FROM departments")
    departments = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "doctors.html",
        doctors=doctors,
        departments=departments
    )


# Edit Doctor
@app.route("/edit_doctor/<int:doctor_id>", methods=["GET", "POST"])
@login_required
def edit_doctor(doctor_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        first_name = request.form["first_name"]
        last_name = request.form["last_name"]
        specialization = request.form["specialization"]
        phone = request.form["phone"]
        department_id = request.form["department_id"]

        cursor.execute("""
            UPDATE doctors
            SET first_name = %s,
                last_name = %s,
                specialization = %s,
                phone = %s,
                department_id = %s
            WHERE doctor_id = %s
        """, (
            first_name,
            last_name,
            specialization,
            phone,
            department_id,
            doctor_id
        ))

        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/doctors")

    # Get Doctor Details
    cursor.execute("""
        SELECT doctor_id, first_name, last_name,
               specialization, phone, department_id
        FROM doctors
        WHERE doctor_id = %s
    """, (doctor_id,))

    doctor = cursor.fetchone()

    if doctor is None:
        cursor.close()
        connection.close()
        return "Doctor not found", 404

    # Get Departments
    cursor.execute("""
        SELECT department_id, department_name
        FROM departments
    """)

    departments = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "edit_doctor.html",
        doctor=doctor,
        departments=departments
    )

# Delete Doctor
@app.route("/delete_doctor/<int:doctor_id>", methods=["POST"])
@login_required
def delete_doctor(doctor_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    # Check related records
    cursor.execute("""
        SELECT
            (SELECT COUNT(*) FROM appointments
             WHERE doctor_id = %s),

            (SELECT COUNT(*) FROM medical_records
             WHERE doctor_id = %s),

            (SELECT COUNT(*) FROM admissions
             WHERE doctor_id = %s)
    """, (doctor_id, doctor_id, doctor_id))

    counts = cursor.fetchone()

    # Prevent deletion if related records exist
    if any(count > 0 for count in counts):

        cursor.close()
        connection.close()

        return """
            <h2>Cannot Delete Doctor</h2>
            <p>This doctor has related hospital records.</p>
            <a href="/doctors">Go Back to Doctors</a>
        """

    # Delete doctor if no related records exist
    cursor.execute(
        "DELETE FROM doctors WHERE doctor_id = %s",
        (doctor_id,)
    )

    connection.commit()

    cursor.close()
    connection.close()

    return redirect("/doctors")


# Departments Page
@app.route("/departments", methods=["GET", "POST"])
@login_required
def departments():

    connection = get_db_connection()
    cursor = connection.cursor()

    # Add Department
    if request.method == "POST":

        department_name = request.form["department_name"]
        description = request.form["description"]

        cursor.execute("""
            INSERT INTO departments
            (department_name, description)
            VALUES (%s, %s)
        """, (department_name, description))

        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/departments")

    # Display Departments
    cursor.execute("SELECT * FROM departments")
    department_list = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "departments.html",
        departments=department_list
    )

# Edit Department
@app.route("/edit_department/<int:department_id>", methods=["GET", "POST"])
@login_required
def edit_department(department_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        department_name = request.form["department_name"]
        description = request.form["description"]

        cursor.execute("""
            UPDATE departments
            SET department_name = %s,
                description = %s
            WHERE department_id = %s
        """, (department_name, description, department_id))

        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/departments")

    cursor.execute(
        "SELECT * FROM departments WHERE department_id = %s",
        (department_id,)
    )

    department = cursor.fetchone()

    cursor.close()
    connection.close()

    if department is None:
        return "Department not found", 404

    return render_template(
        "edit_department.html",
        department=department
    )

# Delete Department
@app.route("/delete_department/<int:department_id>", methods=["POST"])
@login_required
def delete_department(department_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    try:
        cursor.execute(
            "DELETE FROM departments WHERE department_id = %s",
            (department_id,)
        )

        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/departments")

    except IntegrityError:
        connection.rollback()

        cursor.close()
        connection.close()

        return """
        <script>
            alert("Warning! Cannot delete this department because staff members or doctors are assigned to it.");
            window.location.href = "/departments";
        </script>
        """

# Medical Records Page
@app.route("/medical_records", methods=["GET", "POST"])
@login_required
def medical_records():
    connection = get_db_connection()
    cursor = connection.cursor()

    # Add Medical Record
    if request.method == "POST":
        patient_id = request.form["patient_id"]
        doctor_id = request.form["doctor_id"]
        diagnosis = request.form["diagnosis"]
        treatment = request.form["treatment"]
        visit_date = request.form["visit_date"]
        notes = request.form["notes"]

        cursor.execute("""
            INSERT INTO medical_records
            (patient_id, doctor_id, diagnosis, treatment, visit_date, notes)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, (
            patient_id, doctor_id, diagnosis,
            treatment, visit_date, notes
        ))

        connection.commit()
        cursor.close()
        connection.close()

        return redirect("/medical_records")

    # View Medical Records
    cursor.execute("SELECT * FROM medical_records")
    medical_records = cursor.fetchall()
    columns = cursor.column_names

    # Patient Dropdown
    cursor.execute("""
        SELECT patient_id, first_name, last_name
        FROM patients
    """)
    patients = cursor.fetchall()

    # Doctor Dropdown
    cursor.execute("""
        SELECT doctor_id, first_name, last_name
        FROM doctors
    """)
    doctors = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "medical_records.html",
        medical_records=medical_records,
        columns=columns,
        patients=patients,
        doctors=doctors
    )

# Edit Medical Record
@app.route("/edit_medical_record/<int:record_id>", methods=["GET", "POST"])
@login_required
def edit_medical_record(record_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":
        patient_id = request.form["patient_id"]
        doctor_id = request.form["doctor_id"]
        diagnosis = request.form["diagnosis"]
        treatment = request.form["treatment"]
        visit_date = request.form["visit_date"]
        notes = request.form["notes"]

        cursor.execute("""
            UPDATE medical_records
            SET patient_id = %s,
                doctor_id = %s,
                diagnosis = %s,
                treatment = %s,
                visit_date = %s,
                notes = %s
            WHERE record_id = %s
        """, (
            patient_id, doctor_id, diagnosis,
            treatment, visit_date, notes, record_id
        ))

        connection.commit()
        cursor.close()
        connection.close()

        return redirect("/medical_records")

    cursor.execute("""
        SELECT record_id, patient_id, doctor_id,
               diagnosis, treatment,
               DATE_FORMAT(visit_date, '%Y-%m-%d'), notes
        FROM medical_records
        WHERE record_id = %s
    """, (record_id,))

    record = cursor.fetchone()

    if record is None:
        cursor.close()
        connection.close()
        return "Medical record not found", 404

    cursor.execute("""
        SELECT patient_id, first_name, last_name
        FROM patients
    """)
    patients = cursor.fetchall()

    cursor.execute("""
        SELECT doctor_id, first_name, last_name
        FROM doctors
    """)
    doctors = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "edit_medical_record.html",
        record=record,
        patients=patients,
        doctors=doctors
    )

# Delete Medical Record
@app.route("/delete_medical_record/<int:record_id>", methods=["POST"])
@login_required
def delete_medical_record(record_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    # Check whether prescriptions are linked
    cursor.execute(
        "SELECT COUNT(*) FROM prescriptions WHERE record_id = %s",
        (record_id,)
    )

    prescription_count = cursor.fetchone()[0]

    if prescription_count > 0:
        cursor.close()
        connection.close()

        return """
            <h2>Cannot Delete Medical Record</h2>
            <p>This medical record has linked prescriptions.</p>
            <a href="/medical_records">Go Back to Medical Records</a>
        """

    # Delete Medical Record
    cursor.execute(
        "DELETE FROM medical_records WHERE record_id = %s",
        (record_id,)
    )

    connection.commit()

    cursor.close()
    connection.close()

    return redirect("/medical_records")

# Prescriptions Page
@app.route("/prescriptions", methods=["GET", "POST"])
@login_required
def prescriptions():
    connection = get_db_connection()
    cursor = connection.cursor()

    # Add Prescription
    if request.method == "POST":
        record_id = request.form["record_id"]
        medicine_name = request.form["medicine_name"]
        dosage = request.form["dosage"]
        frequency = request.form["frequency"]
        duration = request.form["duration"]
        instructions = request.form["instructions"]

        cursor.execute("""
            INSERT INTO prescriptions
            (record_id, medicine_name, dosage, frequency, duration, instructions)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, (
            record_id, medicine_name, dosage,
            frequency, duration, instructions
        ))

        connection.commit()
        cursor.close()
        connection.close()

        return redirect("/prescriptions")

    # View Prescriptions
    cursor.execute("SELECT * FROM prescriptions")
    prescriptions = cursor.fetchall()
    columns = cursor.column_names

    # Medical Records Dropdown
    cursor.execute("""
        SELECT record_id, diagnosis, visit_date
        FROM medical_records
    """)
    records = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "prescriptions.html",
        prescriptions=prescriptions,
        columns=columns,
        records=records
    )

#edit Prescription
@app.route("/edit_prescription/<int:prescription_id>", methods=["GET", "POST"])
@login_required
def edit_prescription(prescription_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":
        record_id = request.form["record_id"]
        medicine_name = request.form["medicine_name"]
        dosage = request.form["dosage"]
        frequency = request.form["frequency"]
        duration = request.form["duration"]
        instructions = request.form["instructions"]

        cursor.execute("""
            UPDATE prescriptions
            SET record_id = %s,
                medicine_name = %s,
                dosage = %s,
                frequency = %s,
                duration = %s,
                instructions = %s
            WHERE prescription_id = %s
        """, (
            record_id, medicine_name, dosage,
            frequency, duration, instructions, prescription_id
        ))

        connection.commit()
        cursor.close()
        connection.close()
        return redirect("/prescriptions")

    cursor.execute("""
        SELECT * FROM prescriptions
        WHERE prescription_id = %s
    """, (prescription_id,))
    prescription = cursor.fetchone()

    if prescription is None:
        cursor.close()
        connection.close()
        return "Prescription not found", 404

    cursor.execute("""
        SELECT record_id, diagnosis, visit_date
        FROM medical_records
    """)
    records = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "edit_prescription.html",
        prescription=prescription,
        records=records
    )

#Delete Prescription**
@app.route("/delete_prescription/<int:prescription_id>", methods=["POST"])
@login_required
def delete_prescription(prescription_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute("""
        DELETE FROM prescriptions
        WHERE prescription_id = %s
    """, (prescription_id,))

    connection.commit()
    cursor.close()
    connection.close()

    return redirect("/prescriptions")


# Billing Page
@app.route("/billing", methods=["GET", "POST"])
@login_required
def billing():
    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        patient_id = request.form["patient_id"]
        appointment_id = request.form["appointment_id"]
        bill_date = request.form["bill_date"]
        total_amount = request.form["total_amount"]
        payment_status = request.form["payment_status"]
        payment_method = request.form["payment_method"]

        cursor.execute("""
            INSERT INTO billing
            (
                patient_id,
                appointment_id,
                bill_date,
                total_amount,
                payment_status,
                payment_method
            )
            VALUES (%s, %s, %s, %s, %s, %s)
        """, (
            patient_id,
            appointment_id,
            bill_date,
            total_amount,
            payment_status,
            payment_method
        ))

        connection.commit()
        cursor.close()
        connection.close()

        return redirect("/billing")

    # Payment Status Filter
    status_filter = request.args.get("status", "")

    # Display Billing Records
    if status_filter in ["Paid", "Pending", "Partial"]:

        cursor.execute("""
            SELECT * FROM billing
            WHERE payment_status = %s
            ORDER BY bill_date DESC
        """, (status_filter,))

    else:
        status_filter = ""

        cursor.execute("""
            SELECT * FROM billing
            ORDER BY bill_date DESC
        """)

    bills = cursor.fetchall()
    columns = cursor.column_names

    # Patient Dropdown
    cursor.execute("SELECT patient_id FROM patients")
    patients = cursor.fetchall()

    # Appointment Dropdown
    cursor.execute("SELECT appointment_id FROM appointments")
    appointments = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "billing.html",
        bills=bills,
        columns=columns,
        patients=patients,
        appointments=appointments,
        status_filter=status_filter
    )
# Edit Billing
@app.route("/edit_billing/<int:bill_id>", methods=["GET", "POST"])
@login_required
def edit_billing(bill_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        patient_id = request.form["patient_id"]
        appointment_id = request.form["appointment_id"]
        bill_date = request.form["bill_date"]
        total_amount = request.form["total_amount"]
        payment_status = request.form["payment_status"]
        payment_method = request.form["payment_method"]

        cursor.execute("""
            UPDATE billing
            SET patient_id = %s,
                appointment_id = %s,
                bill_date = %s,
                total_amount = %s,
                payment_status = %s,
                payment_method = %s
            WHERE bill_id = %s
        """, (
            patient_id,
            appointment_id,
            bill_date,
            total_amount,
            payment_status,
            payment_method,
            bill_id
        ))

        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/billing")

    cursor.execute("""
        SELECT * FROM billing
        WHERE bill_id = %s
    """, (bill_id,))

    bill = cursor.fetchone()

    cursor.execute("SELECT patient_id FROM patients")
    patients = cursor.fetchall()

    cursor.execute("SELECT appointment_id FROM appointments")
    appointments = cursor.fetchall()

    cursor.close()
    connection.close()

    if not bill:
        return "Billing record not found", 404

    return render_template(
        "edit_billing.html",
        bill=bill,
        patients=patients,
        appointments=appointments
    )


# Delete Billing
@app.route("/delete_billing/<int:bill_id>", methods=["POST"])
@login_required
def delete_billing(bill_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute("""
        DELETE FROM billing
        WHERE bill_id = %s
    """, (bill_id,))

    connection.commit()

    cursor.close()
    connection.close()

    return redirect("/billing")
    
# Admissions Page
@app.route("/admissions", methods=["GET", "POST"])
@login_required
def admissions():
    connection = get_db_connection()
    cursor = connection.cursor()

    # Add Admission
    if request.method == "POST":

        patient_id = request.form["patient_id"]
        doctor_id = request.form["doctor_id"]
        room_number = request.form["room_number"]
        admission_date = request.form["admission_date"]
        discharge_date = request.form["discharge_date"] or None
        admission_reason = request.form["admission_reason"]
        status = request.form["status"]

        cursor.execute("""
            INSERT INTO admissions
            (
                patient_id,
                doctor_id,
                room_number,
                admission_date,
                discharge_date,
                admission_reason,
                status
            )
            VALUES (%s, %s, %s, %s, %s, %s, %s)
        """, (
            patient_id,
            doctor_id,
            room_number,
            admission_date,
            discharge_date,
            admission_reason,
            status
        ))

        # Update room availability
        if status == "Admitted":
            cursor.execute("""
                UPDATE rooms
                SET room_status = 'Occupied'
                WHERE room_number = %s
            """, (room_number,))
        else:
            cursor.execute("""
                SELECT COUNT(*)
                FROM admissions
                WHERE room_number = %s
                AND status = 'Admitted'
            """, (room_number,))

            active_count = cursor.fetchone()[0]

            if active_count == 0:
                cursor.execute("""
                    UPDATE rooms
                    SET room_status = 'Available'
                    WHERE room_number = %s
                """, (room_number,))

        connection.commit()
        cursor.close()
        connection.close()

        return redirect("/admissions")

    # Display Admission Records
    cursor.execute("SELECT * FROM admissions")
    admissions = cursor.fetchall()
    columns = cursor.column_names

    # Patient Dropdown
    cursor.execute("SELECT patient_id FROM patients")
    patients = cursor.fetchall()

    # Doctor Dropdown
    cursor.execute("SELECT doctor_id FROM doctors")
    doctors = cursor.fetchall()

    # Available Room Dropdown
    cursor.execute("""
        SELECT room_number
        FROM rooms
        WHERE room_status = 'Available'
    """)
    rooms = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "admissions.html",
        admissions=admissions,
        columns=columns,
        patients=patients,
        doctors=doctors,
        rooms=rooms
    )


# Edit Admission
@app.route("/edit_admission/<int:admission_id>", methods=["GET", "POST"])
@login_required
def edit_admission(admission_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        patient_id = request.form["patient_id"]
        doctor_id = request.form["doctor_id"]
        room_number = request.form["room_number"]
        admission_date = request.form["admission_date"]
        discharge_date = request.form["discharge_date"] or None
        admission_reason = request.form["admission_reason"]
        status = request.form["status"]

        # Get old room number
        cursor.execute("""
            SELECT room_number
            FROM admissions
            WHERE admission_id = %s
        """, (admission_id,))

        old_admission = cursor.fetchone()

        if old_admission is None:
            cursor.close()
            connection.close()
            return "Admission not found", 404

        old_room = old_admission[0]

        # Update admission
        cursor.execute("""
            UPDATE admissions
            SET patient_id = %s,
                doctor_id = %s,
                room_number = %s,
                admission_date = %s,
                discharge_date = %s,
                admission_reason = %s,
                status = %s
            WHERE admission_id = %s
        """, (
            patient_id,
            doctor_id,
            room_number,
            admission_date,
            discharge_date,
            admission_reason,
            status,
            admission_id
        ))

        # Check old room availability
        cursor.execute("""
            SELECT COUNT(*)
            FROM admissions
            WHERE room_number = %s
            AND status = 'Admitted'
        """, (old_room,))

        old_room_count = cursor.fetchone()[0]

        if old_room_count == 0:
            cursor.execute("""
                UPDATE rooms
                SET room_status = 'Available'
                WHERE room_number = %s
            """, (old_room,))

        # Update new room availability
        if status == "Admitted":
            cursor.execute("""
                UPDATE rooms
                SET room_status = 'Occupied'
                WHERE room_number = %s
            """, (room_number,))
        else:
            cursor.execute("""
                SELECT COUNT(*)
                FROM admissions
                WHERE room_number = %s
                AND status = 'Admitted'
            """, (room_number,))

            new_room_count = cursor.fetchone()[0]

            if new_room_count == 0:
                cursor.execute("""
                    UPDATE rooms
                    SET room_status = 'Available'
                    WHERE room_number = %s
                """, (room_number,))

        connection.commit()
        cursor.close()
        connection.close()

        return redirect("/admissions")

    # Fetch Admission Details
    cursor.execute("""
        SELECT * FROM admissions
        WHERE admission_id = %s
    """, (admission_id,))

    admission = cursor.fetchone()

    if admission is None:
        cursor.close()
        connection.close()
        return "Admission not found", 404

    # Patient Dropdown
    cursor.execute("SELECT patient_id FROM patients")
    patients = cursor.fetchall()

    # Doctor Dropdown
    cursor.execute("SELECT doctor_id FROM doctors")
    doctors = cursor.fetchall()

    # Room Dropdown
    cursor.execute("""
        SELECT room_number
        FROM rooms
        WHERE room_status = 'Available'
           OR room_number = %s
    """, (admission[3],))

    rooms = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "edit_admission.html",
        admission=admission,
        patients=patients,
        doctors=doctors,
        rooms=rooms
    )


# Delete Admission
@app.route("/delete_admission/<int:admission_id>")
@login_required
def delete_admission(admission_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    # Get room number before deleting
    cursor.execute("""
        SELECT room_number
        FROM admissions
        WHERE admission_id = %s
    """, (admission_id,))

    admission = cursor.fetchone()

    if admission is not None:

        room_number = admission[0]

        # Delete admission
        cursor.execute("""
            DELETE FROM admissions
            WHERE admission_id = %s
        """, (admission_id,))

        # Check remaining active admissions
        cursor.execute("""
            SELECT COUNT(*)
            FROM admissions
            WHERE room_number = %s
            AND status = 'Admitted'
        """, (room_number,))

        active_admissions = cursor.fetchone()[0]

        # Make room available only if no active admission exists
        if active_admissions == 0:
            cursor.execute("""
                UPDATE rooms
                SET room_status = 'Available'
                WHERE room_number = %s
            """, (room_number,))

    connection.commit()
    cursor.close()
    connection.close()

    return redirect("/admissions")

# Rooms Page
@app.route("/rooms", methods=["GET", "POST"])
@login_required
def rooms():

    connection = get_db_connection()
    cursor = connection.cursor()

    error = None

    # Get room status filter from dashboard
    status_filter = request.args.get("status")

    # Allow only valid room statuses
    if status_filter not in ["Available", "Occupied"]:
        status_filter = None

    # Display delete warning message
    if request.args.get("error") == "linked":
        error = "This room cannot be deleted because it is linked to admission records."

    # Add Room
    if request.method == "POST":

        room_number = request.form["room_number"].strip().upper()
        room_type = request.form["room_type"]
        floor_number = request.form["floor_number"]

        # Check whether the room already exists
        cursor.execute("""
            SELECT room_status
            FROM rooms
            WHERE room_number = %s
        """, (room_number,))

        existing_room = cursor.fetchone()

        if existing_room:

            if existing_room[0] == "Occupied":
                error = f"Room {room_number} is already occupied!"
            else:
                error = f"Room {room_number} already exists!"

        else:

            cursor.execute("""
                INSERT INTO rooms
                (room_number, room_type, floor_number)
                VALUES (%s, %s, %s)
            """, (room_number, room_type, floor_number))

            connection.commit()

            cursor.close()
            connection.close()

            return redirect("/rooms")

    # Display Room Records
    if status_filter:

        cursor.execute("""
            SELECT *
            FROM rooms
            WHERE room_status = %s
        """, (status_filter,))

    else:

        cursor.execute("SELECT * FROM rooms")

    rooms = cursor.fetchall()
    columns = cursor.column_names

    cursor.close()
    connection.close()

    return render_template(
        "rooms.html",
        rooms=rooms,
        columns=columns,
        error=error
    )


# Edit Room
@app.route("/edit_room/<int:room_id>", methods=["GET", "POST"])
@login_required
def edit_room(room_id):
    
    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        room_type = request.form["room_type"]
        floor_number = request.form["floor_number"]

        cursor.execute("""
            UPDATE rooms
            SET room_type = %s,
                floor_number = %s
            WHERE room_id = %s
        """, (room_type, floor_number, room_id))

        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/rooms")

    cursor.execute("""
        SELECT *
        FROM rooms
        WHERE room_id = %s
    """, (room_id,))

    room = cursor.fetchone()

    cursor.close()
    connection.close()

    if room is None:
        return "Room not found", 404

    return render_template(
        "edit_room.html",
        room=room
    )


# Delete Room
@app.route("/delete_room/<int:room_id>")
@login_required
def delete_room(room_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    # Get Room Number
    cursor.execute("""
        SELECT room_number
        FROM rooms
        WHERE room_id = %s
    """, (room_id,))

    room = cursor.fetchone()

    if room is None:

        cursor.close()
        connection.close()

        return redirect("/rooms")

    room_number = room[0]

    # Check whether room is linked to admissions
    cursor.execute("""
        SELECT COUNT(*)
        FROM admissions
        WHERE room_number = %s
    """, (room_number,))

    admission_count = cursor.fetchone()[0]

    if admission_count > 0:

        cursor.close()
        connection.close()

        return redirect("/rooms?error=linked")

    # Delete Room
    cursor.execute("""
        DELETE FROM rooms
        WHERE room_id = %s
    """, (room_id,))

    connection.commit()

    cursor.close()
    connection.close()

    return redirect("/rooms")

# Staff Page
@app.route("/staff", methods=["GET", "POST"])
@login_required
def staff():

    connection = get_db_connection()
    cursor = connection.cursor()

    # Add Staff
    if request.method == "POST":

        first_name = request.form["first_name"]
        last_name = request.form["last_name"]
        role = request.form["role"]
        department_id = request.form.get("department_id") or None
        phone = request.form["phone"]
        email = request.form["email"]

        cursor.execute("""
            INSERT INTO staff
            (first_name, last_name, role, department_id, phone, email)
            VALUES (%s, %s, %s, %s, %s, %s)
        """, (
            first_name,
            last_name,
            role,
            department_id,
            phone,
            email
        ))

        connection.commit()

        cursor.close()
        connection.close()

        return redirect("/staff")

    # Get Department Details
    cursor.execute("""
        SELECT department_id, department_name
        FROM departments
    """)

    departments = cursor.fetchall()

    # Display Staff Records
    cursor.execute("SELECT * FROM staff")

    staff = cursor.fetchall()
    columns = cursor.column_names

    cursor.close()
    connection.close()

    return render_template(
        "staff.html",
        staff=staff,
        columns=columns,
        departments=departments
    )


# Edit Staff
@app.route("/edit_staff/<int:staff_id>", methods=["GET", "POST"])
@login_required
def edit_staff(staff_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    if request.method == "POST":

        first_name = request.form["first_name"]
        last_name = request.form["last_name"]
        role = request.form["role"]
        department_id = request.form.get("department_id") or None
        phone = request.form["phone"]
        email = request.form["email"]

        cursor.execute("""
            UPDATE staff
            SET first_name = %s,
                last_name = %s,
                role = %s,
                department_id = %s,
                phone = %s,
                email = %s
            WHERE staff_id = %s
        """, (
            first_name,
            last_name,
            role,
            department_id,
            phone,
            email,
            staff_id
        ))

        connection.commit()
        cursor.close()
        connection.close()

        return redirect("/staff")

    # Get Staff Details
    cursor.execute("""
        SELECT *
        FROM staff
        WHERE staff_id = %s
    """, (staff_id,))

    member = cursor.fetchone()

    # Get Departments
    cursor.execute("""
        SELECT department_id, department_name
        FROM departments
    """)

    departments = cursor.fetchall()

    cursor.close()
    connection.close()

    if member is None:
        return "Staff not found", 404

    return render_template(
        "edit_staff.html",
        member=member,
        departments=departments
    )

# Delete Staff
@app.route("/delete_staff/<int:staff_id>")
@login_required
def delete_staff(staff_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute(
        "DELETE FROM staff WHERE staff_id = %s",
        (staff_id,)
    )

    connection.commit()

    cursor.close()
    connection.close()

    return redirect("/staff")


# Appointments Page
@app.route("/appointments", methods=["GET", "POST"])
@login_required
def appointments():

    connection = get_db_connection()
    cursor = connection.cursor()
    error = None

    # Add Appointment
    if request.method == "POST":

        patient_id = request.form["patient_id"]
        doctor_id = request.form["doctor_id"]
        appointment_date = request.form["appointment_date"]
        appointment_time = request.form["appointment_time"]
        status = request.form["status"]

        duplicate_count = 0

        if status != "Cancelled":
            cursor.execute("""
                SELECT COUNT(*)
                FROM appointments
                WHERE doctor_id = %s
                AND appointment_date = %s
                AND appointment_time = %s
                AND status <> 'Cancelled'
            """, (doctor_id, appointment_date, appointment_time))

            duplicate_count = cursor.fetchone()[0]

        if duplicate_count > 0:
            error = "This doctor already has an appointment at this date and time!"
        else:
            cursor.execute("""
                INSERT INTO appointments
                (patient_id, doctor_id, appointment_date,
                 appointment_time, status)
                VALUES (%s, %s, %s, %s, %s)
            """, (patient_id, doctor_id, appointment_date,
                  appointment_time, status))

            connection.commit()
            cursor.close()
            connection.close()
            return redirect("/appointments")

    # Filters
    date_filter = request.args.get("date", "")
    status_filter = request.args.get("status", "")

    query = """
        SELECT
            appointments.appointment_id,
            CONCAT(patients.first_name, ' ', patients.last_name),
            CONCAT(doctors.first_name, ' ', doctors.last_name),
            doctors.specialization,
            appointments.appointment_date,
            appointments.appointment_time,
            appointments.status
        FROM appointments
        JOIN patients
            ON appointments.patient_id = patients.patient_id
        JOIN doctors
            ON appointments.doctor_id = doctors.doctor_id
        WHERE 1=1
    """

    values = []

    if date_filter:
        query += " AND appointments.appointment_date = %s"
        values.append(date_filter)

    if status_filter:
        query += " AND appointments.status = %s"
        values.append(status_filter)

    query += """
        ORDER BY appointments.appointment_date DESC,
        appointments.appointment_time
    """

    cursor.execute(query, tuple(values))
    appointment_list = cursor.fetchall()

    cursor.execute("""
        SELECT patient_id, first_name, last_name
        FROM patients ORDER BY first_name
    """)
    patients = cursor.fetchall()

    cursor.execute("""
        SELECT doctor_id, first_name, last_name, specialization
        FROM doctors ORDER BY first_name
    """)
    doctors = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "appointments.html",
        appointments=appointment_list,
        patients=patients,
        doctors=doctors,
        error=error,
        date_filter=date_filter,
        status_filter=status_filter
    )


# Edit Appointment
@app.route("/edit_appointment/<int:appointment_id>", methods=["GET", "POST"])
@login_required
def edit_appointment(appointment_id):

    connection = get_db_connection()
    cursor = connection.cursor()
    error = None

    if request.method == "POST":

        patient_id = request.form["patient_id"]
        doctor_id = request.form["doctor_id"]
        appointment_date = request.form["appointment_date"]
        appointment_time = request.form["appointment_time"]
        status = request.form["status"]

        duplicate_count = 0

        if status != "Cancelled":
            cursor.execute("""
                SELECT COUNT(*)
                FROM appointments
                WHERE doctor_id = %s
                AND appointment_date = %s
                AND appointment_time = %s
                AND status <> 'Cancelled'
                AND appointment_id <> %s
            """, (doctor_id, appointment_date, appointment_time,
                  appointment_id))

            duplicate_count = cursor.fetchone()[0]

        if duplicate_count > 0:
            error = "This doctor already has an appointment at this date and time!"
        else:
            cursor.execute("""
                UPDATE appointments
                SET patient_id = %s,
                    doctor_id = %s,
                    appointment_date = %s,
                    appointment_time = %s,
                    status = %s
                WHERE appointment_id = %s
            """, (patient_id, doctor_id, appointment_date,
                  appointment_time, status, appointment_id))

            connection.commit()
            cursor.close()
            connection.close()
            return redirect("/appointments")

    cursor.execute("""
        SELECT
            appointment_id,
            patient_id,
            doctor_id,
            DATE_FORMAT(appointment_date, '%Y-%m-%d'),
            TIME_FORMAT(appointment_time, '%H:%i'),
            status
        FROM appointments
        WHERE appointment_id = %s
    """, (appointment_id,))

    appointment = cursor.fetchone()

    if appointment is None:
        cursor.close()
        connection.close()
        return "Appointment not found", 404

    cursor.execute("""
        SELECT patient_id, first_name, last_name
        FROM patients ORDER BY first_name
    """)
    patients = cursor.fetchall()

    cursor.execute("""
        SELECT doctor_id, first_name, last_name, specialization
        FROM doctors ORDER BY first_name
    """)
    doctors = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "edit_appointment.html",
        appointment=appointment,
        patients=patients,
        doctors=doctors,
        error=error
    )


# Delete Appointment
@app.route("/delete_appointment/<int:appointment_id>", methods=["POST"])
@login_required
def delete_appointment(appointment_id):

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute("""
        SELECT COUNT(*)
        FROM billing
        WHERE appointment_id = %s
    """, (appointment_id,))

    billing_count = cursor.fetchone()[0]

    if billing_count > 0:
        cursor.close()
        connection.close()

        return """
            <h2>Cannot Delete Appointment</h2>
            <p>This appointment has a linked billing record.</p>
            <a href="/appointments">Go Back to Appointments</a>
        """

    cursor.execute("""
        DELETE FROM appointments
        WHERE appointment_id = %s
    """, (appointment_id,))

    connection.commit()
    cursor.close()
    connection.close()

    return redirect("/appointments")

# Admin Login
@app.route("/login", methods=["GET", "POST"])
def login():

    if "user_id" in session:
        return redirect("/")

    if request.method == "POST":

        username = request.form["username"]
        password = request.form["password"]

        connection = get_db_connection()
        cursor = connection.cursor()

        cursor.execute("""
            SELECT user_id, username, password, role
            FROM users
            WHERE username = %s
        """, (username,))

        user = cursor.fetchone()

        cursor.close()
        connection.close()

        if user and check_password_hash(user[2], password):
            session["user_id"] = user[0]
            session["username"] = user[1]
            session["role"] = user[3]

            return redirect("/")

        flash("Invalid username or password!")
        return redirect("/login")

    return render_template("login.html")


# Reports Page
@app.route("/reports")
@login_required
def reports():

    return render_template("reports.html")
# Patient Report
@app.route("/patient_report")
@login_required
def patient_report():

    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)

    cursor.execute("""
        SELECT *
        FROM patients
        ORDER BY patient_id ASC
    """)

    patients = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "patient_report.html",
        patients=patients
    )

# Appointment Report
@app.route("/appointment_report")
@login_required
def appointment_report():

    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)

    cursor.execute("""
        SELECT
            a.appointment_id,
            p.first_name,
            p.last_name,
            d.first_name AS doctor_first_name,
            d.last_name AS doctor_last_name,
            a.appointment_date,
            a.appointment_time,
            a.status
        FROM appointments a
        JOIN patients p ON a.patient_id = p.patient_id
        JOIN doctors d ON a.doctor_id = d.doctor_id
        ORDER BY a.appointment_id ASC
    """)

    appointments = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "appointment_report.html",
        appointments=appointments
    )

# Billing Report
@app.route("/billing_report")
@login_required
def billing_report():

    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)

    cursor.execute("""
        SELECT
            b.bill_id,
            p.first_name,
            p.last_name,
            b.appointment_id,
            b.bill_date,
            b.total_amount,
            b.payment_status,
            b.payment_method
        FROM billing b
        JOIN patients p ON b.patient_id = p.patient_id
        ORDER BY b.bill_id ASC
    """)

    bills = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "billing_report.html",
        bills=bills
    )

# Doctor Report
@app.route("/doctor_report")
@login_required
def doctor_report():

    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)

    cursor.execute("""
        SELECT
            d.doctor_id,
            d.first_name,
            d.last_name,
            d.specialization,
            d.phone,
            dep.department_name
        FROM doctors d
        LEFT JOIN departments dep
        ON d.department_id = dep.department_id
        ORDER BY d.doctor_id ASC
    """)

    doctors = cursor.fetchall()

    cursor.close()
    connection.close()

    return render_template(
        "doctor_report.html",
        doctors=doctors
    )


# ==================================
# REPORT EXPORT ROUTES
# ==================================


# Export Patient Report
@app.route("/export_patients")
@login_required
def export_patients():

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute("""
        SELECT
            patient_id,
            first_name,
            last_name,
            gender,
            date_of_birth,
            phone
        FROM patients
        ORDER BY patient_id ASC
    """)

    records = cursor.fetchall()

    cursor.close()
    connection.close()

    output = io.StringIO()
    writer = csv.writer(output)

    writer.writerow([
        "Patient ID",
        "First Name",
        "Last Name",
        "Gender",
        "Date of Birth",
        "Phone"
    ])

    writer.writerows(records)

    response = make_response(output.getvalue())
    response.headers["Content-Disposition"] = "attachment; filename=patient_report.csv"
    response.headers["Content-Type"] = "text/csv; charset=utf-8"

    return response


# Export Appointment Report
@app.route("/export_appointments")
@login_required
def export_appointments():

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute("""
        SELECT
            a.appointment_id,
            p.first_name,
            p.last_name,
            d.first_name,
            d.last_name,
            a.appointment_date,
            a.appointment_time,
            a.status
        FROM appointments a
        JOIN patients p ON a.patient_id = p.patient_id
        JOIN doctors d ON a.doctor_id = d.doctor_id
        ORDER BY a.appointment_id ASC
    """)

    records = cursor.fetchall()

    cursor.close()
    connection.close()

    output = io.StringIO()
    writer = csv.writer(output)

    writer.writerow([
        "Appointment ID",
        "Patient First Name",
        "Patient Last Name",
        "Doctor First Name",
        "Doctor Last Name",
        "Appointment Date",
        "Appointment Time",
        "Status"
    ])

    writer.writerows(records)

    response = make_response(output.getvalue())
    response.headers["Content-Disposition"] = "attachment; filename=appointment_report.csv"
    response.headers["Content-Type"] = "text/csv; charset=utf-8"

    return response


# Export Billing Report
@app.route("/export_billing")
@login_required
def export_billing():

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute("""
        SELECT
            b.bill_id,
            p.first_name,
            p.last_name,
            b.appointment_id,
            b.bill_date,
            b.total_amount,
            b.payment_status,
            b.payment_method
        FROM billing b
        JOIN patients p ON b.patient_id = p.patient_id
        ORDER BY b.bill_id ASC
    """)

    records = cursor.fetchall()

    cursor.close()
    connection.close()

    output = io.StringIO()
    writer = csv.writer(output)

    writer.writerow([
        "Bill ID",
        "Patient First Name",
        "Patient Last Name",
        "Appointment ID",
        "Bill Date",
        "Total Amount",
        "Payment Status",
        "Payment Method"
    ])

    writer.writerows(records)

    response = make_response(output.getvalue())
    response.headers["Content-Disposition"] = "attachment; filename=billing_report.csv"
    response.headers["Content-Type"] = "text/csv; charset=utf-8"

    return response


# Export Doctor Report
@app.route("/export_doctors")
@login_required
def export_doctors():

    connection = get_db_connection()
    cursor = connection.cursor()

    cursor.execute("""
        SELECT
            d.doctor_id,
            d.first_name,
            d.last_name,
            d.specialization,
            d.phone,
            dep.department_name
        FROM doctors d
        LEFT JOIN departments dep
        ON d.department_id = dep.department_id
        ORDER BY d.doctor_id ASC
    """)

    records = cursor.fetchall()

    cursor.close()
    connection.close()

    output = io.StringIO()
    writer = csv.writer(output)

    writer.writerow([
        "Doctor ID",
        "First Name",
        "Last Name",
        "Specialization",
        "Phone",
        "Department"
    ])

    writer.writerows(records)

    response = make_response(output.getvalue())
    response.headers["Content-Disposition"] = "attachment; filename=doctor_report.csv"
    response.headers["Content-Type"] = "text/csv; charset=utf-8"

    return response

    
# Admin Logout
@app.route("/logout")
@login_required
def logout():

    session.clear()

    flash("You have been logged out successfully!")

    return redirect("/login")

if __name__ == "__main__":
    app.run(debug=True)