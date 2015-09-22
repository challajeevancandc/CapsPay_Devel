/**
 * Admin's rules - Prod Fee Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.prodfeeassignment.ProdFeeAssignmentModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.rules.ProdFeeAssignment' ],
	alias : 'viewmodel.rules-prodfeeassignment-viewmodel',
	stores : {
		/* ProdFeeAssignment store declaration */
		prodFeeAssignmentList : {
			model : 'CapsPay.model.rules.ProdFeeAssignment',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'productionFeeAssignmentController/getProductionFeeAssignmentList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		
		//Budget combo list from lookup by BUDGET
		budgetList:{
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'BUDGET'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		//Budget combo list from lookup by PROJECT-SPECIAL-RULE
		specialRuleList : {
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'PROJECT-SPECIAL-RULE'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		},
		//Budget combo list from lookup by PROJECT-CATEGORY
		projectCategoryList : {
			model:'CapsPay.model.system.LookUpTable',
			autoLoad: true,
			proxy: {
		            type: 'ajax',
		            url:'lookupController/getContractTypeList',
		            extraParams:{
		            	filterByParam:'PROJECT-CATEGORY'		            	
		            },
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
	/* declaration end */
	}
});