/**
 * This class is the view model for the client detail view  of the application.
 * @author kshahu
 */
Ext.define('CapsPay.view.client.clients.ClientsDetailsModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.client.Clients'],
    alias: 'viewmodel.clientsviewmodel',
	stores:{
		/*Clients store declaration*/
		clientsList:{
			model:'CapsPay.model.client.Clients',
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