/**
 * This class is the view model for the set up contract hire locations detail view of the application.
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.contracthirelocations.ContractHireLocationModel', {
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.setup.ContractHireLocation', 'CapsPay.model.system.HireLocation', 'CapsPay.model.setup.Contracts'],
	alias : 'viewmodel.setup-contracthirelocations-viewmodel',
	stores : {
		/* Contract hire locations store declaration */
		setupContractHireLocationsList : {
			model : 'CapsPay.model.setup.ContractHireLocation',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractHireLocationController/getContractHireLocationsList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		hireLocationList : {
			model : 'CapsPay.model.system.HireLocation',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'hireLocationController/getHireLocationComboList',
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
		}
	/* declaration end */
	}
});