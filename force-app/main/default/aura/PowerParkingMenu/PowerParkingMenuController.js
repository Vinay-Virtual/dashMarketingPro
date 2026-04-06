({
    onLoad: function(component,event, helper){
        var url = window.location.href;
        // console.log('Current URL: ' + url);
        var name = url.split('n/')
        // console.log('name==>'+name)
        // console.log('final==>'+name[1])
        component.set("v.selectedMenu", name[1]);
        var href = "https://dashmarketingllc.lightning.force.com/lightning/n/";
        var menuItems = [
            {label : 'Home', iconName: "utility:home", urlName: 'Home_Power_Parking'},
            {label : 'Customers', iconName: "utility:people", urlName: 'Customers1'},
            {label : 'Subscriptions', iconName: "utility:funding_requirement", urlName: 'Subscriptions1'},
            {label : 'Bookings', iconName: "utility:phone_portrait", urlName: 'Bookings'},
            {label : 'Website', iconName: "utility:http", urlName: 'Website'},
            {label : 'Campaigns', iconName: "utility:campaign", urlName: 'Campaign'},
            {label : 'Locations', iconName: "utility:checkin", urlName: 'Parking_Location'},
            {label : 'Find Customers', iconName: "utility:search", urlName: 'Find_Customers'},
            {label : 'Manage Leads', iconName: "utility:workforce_engagement", urlName: 'Manage_Leads'},
            {label : 'My Account', iconName: "utility:meet_focus_equal", urlName: 'My_Account'},
            {label : 'Support', iconName: "utility:report_issue", urlName: 'Support'},
            {label : 'Resources', iconName: "utility:custom_apps", urlName: 'Resources'},
            ];
        component.set("v.menuItems", menuItems);
        component.set("v.menuHref", href);
    },
})
//class="slds-nav-vertical__item slds-is-active"