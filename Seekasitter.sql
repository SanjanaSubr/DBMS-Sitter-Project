

-------------------- CUSTOMER ------------------------------
--Home Page Query in --> (FirstPage.php) Just HTML

--------------------1 Customer Login (loginhand.php) ------------------------------

// Get the email and password from the form
      $email = trim($_POST["email"]);
      $pass_word = trim($_POST["password"]);

      // Connect to the database
      $servername = "localhost";
      $username = "root";
      $password = "";
      $dbname = "FinalProject";

      $conn = new mysqli($servername, $username, $password, $dbname);
      // Check connection
      if ($conn->connect_error) {
        die("Connection failed: " . $conn->connect_error);
      }
-- Prepare the SQL statement

      $sql = "SELECT count(*) FROM Customer WHERE trim(Email)='$email' AND trim(Password)='$pass_word'";

      //var_dump($sql);
      $result = $conn->query($sql);

      if ($result->num_rows == 1) {
        $row = $result->fetch_assoc();

        $sql = "SELECT Cus_ID,Name,Address FROM Customer WHERE Email = ?";
        $stmt = mysqli_prepare($conn, $sql);
        mysqli_stmt_bind_param($stmt, "s", $email);
        mysqli_stmt_execute($stmt);
        $result = mysqli_stmt_get_result($stmt);

        // Fetch the result row as an associative array
        $row = mysqli_fetch_assoc($result);

        // Set the customer ID in the session variable
        $_SESSION['Cus_ID'] = $row['Cus_ID'];
        $_SESSION['Name'] = $row['Name'];
        $_SESSION['Address'] = $row['Adress'];

        header('Location: services.php');
            exit;
      }
      // Close the statement and the connection
      $stmt->close();
      $conn->close();
    }

--------------------2 Customer Signup (signup2.php) ------------------------------
// Connect to the database
$host = "localhost";
$username = "root";
$password = "";
$dbname = "FinalProject";

// Connect to the MySQL database
$conn = mysqli_connect($host, $username, $password, $dbname);

// Check if the connection was successful
if (!$conn) {
    die('Connection failed: ' . mysqli_connect_error());
}

// Retrieve the form data
$name = mysqli_real_escape_string($conn, $_POST['name']);
$email = mysqli_real_escape_string($conn, $_POST['email']);
$password = mysqli_real_escape_string($conn, $_POST['password']);
$gender = mysqli_real_escape_string($conn, $_POST['gender']);
$dob = mysqli_real_escape_string($conn, $_POST['dob']);
$province = mysqli_real_escape_string($conn, $_POST['province']);
$address = mysqli_real_escape_string($conn, $_POST['address']);
$phone = mysqli_real_escape_string($conn, $_POST['phone']);

-- Insert the customer data into the database
$sql = "INSERT INTO Customer (Name, Email, Password, Gender, DateOfBirth, Province, Address, Phone) VALUES ('$name', '$email', '$password', '$gender', '$dob', '$province', '$address', '$phone')";

if (mysqli_query($conn, $sql)) {
    echo 'Customer signup successful! ADDED TO TABLE';
} else {
    echo 'Error: ' . mysqli_error($conn);
}

// Close the database connection
mysqli_close($conn);
?>

--------------------3 Services Information Page (services.php) ------------------------------
session_start();

$host = "localhost";
$username = "root";
$password = "";
$dbname = "FinalProject";
$conn = mysqli_connect($host, $username, $password, $dbname);
if (!$conn) {
	die("Connection failed: " . mysqli_connect_error());
}

if (!isset($_SESSION['Cus_ID'])) {
  // user is not logged in, redirect to login page
  header('Location: login.php');
  exit;
}

-- get the appointments for the patient
$Cus_ID = $_SESSION['Cus_ID'];
$cus_Name = $_SESSION['Name'];
if(isset($pdo)) {
  $stmt = $pdo->prepare("SELECT * FROM Customer WHERE Cus_ID = :Cus_ID");
  $stmt->bindParam(":Cus_ID", $Cus_ID);
  $stmt->execute();
  $Cus = $stmt->fetch(PDO::FETCH_ASSOC);
}

