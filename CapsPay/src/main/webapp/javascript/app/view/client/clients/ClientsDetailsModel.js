/**
 * This class is the view model for the overtime detail view  of the application.
 */
Ext.define('CapsPay.view.client.clients.ClientsDetailsModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.ClientsModel'],
    alias: 'viewmodel.clientsviewmodel',
	stores:{
		/*OT Rules store declaration*/
		clientsList:{
			model:'CapsPay.model.ClientsModel',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:CapsPay.util.Helper.getServicePath()+'Clients.json',
		            reader: {
		                type: 'json',
		                rootProperty: 'Clients'
		            }
		        }
		}

	}
});