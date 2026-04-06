({
    init : function(component, event, helper) {
        helper.countTotalLeads(component);
        component.set('v.mycolumns', [
            // {label: 'Id', fieldName: 'Id', type: 'text'},
            {label: 'Name', fieldName: 'Name', type: 'text'},
            {label: '# of Spaces', fieldName: 'of_Spaces__c', type: 'text'},
            {label: 'Parking Location', fieldName: 'parkingLocation', type: 'text'},
            {label: 'Company', fieldName: 'Company', type: 'text'},
        ]);
    },
    loadMoreData: function (component, event, helper) {
        component.set('v.loadMoreStatus', 'Loading');
        component.set('v.isLoadAllowed', false);
        helper.fetchLeads(component, component.get('v.offsetRows'))
        
    }
})