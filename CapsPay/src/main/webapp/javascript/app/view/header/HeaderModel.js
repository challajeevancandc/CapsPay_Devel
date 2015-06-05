/**
 * This class is the view model for the header section view of the application.
 */
Ext.define('CapsPay.view.header.HeaderModel', {
    extend: 'Ext.app.ViewModel',
    requires:['CapsPay.model.ComboModel'],
    alias: 'viewmodel.headerviewmodel',
	stores:{
		/*Header section combo  store declaration*/
		eorList:{
			model:'CapsPay.model.ComboModel',
			data : [
				        {"id":"1", "name":"CAPS"},
				        {"id":"2", "name":"PAI"}
				    ]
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