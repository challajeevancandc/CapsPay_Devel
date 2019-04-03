/**
 * This class is the view model for the set up contract-union-benefit detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunionbenefits.ContractUnionBenefitModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunionbenefit-viewmodel',
	requires : ['CapsPay.model.setup.ContractUnionBenefit', 'CapsPay.model.setup.Contracts'],
	stores : {
		setupContractUnionBenefitList : {
			model : 'CapsPay.model.setup.ContractUnionBenefit',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionBenefitController/getContractUnionBenefitList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractList : {
			model : 'CapsPay.model.setup.Contracts',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'contractController/getContractComboList',
				extraParams : {
					filterByParam : 'deleted',
					orderByParam1 : 'contractName',
					orderByParam2 : 'contractType'

				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		contractUnionComboListByContractId : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			// autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'contractUnionController/getContractUnionComboListByContractId',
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
		},
		xmlContractTypeList : {
			model : 'CapsPay.model.setup.XMLContractType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'projectBenefitGroupController/getXMLContractTypeList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});