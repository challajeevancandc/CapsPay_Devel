/**
 * Admin's rules - Consec Day Rule Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext
		.define(
				'CapsPay.view.rules.consecdayruleassignment.ConsecDayRuleAssignmentModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.rules.ConsecDayRuleAssignment' ],
					alias : 'viewmodel.rules-consecdayruleassignment-viewmodel',
					stores : {
						/* ConsecDayRuleAssignment store declaration */
						consecDayRuleAssignmentList : {
							model : 'CapsPay.model.rules.ConsecDayRuleAssignment',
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
						// Consec Day Rules combo list
						consecDayRulesList : {
							model : 'CapsPay.model.rules.ConsecDayRules',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'consecDayRulesController/getConsecDayRulesComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});