--------------------4-8 Bookings for any of the 4 (bookbabysitter1.php) ------------------------------
--All 4 are form pages conversing over just html



-------------------- 9 Select Sitter Page (babysitter.php) ------------------------------
// babySitter.php
// Retrieve selected date from form submission
$date = $_POST['date'];
$service=$_POST['service_type'];

// Convert date format from ddmmyyyy to yyyymmdd
$converted_date = date('Y-m-d', strtotime($date));

// Connect to database
$db = mysqli_connect("localhost", "root", "", "FinalProject");

// Get customer ID from session
$cus_ID = $_SESSION['Cus_ID'];

--Get customer address from database
$query = "SELECT Address FROM Customer WHERE Cus_ID = '$cus_ID'";
$result = mysqli_query($db, $query);
$row = mysqli_fetch_assoc($result);
$address = $row['Address'];

--Query database for available staff on selected date
$query = "SELECT * FROM Staff WHERE EXISTS (SELECT * FROM availability WHERE availability.staff_ID = Staff.Staff_ID AND availability.available_date = '$date')";
$result = mysqli_query($db, $query);

// Display list of available staff
if (mysqli_num_rows($result) > 0) {
  echo '<form method="POST" action="Confirm_Booking.php">';
  while ($row = mysqli_fetch_assoc($result)) {
    $staff_id = $row['Staff_ID'];
    $staff_Name = $row['Name'];
    echo '<input type="radio" id="Staff' . $staff_id . '" name="staff_ID" value="' . $staff_id . '" required>';
    echo '<label for="Staff' . $staff_id . '">' . $row['Name'] . ', ID: ' . $staff_id . ' (' . $service . ')</label><br>';
  }
  echo '<input type="hidden" name="date" value="' . $date . '">';
  echo '<input type="hidden" name="address" value="' . $address . '">';
  echo '<input type="hidden" name="service_type" value="' . $service . '">';
  echo '<input type="hidden" name="staffName" value="' . $staff_Name . '">';
  echo '<button type="submit">Book now</button>';
  echo '</form>';
} else {
  echo 'Sorry, no staff are available on that date.';
}

// Close database connection
mysqli_close($db);
?>

-------------------- 10 Confirmation of Booking Page (Confirm_Booking.php) ------------------------------
session_start();
    // Retrieve selected staff and date from form submission
    $staff_id = $_POST['staff_ID'];
    $date = $_POST['date'];
    $service = $_POST['service_type'];
    $staff_Name = $_POST['staffName'];

    // Convert date format from ddmmyyyy to yyyymmdd
    $converted_date = date('Y-m-d', strtotime($date));

    // Connect to database
    $db = mysqli_connect('localhost', 'root', '', 'FinalProject');

    --Fetch customer address from Customer table
    $cus_ID = $_SESSION['Cus_ID'];

    $query = "SELECT Address FROM Customer WHERE Cus_ID = '$cus_ID'";
    $result = mysqli_query($db, $query);
    $row = mysqli_fetch_assoc($result);
    $address = $row['Address'];

    $query5 = "SELECT Phone FROM Staff WHERE Staff_ID = '$staff_id'";
    $result5 = mysqli_query($db, $query5);
    $row5 = mysqli_fetch_assoc($result5);
    $phoneStaff = $row5['Phone'];


    $query3 = "SELECT * FROM availability";
    $result2  = mysqli_query($db, $query3);

    /*if (mysqli_num_rows($result2) > 0) {
      echo "<table>";
      echo "<tr><th>Staff ID</th><th>Available Date</th></tr>";
      while ($row = mysqli_fetch_assoc($result2)) {
        echo "<tr><td>".$row['staff_ID']."</td><td>".$row['available_date']."</td></tr>";
      }
      echo "</table>";
    } else {
      echo "No records found";
    }*/

    $query = "INSERT INTO Appointment (Cus_ID, staff_ID, Address, booking_date, Status, ServiceType) VALUES ('$cus_ID', '$staff_id', '$address', '$date', 'Booked', '$service')";
    mysqli_query($db, $query);

    // Delete booking from availability table
    $query2 = "DELETE FROM availability WHERE staff_ID = '$staff_id' AND available_date = '$date'";
    mysqli_query($db, $query2);

    // Close database connection
    mysqli_close($db);

    // Display booking confirmation message
    echo '<h3 style="text-align:center;">Booking confirmed for '.$service.'. Staff ID is ' . $staff_id .'- Name of staff - ' .$staff_Name.' for ' . $date . '</h3>';
    echo '<h3 style="text-align:center;">Please Call staff at number '.$phoneStaff.'</h3>';
    ?>

