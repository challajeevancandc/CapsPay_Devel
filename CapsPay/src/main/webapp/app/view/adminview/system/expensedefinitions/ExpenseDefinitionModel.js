/**
 * This class is the view model for the ExpDefinition detail adminview of system section in admin app.
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.expensedefinitions.ExpenseDefinitionModel', {
    extend : 'Ext.app.ViewModel',
    alias : 'viewmodel.system-expensedefinition-viewmodel',
    requires : ['CapsPay.model.system.ExpenseDefinition'],
	stores:{
		systemExpenseDefinitionList : {
			 model : 'CapsPay.model.system.ExpenseDefinition',
			 autoLoad : true,
			 timeout : 120000,
			 proxy : {
		            type : 'ajax',
		            url : 'expenseDefinitionController/getExpenseDefinitionList',
		            reader : {
		                type : 'json',
		                rootProperty : ''
		            }
		        }
		},
		
		// for contract name combo list
		contractComboList : {
			model : 'CapsPay.model.setup.Contracts',
			autoLoad : true,
			autoDestroy : true,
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
	}
   
});