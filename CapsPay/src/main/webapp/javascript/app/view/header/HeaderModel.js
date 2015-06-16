/**
 * This class is the view model for the header section view of the application.
 */
Ext.define('CapsPay.view.header.HeaderModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.eor.Eor'],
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
		clientList:{
			model:'CapsPay.model.ComboModel'
			//data:[]
		},
		projectList:{
			model:'CapsPay.model.ComboModel'
			//data:[]
		},
		batchList:{
			model:'CapsPay.model.ComboModel'
			//data:[]
		}
		/*declaration end*/
	}
    //TODO - add data, formulas and/or methods to support your view
});