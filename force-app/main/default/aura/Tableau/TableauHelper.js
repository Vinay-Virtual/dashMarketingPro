({
    getContactRecordId: function(component, event, helper) {
        var urlParams = new URLSearchParams(window.location.search);
        var contactRecordId = urlParams.get('Id');
        component.set("v.contactRecordId", contactRecordId);
        helper.constructTableauURL(component, event, helper);
    },

    constructTableauURL: function(component, event, helper) {
        var contactRecordId = component.get("v.contactRecordId");
        var tableauURL = "https://prod-useast-b.online.tableau.com/t/dashmarketinggroup/views/CustomerProfile4/CustomerProfile?:origin=card_share_link&:embed=n&Contact_Record_ID=" + contactRecordId;
        component.set("v.tableauURL", tableauURL);
    }
})