<button style="display: block; margin: auto;" onclick="window.location.href = 'services.php';">Go to Services</button>
  </body>
</html>

-------------------- 11 From Account Check Bookings (cusProfile.php) ------------------------------
// Check if customer is logged in
  if (isset($_SESSION['Cus_ID'])) {
    // Connect to database
    $db = mysqli_connect("localhost", "root", "", "FinalProject");

    // Get customer details from database
    $cus_ID = $_SESSION['Cus_ID'];
    $query = "SELECT * FROM Customer WHERE Cus_ID = '$cus_ID'";
    $result = mysqli_query($db, $query);
    $row = mysqli_fetch_assoc($result);
    $name = $row['Name'];
    $email = $row['Email'];
    $address = $row['Address'];
    $phone = $row['Phone'];

    // Display customer details
    echo '<p>Name: ' . $name . '</p>';
    echo '<p>Email: ' . $email . '</p>';
    echo '<p>Address: ' . $address . '</p>';
    echo '<p>Phone: '. $phone. '</p>';

    // Display edit profile button
    echo '<button onclick="window.location.href=\'EditCusProfile.php\'">Edit Profile</button>';
    echo '<button onclick="window.location.href=\'previous_bookings.php?app_ID=' . $app_ID . '\'">Previous Bookings</button>';
    echo "<p>You have the following bookings upcoming:</p>";
    

    // Get upcoming appointments from database
    $query = "SELECT * FROM Appointment WHERE Cus_ID = '$cus_ID' AND booking_date >= CURDATE()";
    $result = mysqli_query($db, $query);

    // Display upcoming appointments
    echo '<h3>Upcoming Appointments</h3>';
    if (mysqli_num_rows($result) > 0) {
      while ($row = mysqli_fetch_assoc($result)) {
        $app_ID = $row['Appoint_ID'];
        $staff_ID = $row['staff_ID'];
        $appointment_date = $row['booking_date'];
        $service = $row['ServiceType'];

       

        // Get staff details from database
        $query = "SELECT * FROM Staff WHERE Staff_ID = '$staff_ID'";
        $staff_result = mysqli_query($db, $query);
        $staff_row = mysqli_fetch_assoc($staff_result);
        $staff_name = $staff_row['Name'];

        // Display appointment details
        echo '<p>Staff: ' . $staff_name . '</p>';
        echo '<p>Date: ' . $appointment_date . '</p>';
        echo '<p>Service Type: '. $service . '</p>';
       

        // Display cancel appointment button
        echo '<button onclick="window.location.href=\'cancel_appointment.php?app_ID=' . $app_ID . '\'">Cancel Appointment</button>';
        //echo '<form method="POST" action="cancel_appointment.php">';
        //echo '<input type="hidden" name="app_ID" value="' . $app_ID . '">';
        //echo '<input type="hidden" name="address" value="' . $address . '">';
        //echo '<input type="hidden" name="service_type" value="' . $service . '">';
        //echo '<input type="hidden" name="staffName" value="' . $staff_Name . '">';
        //echo '<button type="submit">Cancel Appointment</button>';
        //echo '</form>';
      }
    } else {
      echo '<p>No upcoming appointments</p>';
    }

    // Close database connection
    mysqli_close($db);
  } else {
    echo '<p>Please login to view your profile</p>';
  }
  ?>
