/**
 * Admin's rules - Night Premium Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext
		.define(
				'CapsPay.view.rules.nightpremiumassignment.NightPremiumAssignmentModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.rules.NightPremiumAssignment' ],
					alias : 'viewmodel.rules-nightpremiumassignment-viewmodel',
					stores : {
						/* NightPremiumAssignment store declaration */
						nightPremiumAssignmentList : {
							model : 'CapsPay.model.rules.NightPremiumAssignment',
							autoLoad : false,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : '',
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
						// Night Premium combo list
						nightPremiumComboList : {
							model : 'CapsPay.model.rules.NightPremium',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'nightPremiumController/getNightPremiumComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});