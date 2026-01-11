public class SimpleEmailTest {
    public static void sendTestEmail() {
        try {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
           mail.setToAddresses(new String[] { UserInfo.getUserEmail() });
            mail.setSubject('Test Email');
            mail.setPlainTextBody('This is a test email.');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            System.debug('Email sent successfully.');
        } catch (Exception ex) {
            System.debug('Error sending email: ' + ex.getMessage());
        }
    }
}