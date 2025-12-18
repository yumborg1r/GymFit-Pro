<?php
use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

$phpmailer_path = __DIR__ . '/PHPMailer/src/';

if (file_exists($phpmailer_path . 'PHPMailer.php')) {
    require $phpmailer_path . 'Exception.php';
    require $phpmailer_path . 'PHPMailer.php';
    require $phpmailer_path . 'SMTP.php';
}

class Mailer {
    // SMTP Configuration
    private $host = 'smtp.gmail.com';
    private $port = 587;
    private $username = 'flores.juanmiguel0819@gmail.com';
    private $password = 'ldga ekdg cxmq kzmq';
    private $from_name = 'GymFit Pro';
    
    public function sendEmail($to_email, $to_name, $subject, $body, $is_html = true) {
        if (!class_exists('PHPMailer\PHPMailer\PHPMailer')) {
            error_log("PHPMailer library not found in " . __DIR__ . "/PHPMailer/");
            return false;
        }

        $mail = new PHPMailer(true);

        try {
            // Server settings
            $mail->isSMTP();
            $mail->Host       = $this->host;
            $mail->SMTPAuth   = true;
            $mail->Username   = $this->username;
            $mail->Password   = $this->password;
            $mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
            $mail->Port       = $this->port;

            // Recipients
            $mail->setFrom($this->username, $this->from_name);
            $mail->addAddress($to_email, $to_name);

            // Content
            $mail->isHTML($is_html);
            $mail->Subject = $subject;
            $mail->Body    = $body;

            $mail->send();
            return true;
        } catch (Exception $e) {
            error_log("Mailer Error: {$mail->ErrorInfo}");
            return false;
        }
    }

    public function sendWelcomeEmail($to_email, $to_name) {
        $subject = "Welcome to GymFit Pro!";
        $body = "
            <h2>Hello, {$to_name}!</h2>
            <p>Thank you for joining <strong>GymFit Pro</strong>. We are excited to help you achieve your fitness goals.</p>
            <p>You can now log in to your dashboard to book coaches, track your progress, and view your workout plans.</p>
            <br>
            <p>Best regards,<br>The GymFit Pro Team</p>
        ";
        return $this->sendEmail($to_email, $to_name, $subject, $body);
    }

    public function sendBookingNotification($to_email, $to_name, $booking_details) {
        $subject = "Booking Confirmation - GymFit Pro";
        $body = "
            <h2>Booking Confirmation</h2>
            <p>Hi {$to_name},</p>
            <p>Your booking with coach <strong>{$booking_details['coach_name']}</strong> has been received.</p>
            <ul>
                <li><strong>Date:</strong> {$booking_details['date']}</li>
                <li><strong>Time:</strong> {$booking_details['time']}</li>
            </ul>
            <p>Status: <strong>Pending Approval</strong></p>
            <p>We will notify you once the status is updated.</p>
        ";
        return $this->sendEmail($to_email, $to_name, $subject, $body);
    }

    public function sendSubscriptionApproval($to_email, $to_name, $plan_name) {
        $subject = "Subscription Approved - GymFit Pro";
        $body = "
            <h2>Subscription Active!</h2>
            <p>Hi {$to_name},</p>
            <p>Your subscription to the <strong>{$plan_name}</strong> plan has been approved and is now active.</p>
            <p>Enjoy your premium access and let's get fit!</p>
        ";
        return $this->sendEmail($to_email, $to_name, $subject, $body);
    }
}
