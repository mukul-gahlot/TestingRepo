public class IntegrationOneOrgToAnother {
    public static void getIntegrationMethod() {
        HttpRequest req = new HttpRequest();
        
        String query = 'SELECT+Id,Name+FROM+Account';
        
        
        req.setEndpoint('callout:DataHandler/services/data/v49.0/query/?q=' + query);
        req.setMethod('GET');
        
        Http http = new Http();
        HttpResponse resp = http.send(req);
        
        // Check status and log response
        if (resp.getStatusCode() == 200) {
            System.debug('Success! Response Body: ' + resp.getBody());
        } else {
            System.debug('Error: ' + resp.getStatusCode() + ' - ' + resp.getStatus());
            System.debug('Body: ' + resp.getBody());
        }
    }
}