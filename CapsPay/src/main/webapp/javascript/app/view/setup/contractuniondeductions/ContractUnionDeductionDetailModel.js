/**
 * This class is the view model for the set up contract-union-deduction detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contractuniondeductions.ContractUnionDeductionDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setupcontractuniondeductionviewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionDeduction' ],
	stores : {
		setupContractUnionDeductions : {
			model : 'CapsPay.model.setup.ContractUnionDeduction',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url :'contractUnionDeductionController/getContractUnionDeductionsList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		setupContractUnionLocals : {
			model : 'CapsPay.model.setup.ContractUnionDeduction',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url :'contractUnionDeductionController/getContractUnionLocalList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});