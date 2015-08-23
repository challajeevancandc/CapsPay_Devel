/**
 * This class is the view model for the overtime rule assignment view of the
 * application.
 * 
 * @author kshahu
 */
Ext.define(
		'CapsPay.view.adminview.rules.otruleassignment.OTRuleAssignmentModel',
		{
			extend : 'Ext.app.ViewModel',
			requires : [ 'CapsPay.model.rules.OTRuleAssignment' ],
			alias : 'viewmodel.rules-otruleassignment-viewmodel',
			stores : {
				/* OT Rule Assignment store declaration */
				otRuleAssignmentList : {
					model : 'CapsPay.model.rules.OTRuleAssignment',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : CapsPay.util.Helper.getServicePath()
								+ 'AssignedOTRules.json',
						reader : {
							type : 'json',
							rootProperty : 'AssignedOTRules'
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
				// OTRules combo list
				otRulesComboList : {
					model : 'CapsPay.model.rules.OTRules',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'otRulesController/getOTRulesComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},

				// for Day Number Combo list
				dayOfWeekComboList : {
					fields : [ 'dayOfWeek', 'dayOfWeekDescription' ],
					data : [ {
						"dayOfWeek" : "1",
						"dayOfWeekDescription" : "Sunday"
					}, {
						"dayOfWeek" : "2",
						"dayOfWeekDescription" : "Monday"
					}, {
						"dayOfWeek" : "3",
						"dayOfWeekDescription" : "Tuesday"
					}, {
						"dayOfWeek" : "4",
						"dayOfWeekDescription" : "Wednesday"
					}, {
						"dayOfWeek" : "5",
						"dayOfWeekDescription" : "Thrusday"
					}, {
						"dayOfWeek" : "6",
						"dayOfWeekDescription" : "Friday"
					}, {
						"dayOfWeek" : "7",
						"dayOfWeekDescription" : "Saturday"
					}
					// ...
					]
				}
			/*declaration end*/
			}
		});