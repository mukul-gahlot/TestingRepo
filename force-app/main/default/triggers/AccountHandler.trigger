trigger AccountHandler on Account (After insert) {
    AccountCreateController.CreateAccount(Trigger.new);
}