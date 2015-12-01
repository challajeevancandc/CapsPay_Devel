/**
 * This class is the view model for the Projects view of client section in main
 * app.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.projects.ProjectsModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-projects-viewmodel',
	requires : ['CapsPay.model.client.Projects'],
	stores : {
		projectsList : {
			model : 'CapsPay.model.client.Projects',
			autoLoad : false,
			autoDestroy:true,
			proxy : {
				type : 'ajax',
				url : 'projectController/getProjectList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by BUDGET
		budgetList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					filterByParam : 'BUDGET'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by PROJECT-SPECIAL-RULE
		specialRuleList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					filterByParam : 'PROJECT-SPECIAL-RULE'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Budget combo list from lookup by PROJECT-CATEGORY
		projectCategoryList : {
			model : 'CapsPay.model.system.LookUpTable',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'lookupController/getContractTypeList',
				extraParams : {
					filterByParam : 'PROJECT-CATEGORY'
				},
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// Hire Location combo list from Hire Location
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
		}
	}

});