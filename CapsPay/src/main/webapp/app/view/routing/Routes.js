Ext.define('CapsPay.view.routing.Routes', {
    extend: 'Ext.Mixin',
    processRoutes:function(tab){
    	 //setting active tab item
    	var me = this;
    	
    	if (me && me.lookupReference('centerTabPanel')) {
    		me.lookupReference('centerTabPanel').setActiveTab(tab);
    	}
    	 
    }
});