/**
 * This class is the view model for the set up contract-union detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunions.ContractUnionDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunion-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnion' ],
	stores : {
		setupContractUnions : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contracttUnionController/getContractUnionsList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		unionLocalsList : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contracttUnionController/getUnionLocalsList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});