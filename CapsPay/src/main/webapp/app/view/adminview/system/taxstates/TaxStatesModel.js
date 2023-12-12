Ext.define('CapsPay.view.adminview.system.taxstates.TaxStatesModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.system-taxstates-viewmodel',
	requires : ['CapsPay.model.system.TaxStates'],
	stores : {
		systemTaxStates : {
			model : 'CapsPay.model.system.TaxStates',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'taxStatesController/getAllTaxStatesValues',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		},
	}

});