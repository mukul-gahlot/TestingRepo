public class CountRating {
    public static void methodToCountRating() {
        List<Account> accountList = [SELECT Id, Rating FROM Account WHERE Rating != null];
        Map<String, Integer> ratingWithCount = new Map<String, Integer>();
        for (Account acc : accountList) {
            String accountRating = acc.Rating;
            if (!ratingWithCount.containsKey(accountRating)) {
                ratingWithCount.put(accountRating, 0);
            }
            Integer count = ratingWithCount.get(accountRating) + 1;
            ratingWithCount.put(accountRating, count);
        }
        System.debug(ratingWithCount);
    }
}