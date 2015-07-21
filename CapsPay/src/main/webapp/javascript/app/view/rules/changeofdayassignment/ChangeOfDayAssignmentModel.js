/**
 * Admin's rules - Change Of Day Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define(
		'CapsPay.view.rules.changeofdayassignment.ChangeOfDayAssignmentModel',
		{
			extend : 'Ext.app.ViewModel',
			requires : [ 'CapsPay.model.rules.ChangeOfDayAssignment' ],
			alias : 'viewmodel.rules-changeofdayassignment-viewmodel',
			stores : {
				/* ChangeOfDayAssignment store declaration */
				changeOfDayAssignmentList : {
					model : 'CapsPay.model.rules.ChangeOfDayAssignment',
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
						url : 'commonController/getContractTypeList',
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
						url : 'commonController/getContractTypeList',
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
						url : 'commonController/getContractTypeList',
						extraParams : {
							filterByParam : 'PROJECT-CATEGORY'
						},
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				// Change of Day combo list
				changeOfDayList : {
					model : 'CapsPay.model.rules.ChangeOfDay',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'changeOfDayController/getChangeOfDayComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
			/* declaration end */
			}
		});