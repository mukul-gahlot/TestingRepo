global class WeeklyAccountReportCreate implements Database.Batchable<sObject>, Database.Stateful {

    global List<String> getFieldApiNames = new List<String>();
    global List<String> getFieldsLabel = new List<String>();

    global Database.QueryLocator start(Database.BatchableContext BC) {
        List<Schema.FieldSetMember> fieldsDetails = Schema.SObjectType.Account.fieldSets.getMap().get('Account_Field_Set').getFields();

        for (Schema.FieldSetMember field : fieldsDetails) {
            getFieldApiNames.add(field.getFieldPath());
            getFieldsLabel.add(field.getLabel());
        }

        String query = 'SELECT ' + String.join(getFieldApiNames, ',') + ' FROM Account WHERE CreatedDate = LAST_N_DAYS:7';
        System.debug('Running Query: ' + query);
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Account> accountRecordList) {
        try {
            if (accountRecordList.isEmpty()) {
                System.debug('No account records found in the past 7 days.');
                return;
            }

            String csvColumnHeader = String.join(getFieldsLabel, ',');
            String csvFileBody = '';

            for (Account accountRecord : accountRecordList) {
                List<String> rowValues = new List<String>();
                for (String fieldApiName : getFieldApiNames) {
                    Object value = accountRecord.get(fieldApiName);
                    rowValues.add(value != null ? String.valueOf(value) : '');
                }
                csvFileBody += String.join(rowValues, ',') + '\n';
            }

            csvFileBody = csvColumnHeader + '\n' + csvFileBody;

            // Send email with attachment
            sendEmailWithAttachment(csvFileBody, 'Weekly_Account_Report.csv');

        } catch (Exception ex) {
            System.debug('Error: ' + ex.getMessage());
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('Batch process finished.');
    }

    // Method to send email with attachment (your provided approach)
    public void sendEmailWithAttachment(String csvFileBody, String csvFileName) {
        try {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new String[] { 'mukul.gahlot@algocirrus.com' });
            mail.setSubject('Account Weekly Report');
            mail.setPlainTextBody('Please find attached the weekly account report.');

            Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
            attachment.setFileName(csvFileName);
            attachment.setBody(Blob.valueOf(csvFileBody));
            attachment.setContentType('text/csv');

            mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });

            // Optional: Sender display name
           // mail.setSenderDisplayName('Weekly Report Bot');

            // Optional: Org-Wide Email Address (only if enforced / required)
            // mail.setOrgWideEmailAddressId('0D2XXXXXXXXXXXX');

            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });

            System.debug('Email sent successfully.');
        } catch (Exception ex) {
            System.debug('Error sending email: ' + ex.getMessage());
        }
    }
}