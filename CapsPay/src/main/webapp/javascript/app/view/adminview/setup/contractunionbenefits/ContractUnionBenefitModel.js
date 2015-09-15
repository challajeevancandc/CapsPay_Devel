/**
 * This class is the view model for the set up contract-union-benefit detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunionbenefit-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnionBenefit' ],
	stores : {
		setupContractUnionBenefitGroups : {
			model : 'CapsPay.model.setup.ContractUnionBenefit',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionBenefitController/getContractUnionBenefitGroupsList',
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
				url :'contractUnionBenefitController/getContractUnionLocalList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for BenefitGroupCombo List
		benefitGroupComboList : {
			model : 'CapsPay.model.setup.BenefitGroup',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'benefitGroupController/getBenefitGroupComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});