trigger UpdateCheckBoxAfterConversion on Lead (after update) {
     if(Trigger.isAfter && Trigger.isUpdate){
        UpdateCheckBoxAfterConversionHandler.updateCheckBoxes(Trigger.new);
    }
}