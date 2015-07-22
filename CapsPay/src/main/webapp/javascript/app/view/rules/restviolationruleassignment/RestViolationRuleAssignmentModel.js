/**
 * Admin's rules - Rest Violation Rule Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext
		.define(
				'CapsPay.view.rules.restviolationruleassignment.RestViolationRuleAssignmentModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.rules.RestViolationRuleAssignment' ],
					alias : 'viewmodel.rules-restviolationruleassignment-viewmodel',
					stores : {
						/* RestViolationRuleAssignment store declaration */
						restViolationRuleAssignmentList : {
							model : 'CapsPay.model.rules.RestViolationRuleAssignment',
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
						// Rest Violation Rules combo list
						restViolationRulesComboList : {
							model : 'CapsPay.model.rules.RestViolationRules',
							autoLoad : true,
							proxy : {
								type : 'ajax',
								url : 'restViolationRulesController/getRestViolationRulesComboList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});