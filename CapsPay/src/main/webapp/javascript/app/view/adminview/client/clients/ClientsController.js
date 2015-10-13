/*
 * Client - clients viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.client.clients.ClientsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.client-clients-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	initViewModel : function(viewModel){
		var clientListStore = this.getStore('clientList');
		clientListStore.getProxy().setExtraParams({'eorId' : Helper.getEorId()});
		clientListStore.load();
	}
});
