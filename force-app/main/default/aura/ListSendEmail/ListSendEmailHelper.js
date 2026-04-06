({
    getEmailTemplates: function(component,templatesFolder) {
        // var listType = component.get('listType');
        var action = component.get("c.fetchEmailTemplates");
        action.setParams({templatesFolder:templatesFolder});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(response.getReturnValue())
                component.set("v.emailTemplates", response.getReturnValue());
            } else {
                console.error("Error fetching email templates");
            }
        });
        $A.enqueueAction(action);
    },
    getEmails: function(component,templatesFolder) {
        var action = component.get("c.fetchEmails");
        action.setParams({'templatesFolder':templatesFolder});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(response.getReturnValue())
                component.set("v.emailList", response.getReturnValue());
            } else {
                console.error("Error fetching email templates");
            }
        });
        $A.enqueueAction(action);
    },
    loadTemplateBody: function(component) {
        var templateId = component.get("v.selectedTemplate");
        var emailbody = '';
        var emailSubject = '';
        if(templateId != ''){
            var emailTemplates = component.get("v.emailTemplates");
            console.log(emailTemplates)
            emailTemplates.forEach(function (element) {
                if (element.Id == templateId && element.HtmlValue != null) {
                    if(element.EnhancedLetterheadId != null){
                        if(element.EnhancedLetterhead.LetterheadHeader != null){
                            emailbody = element.EnhancedLetterhead.LetterheadHeader;
                        }
                    }
                    emailbody += element.HtmlValue;
                    if(element.EnhancedLetterheadId != null){
                        if(element.EnhancedLetterhead.LetterheadFooter != null){
                            emailbody += element.EnhancedLetterhead.LetterheadFooter;
                        }
                    }
                    emailSubject = element.Subject;
                }
            });
        }
        console.log(emailbody)
        component.set("v.templateBody", emailbody);
        component.set("v.subject", emailSubject);     
    },
    sendListEmails: function(component,getContactIds,getSubject,getbody,fromAddress){
        console.log('fromAddress==>',fromAddress);
        component.set("v.isOpen", false);
        var templateId = component.get("v.selectedTemplate");
        var listType = component.get("v.listType");
        //var templatesFolder = component.get("v.templatesFolder");
        console.log('listType=>'+listType);
        if(component.get("v.viewType") == 'existing'){
            var action = component.get("c.sendTemplateEmail");
            action.setParams({templateId:templateId,contactIds:getContactIds,fromAddress:fromAddress,listType:listType});
        }
        else {
            var action = component.get("c.sendCustomEmail");
            action.setParams({contactIds:getContactIds,subject:getSubject,body:getbody,fromAddress:fromAddress,listType:listType});
        }
        action.setCallback(this, function(response) {
            var state = response.getState();
            console.log(state)
            console.log(response.getReturnValue())
            if(state === "SUCCESS") {
                var status = response.getReturnValue();
                if(status.Status === "Success") {
                    component.find('notifLib').showToast({
                        "title": "Email sent successfully!",
                        "variant": "success"
                    });
                } 
                else {
                    component.find('notifLib').showToast({
                        "title": "Something went wrong!",
                        "variant": "error"
                    });
                }
            }
        })
        $A.enqueueAction(action);
    }
})