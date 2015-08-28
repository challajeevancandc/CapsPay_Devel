/**
 * This class is the view model for the set up contract-union-benefit detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunionbenefit-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionBenefit' ],
	stores : {
		setupContractUnionBenefitGroups : {
			model : 'CapsPay.model.setup.ContractUnionBenefit',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionBenefitController/getContractUnionBenefitGroupsList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		setupContractUnionLocals : {
			model : 'CapsPay.model.setup.ContractUnionBenefit',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionBenefitController/getContractUnionLocalList',// CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});