</body>
</html>

-------------------- 12 Customer Edit Profile (EditCusProfile.php) ------------------------------
session_start();
?>
<!DOCTYPE html>
<html>
<head>
	<title>Edit Profile</title>
</head>
<body>
	<h1>Edit Profile</h1>
	<?php
	// Connect to database
	$db = mysqli_connect("localhost", "root", "", "FinalProject");

	// Get customer ID from session
	$cus_ID = $_SESSION['Cus_ID'];

	// Retrieve customer data from database
	$query = "SELECT * FROM Customer WHERE Cus_ID = '$cus_ID'";
	$result = mysqli_query($db, $query);
	$row = mysqli_fetch_assoc($result);
	$name = $row['Name'];
	$phone = $row['Phone'];
	$email = $row['Email'];
	$address = $row['Address'];

	// Close database connection
	mysqli_close($db);
	?>

	<form method="POST" action="update_profile.php">
		<label for="name">Name:</label>
		<input type="text" id="name" name="name" value="<?php echo $name; ?>" required><br>

		<label for="phone">Phone Number:</label>
		<input type="tel" id="phone" name="phone" value="<?php echo $phone; ?>" required><br>

		<label for="email">Email:</label>
		<input type="email" id="email" name="email" value="<?php echo $email; ?>" required><br>

		<label for="address">Address:</label>
		<input type="text" id="address" name="address" value="<?php echo $address; ?>" required><br>

		<button type="submit" name = "update">Update Profile</button>
	</form>

	<a href="CusProfile.php">Cancel</a>
</body>
</html>


-------------------- 13  Cancel a Booking (CusProfile.php) ------------------------------
// Connect to database
$db = mysqli_connect("localhost", "root", "", "FinalProject");

// Get customer ID from session
$cus_ID = $_SESSION['Cus_ID'];

// Get appointment ID from GET request
$app_ID = $_GET['app_ID'];

echo "The appointment ID being cancelled is: ".$app_ID." ";

// Check if appointment belongs to customer
$query = "SELECT * FROM Appointment WHERE Appoint_ID = '$app_ID' AND Cus_ID = '$cus_ID'";
$result = mysqli_query($db, $query);

if (mysqli_num_rows($result) == 1) {
    // Get the appointment details
    $query = "SELECT * FROM Appointment WHERE Appoint_ID = '$app_ID'";
    $result = mysqli_query($db, $query);
    $row = mysqli_fetch_assoc($result);
  
    // Insert the appointment date back to availability table
    $date = $row['booking_date'];
    $staff_id = $row['staff_ID'];
    
    $query = "INSERT IGNORE INTO availability (available_date, staff_ID) VALUES ('$date', '$staff_id')";
    mysqli_query($db, $query);

    echo " on ". $date;
    $query2 = "UPDATE Appointment SET Status = 'Cancelled' WHERE Appoint_ID = '$app_ID'";
    mysqli_query($db, $query2);
    
    // Insert into previous bookings table with status Cancelled
    $query = "INSERT INTO previousbookings (Cus_ID, Staff_ID, appointment_date, PB_status) SELECT Cus_ID, staff_ID, booking_date, 'Cancelled' FROM Appointment WHERE Appoint_ID = '$app_ID'";
    mysqli_query($db, $query);
    // Delete from appointment table
    $query = "DELETE FROM Appointment WHERE Appoint_ID = '$app_ID'";
    mysqli_query($db, $query);
    // Display confirmation message
    echo '<p>Appointment cancelled successfully.</p>';
} else {
  // Display error message
  echo '<p>You are not authorized to cancel this appointment.</p>';
}

