trigger SelectLayoutHandler on Account (before update) {
    SelectLayoutController.AssignLayout(Trigger.oldMap, Trigger.new);
}