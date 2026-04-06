({
    getEvents : function(component, event, helper) {
        var templatesFolder = event.getParam("templatesFolder");
        var evtValue = event.getParam("listType");
        var selContactIds = event.getParam("selectedContactId");
        var selRows = event.getParam("selectedContactId");
        console.log('LS 9==>'+evtValue+'=='+selContactIds+'=='+selRows)
        component.set("v.templatesFolder",templatesFolder);
        component.set("v.listType",evtValue);
        component.set("v.selContactIds",selContactIds);
        component.set("v.selRows",selRows);
        helper.getEmails(component,templatesFolder);
        helper.getEmailTemplates(component,templatesFolder);
	},

    openPopup: function(component, event, helper) {
        var selectedRows = component.get("v.selRows")
        console.log('selectedRows==>',selectedRows);
        var selectedRowsLength = selectedRows.length;
        if(selectedRowsLength > 0){
            component.set("v.toEmail", selectedRowsLength+' Recipients');
            component.set("v.isOpen", true);
        }
        else 
        {
            component.find('notifLib').showToast({
                "title": "Record not selected",
                "variant": "error"
            });
        }
    },
    closePopup: function(component, event, helper) {
        // Close the popup
        component.set("v.isOpen", false);
    },
    handleTemplateChange: function (component, event) {
        var changeValue = event.getParam("value");
        component.set("v.viewType",changeValue)     
    },
    selectTemplate: function(component, event, helper) {
        var selectedTemplateId = component.get("v.selectedTemplate");
        console.log("Selected Template Id: ", selectedTemplateId);
        // component.set("v.isOpen", false);
        helper.loadTemplateBody(component,selectedTemplateId);
    },
    handleSendMailClick: function(component,event,helper){
        var getContactIds = component.get("v.selContactIds");
        var fromAddress = component.find('from_email').get("v.value");
        var getSubject = '';
        var getbody = '';
        var err = 0;
        var mssg = '';
        if(component.get("v.viewType") == 'custom'){
            getSubject = component.find('subject').get("v.value");
            getbody = component.find('emailbody').get("v.value");
            if(getSubject == '' || getSubject == undefined){
                err = 1;
                mssg = 'Enter Subject';
            } else if(getbody == '' || getbody == undefined){
                err = 1;
                mssg = 'Enter Body';
            }
        } else {
            var templateId = component.find('template_id').get("v.value");
            if(templateId == ''){
                err = 1;
                mssg = 'Select Template';
            }
        }
        console.log(getSubject +'=='+getbody)
        if(err == 1){
            component.find('notifLib').showToast({
                "title": mssg,
                "variant": "error"
            });
        }
        else {
            helper.sendListEmails(component, getContactIds, getSubject, getbody,fromAddress);
        }
    },
})