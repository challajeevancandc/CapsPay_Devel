/**
 * This class is the view model for the header section view of the application.
 */
Ext.define('CapsPay.view.header.HeaderModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.eor.Eor','CapsPay.model.client.Clients'],
    alias: 'viewmodel.headerviewmodel',
	stores:{
		/*Header section combo  store declaration*/
		/*EOR store declaration*/
		eorList:{
			model:'CapsPay.model.eor.Eor',
			 autoLoad: true,
			 proxy: {
		            type: 'ajax',
		            url:'eorController/getEorComboList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        },
		        listeners:{
		        	load:'setDefaultEorValue'
		        }
		},
		clientComboList : {
			model : 'CapsPay.model.client.Clients',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientsController/getClientsComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		projectComboList:{
			model:'CapsPay.model.ComboModel'
			//data:[]
		},
		batchTypeComboList:{
			model:'CapsPay.model.ComboModel',
				data : [{
					id : '0', name : 'All Batches'
				},{
					id : '1', name : 'Open Batches'
				}]
			//data:[]
		},
		batchComboList:{
			model:'CapsPay.model.ComboModel'
			//data:[]
		}
		/*declaration end*/
	}
    //TODO - add data, formulas and/or methods to support your view
});