Ext.define('CapsPay.view.adminview.rules.otruleassignment.OtRuleAssignmentModel',
		{
			extend : 'Ext.app.ViewModel',
			requires : [ 'CapsPay.model.rules.OtRuleAssignment' ],
			alias : 'viewmodel.rules-otruleassignment-viewmodel',
			stores : {
				/* OT Rule Assignment store declaration */
				otRuleAssignmentList : {
					model : 'CapsPay.model.rules.OtRuleAssignment',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'otRuleAssignmentController/getOTRuleAssignmentList',
						reader : {
							type : 'json',
							rootProperty : 'AssignedOTRules'
						}
					}
				},

				// Budget combo list from lookup by BUDGET
				budgetComboList : {
					model : 'CapsPay.model.system.LookUpTable',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'lookupController/getContractTypeList',
						extraParams : {
							lookupName : 'BUDGET'
						},
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				// Budget combo list from lookup by PROJECT-SPECIAL-RULE
				specialRuleComboList : {
					model : 'CapsPay.model.system.LookUpTable',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'lookupController/getContractTypeList',
						extraParams : {
							lookupName : 'PROJECT-SPECIAL-RULE'
						},
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				// Budget combo list from lookup by PROJECT-CATEGORY
				projectCategoryComboList : {
					model : 'CapsPay.model.system.LookUpTable',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'lookupController/getContractTypeList',
						extraParams : {
							lookupName : 'PROJECT-CATEGORY'
						},
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				// OTRules combo list
				otRulesComboList : {
					model : 'CapsPay.model.rules.OtRule',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'otRulesController/getOtRulesComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},

				// dayType combo list
				otRuleAssigment_dayTypeComboList : {
					model : 'CapsPay.model.rules.OtRule',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'otRulesController/getDayTypeComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				// work Zone combo list 
				workZoneComboList : {
					model : 'CapsPay.model.rules.OtRule',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'otRulesController/getWorkZoneComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				// Schedule combo list 
				scheduleComboList : {
					model : 'CapsPay.model.rules.OtRule',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'otRulesController/getScheduleComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				
				unionLocalComboList : {
					model : 'CapsPay.model.rules.OtRule',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'otRulesController/getUnionLocalComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				
				// Occupation Code combo list
				occupationCodeComboList : {
					model : 'CapsPay.model.rules.OtRule',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'otRulesController/getWorkZoneComboList',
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
			/* declaration end */
			}
		});