// Close database connection
mysqli_close($db);
?>

-------------------- SITTERS ------------------------------
--Home Page Query in --> (FirstPage.php) Just HTML

--------------------14 Sitter Login (Stafflogin.php) ------------------------------
<?php

session_start();
// Start the session
$servername = "localhost";
$username = "root";
$password = "";
$dbname = "FinalProject";

$conn = mysqli_connect($servername, $username, $password, $dbname);

// Include config file

// Define variables and initialize with empty values
$email = $password = "";
$email_err = $password_err = "";

// Processing form data when form is submitted
if ($_SERVER["REQUEST_METHOD"] == "POST") {

    // Check if email is empty
    if (empty(trim($_POST["email"]))) {
        $email_err = "Please enter your email.";
    } else {
        $email = trim($_POST["email"]);
    }

    // Check if password is empty
    if (empty(trim($_POST["password"]))) {
        $password_err = "Please enter your password.";
    } else {
        $password = trim($_POST["password"]);
    }

    // Validate credentials
    if (empty($email_err) && empty($password_err)) {
        // Prepare a select statement
        $sql = "SELECT id, email, password FROM customer WHERE email = ?";

        if ($stmt = mysqli_prepare($link, $sql)) {
            // Bind variables to the prepared statement as parameters
            mysqli_stmt_bind_param($stmt, "s", $param_email);

            // Set parameters
            $param_email = $email;

            // Attempt to execute the prepared statement
            if (mysqli_stmt_execute($stmt)) {
                // Store result
                mysqli_stmt_store_result($stmt);

                // Check if email exists, if yes then verify password
                if (mysqli_stmt_num_rows($stmt) == 1) {
                    // Bind result variables
                    mysqli_stmt_bind_result($stmt, $id, $email, $hashed_password);
                    if (mysqli_stmt_fetch($stmt)) {
                        if (password_verify($password, $hashed_password)) {
                            // Password is correct, so start a new session
                            session_start();

                            // Store data in session variables
                            $_SESSION["loggedin"] = true;
                            $_SESSION["id"] = $id;
                            $_SESSION["email"] = $email;

                            // Redirect user to home page
                            header("location: home.php");
                        } else {
                            // Display an error message if password is not valid
                            $password_err = "The password you entered is not valid.";
                        }
                    }
                } else {
                    --Display an error message if email doesn't exist
                    $email_err = "No account found with that email.";
               

--------------------15 Sitter Bookings (sitterbookings.php) ------------------------------
<?php
session_start();

$db = mysqli_connect('localhost', 'root', '', 'FinalProject');
// Check if user is signed in as sitter
if (!isset($_SESSION['Staff_ID'])) {
  header('Location: FirstPage.php');
  exit();
}

$staffID = $_SESSION['Staff_ID'];
--Retrieve upcoming bookings for the currently logged-in staff member
$query = "SELECT Appointment.Appoint_ID, Appointment.Cus_ID as cusID, Appointment.staff_ID as staffID, Customer.Name AS CustomerName, Staff.Name AS StaffName, Appointment.booking_date, Appointment.ServiceType, Appointment.Status 
FROM Appointment 
JOIN Staff ON Appointment.staff_ID = Staff.Staff_ID 
JOIN Customer ON Appointment.Cus_ID = Customer.Cus_ID 
WHERE Appointment.staff_ID = '$staffID' AND Appointment.booking_date > NOW()";

$result = mysqli_query($db, $query);

// Retrieve previous bookings for the currently logged-in staff member
$query2 = "SELECT * FROM previousbookings WHERE Staff_ID = '$staffID'";

$result2 = mysqli_query($db, $query2);

echo '<p>Upcoming bookings</p>';

// Check if any upcoming bookings were found
if (mysqli_num_rows($result) > 0) {
  // Display the upcoming bookings in a table
  echo "<table>";
  echo "<tr><th>Booking ID</th><th>Customer ID</th><th>Customer Name</th><th>Staff ID</th><th>Staff Name</th><th>Date</th><th>Status</th><th>Service Type</th></tr>";
  while ($row = mysqli_fetch_assoc($result)) {
    echo "<tr>";
    echo "<td>" . $row["Appoint_ID"] . "</td>";
    echo "<td>" . $row["cusID"] . "</td>";
    echo "<td>" . $row["CustomerName"] . "</td>";
    echo "<td>" . $row["staffID"] . "</td>";
    echo "<td>" . $row["StaffName"] . "</td>";
    echo "<td>" . $row["booking_date"] . "</td>";
    echo "<td>" . $row["Status"] . "</td>";
    echo "<td>" . $row["ServiceType"] . "</td>";
    echo "</tr>";
  }
  echo "</table>";
} else {
  // No upcoming bookings found for the currently logged-in staff member
  echo "No upcoming bookings found.";
}

echo '<p>Previous Bookings</p>';

// Check if any previous bookings were found
if (mysqli_num_rows($result2) > 0) {
  // Display the previous bookings in a table
  echo "<table>";
  echo "<tr><th>Booking ID</th><th>Customer ID</th><th>Staff ID</th><th>Date</th><th>Status</th></tr>";
  while ($row = mysqli_fetch_assoc($result2)) {
    echo "<tr>";
    echo "<td>" . $row["PB_id"] . "</td>";
    echo "<td>" . $row["Cus_ID"] . "</td>";
    echo "<td>" . $row["Staff_ID"] . "</td>";
    echo "<td>" . $row["appointment_date"] . "</td>";
    echo "<td>" . $row["PB_status"] . "</td>";
    echo "</tr>";
  }
  echo "</table>";
} else {
  // No previous bookings found for the currently logged-in staff member
  echo "No previous bookings found.";
}
  // Close the database connection
  mysqli_close($db);
?>

--------------------16 Adding/Updating Free time for Bookings (bookings.php) ------------------------------
session_start();
$db = mysqli_connect('localhost', 'root', '', 'FinalProject');

--Check if user is signed in as admin
if (!isset($_SESSION['Admin_id'])) {
  header('Location: FirstPage.php');
  exit();
}
$query = "SELECT Appointment.Appoint_ID, Appointment.Cus_ID as cusID, Appointment.staff_ID as staffID, Customer.Name AS CustomerName, Staff.Name AS StaffName, Appointment.booking_date, Appointment.ServiceType, Appointment.Status 
FROM Appointment 
JOIN Staff ON Appointment.staff_ID = Staff.Staff_ID 
JOIN Customer ON Appointment.Cus_ID = Customer.Cus_ID 
WHERE Appointment.booking_date > NOW()";

  $result = mysqli_query($db, $query);
$query2 = "SELECT * FROM previousbookings";
$result2 = mysqli_query($db, $query2);
echo'<p></p>';
echo '<p> Upcoming bookings</p>';
  // Check if any bookings were found
  if (mysqli_num_rows($result) > 0) {
    // Display the bookings in a table
    echo "<table>";
    echo "<tr><th>Booking ID</th><th>Customer ID</th><th>Customer Name</th><th>Staff ID</th><th>Staff Name</th><th>Date</th><th>Status</th><th>Service Type</th></tr>";
    while ($row = mysqli_fetch_assoc($result)) {
      echo "<tr>";
      echo "<td>" . $row["Appoint_ID"] . "</td>";
      echo "<td>" . $row["cusID"] . "</td>";
      echo "<td>" . $row["CustomerName"] . "</td>";
      echo "<td>" . $row["staffID"] . "</td>";
      echo "<td>" . $row["StaffName"] . "</td>";
      echo "<td>" . $row["booking_date"] . "</td>";
      echo "<td>" . $row["Status"] . "</td>";
      echo "<td>" . $row["ServiceType"] . "</td>";
      echo "</tr>";
    }
    echo "</table>";
  } else {
    // No bookings found
    echo "No bookings found.";
  }
  echo'<p></p>';
  echo '<p> Previous Bookings</p>';
  // Check if any bookings were found
  if (mysqli_num_rows($result2) > 0) {
    // Display the bookings in a table
    echo "<table>";
    echo "<tr><th>Booking ID</th><th>Customer ID</th><th>Staff ID</th><th>Date</th><th>Status</th></tr>";
    while ($row = mysqli_fetch_assoc($result2)) {
      echo "<tr>";
      echo "<td>" . $row["PB_id"] . "</td>";
      echo "<td>" . $row["Cus_ID"] . "</td>";
      echo "<td>" . $row["Staff_ID"] . "</td>";
      echo "<td>" . $row["appointment_date"] . "</td>";
      echo "<td>" . $row["PB_status"] . "</td>";
      echo "</tr>";
    }
    echo "</table>";
  } else {
    // No bookings found
    echo "No bookings found.";
  }
  // Close the database connection
  mysqli_close($db);


?>
<div class="text-center text-lg-start mt-1 pt-2">
              
              <button type="button" class="btn btn-primary btn-lg" style="padding-left: 2.5rem; padding-right: 2.5rem;" onclick="window.location.href ='admin_addstaff.php'">Add Staff</button>
            </div>


-------------------- ADMIN --------------------
--Home Page Query in --> (FirstPage.php) Just HTML

--------------------17 Admin Login (AdminLogin.php) ------------------------------
<?php
session_start();
?>
<!DOCTYPE html>
<html>
  <!-- Latest compiled and minified CSS -->
<link rel="stylesheet" href="https://maxcdn.bootstrapcdn.com/bootstrap/4.4.1/css/bootstrap.min.css">

<!-- Latest compiled JavaScript -->
<script src="https://maxcdn.bootstrapcdn.com/bootstrap/4.4.1/js/bootstrap.min.js"></script>

<nav class="navbar navbar-expand-lg navbar-primary bg-primary" style="color: white;">
  <a class="navbar-brand" href="#" style="color: white;">Seek-A-Sitter</a>
  <button class="navbar-toggler" type="button" data-toggle="collapse" data-target="#navbarNav" aria-controls="navbarNav" aria-expanded="false" aria-label="Toggle navigation">
    <span class="navbar-toggler-icon" style="color: white;"></span>
  </button>
  <div class="collapse navbar-collapse" id="navbarNav">
    <ul class="navbar-nav mr-auto">
      
      <li class="nav-item">
        <a class="nav-link" href="pricing.php" style="color: white;">Pricing</a>
      </li>
      <li class="nav-item">
        <a class="nav-link" href="services.php" style="color: white;">Services</a>
      </li>
      <li class="nav-item">
        <a class="nav-link" href="help.php" style="color: white;">Help</a>
      </li>
    </ul>
    <ul class="navbar-nav">
      <li class="nav-item">
        <a class="nav-link" href="accounts.php">
          <img src="accountnav.png" alt="Account">
        </a>
      </li>
    </ul>
  </div>
</nav>

<section class="vh-100">
  <div class="container-fluid h-custom">
    <div class="row d-flex justify-content-center align-items-center h-100">
      <div class="col-md-9 col-lg-6 col-xl-5">
        <img src="sitterlogo.png"
          class="img-fluid" alt="Sample image">
        </div>
        
      <div class="col-md-8 col-lg-6 col-xl-4 offset-xl-1">
        <h2 class="text-center">Admin Login</h2>
        <form method = "POST" action = "adminloginhand.php">
            <div class="d-flex flex-row align-items-center justify-content-center justify-content-lg-start">
                 </div>
  <!-- Email input -->
             <div class="form-outline mb-4">
                <input type="email" id="email" name="email" class="form-control form-control-lg" placeholder="Enter a valid email address" required />
                <label class="form-label" for="form3Example3">Email address</label>
            </div>

  <!-- Password input -->
             <div class="form-outline mb-3">
                <input type="password" id="password" name="password" class="form-control form-control-lg" placeholder="Enter password" required />
                <label class="form-label" for="form3Example4">Password</label>
            </div>

            <div class="d-flex justify-content-between align-items-center">
    <!-- Checkbox -->
            <div class="form-check mb-0">

            <div class="text-center text-lg-start mt-1 pt-2">
              <input type="submit" class="btn btn-primary" name="adminloginhand.php" value="login">
            </div>


--------------------18 Check Bookings (bookings.php) ------------------------------
session_start();
$db = mysqli_connect('localhost', 'root', '', 'FinalProject');

--Check if user is signed in as admin
if (!isset($_SESSION['Admin_id'])) {
  header('Location: FirstPage.php');
  exit();
}
$query = "SELECT Appointment.Appoint_ID, Appointment.Cus_ID as cusID, Appointment.staff_ID as staffID, Customer.Name AS CustomerName, Staff.Name AS StaffName, Appointment.booking_date, Appointment.ServiceType, Appointment.Status 
FROM Appointment 
JOIN Staff ON Appointment.staff_ID = Staff.Staff_ID 
JOIN Customer ON Appointment.Cus_ID = Customer.Cus_ID 
WHERE Appointment.booking_date > NOW()";

  $result = mysqli_query($db, $query);
$query2 = "SELECT * FROM previousbookings";
$result2 = mysqli_query($db, $query2);
echo'<p></p>';
echo '<p> Upcoming bookings</p>';
  // Check if any bookings were found
  if (mysqli_num_rows($result) > 0) {
    // Display the bookings in a table
    echo "<table>";
    echo "<tr><th>Booking ID</th><th>Customer ID</th><th>Customer Name</th><th>Staff ID</th><th>Staff Name</th><th>Date</th><th>Status</th><th>Service Type</th></tr>";
    while ($row = mysqli_fetch_assoc($result)) {
      echo "<tr>";
      echo "<td>" . $row["Appoint_ID"] . "</td>";
      echo "<td>" . $row["cusID"] . "</td>";
      echo "<td>" . $row["CustomerName"] . "</td>";
      echo "<td>" . $row["staffID"] . "</td>";
      echo "<td>" . $row["StaffName"] . "</td>";
      echo "<td>" . $row["booking_date"] . "</td>";
      echo "<td>" . $row["Status"] . "</td>";
      echo "<td>" . $row["ServiceType"] . "</td>";
      echo "</tr>";
    }
    echo "</table>";
  } else {
    // No bookings found
    echo "No bookings found.";
  }
  echo'<p></p>';
  echo '<p> Previous Bookings</p>';
  // Check if any bookings were found
  if (mysqli_num_rows($result2) > 0) {
    // Display the bookings in a table
    echo "<table>";
    echo "<tr><th>Booking ID</th><th>Customer ID</th><th>Staff ID</th><th>Date</th><th>Status</th></tr>";
    while ($row = mysqli_fetch_assoc($result2)) {
      echo "<tr>";
      echo "<td>" . $row["PB_id"] . "</td>";
      echo "<td>" . $row["Cus_ID"] . "</td>";
      echo "<td>" . $row["Staff_ID"] . "</td>";
      echo "<td>" . $row["appointment_date"] . "</td>";
      echo "<td>" . $row["PB_status"] . "</td>";
      echo "</tr>";
    }
    echo "</table>";
  } else {
    // No bookings found
    echo "No bookings found.";
  }
  // Close the database connection
  mysqli_close($db);


?>
<div class="text-center text-lg-start mt-1 pt-2">
              
              <button type="button" class="btn btn-primary btn-lg" style="padding-left: 2.5rem; padding-right: 2.5rem;" onclick="window.location.href ='admin_addstaff.php'">Add Staff</button>
            </div>



--------------------19 Adding New staff members (admin_addstaff.php) ------------------------------
---Html Form---

