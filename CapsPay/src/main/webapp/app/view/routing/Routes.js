Ext.define('CapsPay.view.routing.Routes', {
    extend: 'Ext.Mixin',
    processRoutes:function(tab){
    	 //setting active tab item 
    	 this.lookupReference('centerTabPanel').setActiveTab(tab);
    	 
    }
});