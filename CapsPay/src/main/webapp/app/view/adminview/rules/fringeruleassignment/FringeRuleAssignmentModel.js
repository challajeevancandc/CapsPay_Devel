/**
 * Admin's rules - Fringe Rule Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.adminview.rules.fringeruleassignment.FringeRuleAssignmentModel',
		{
			extend : 'Ext.app.ViewModel',
			requires : [ 'CapsPay.model.rules.FringeRuleAssignment' ],
			alias : 'viewmodel.rules-fringeruleassignment-viewmodel',
			stores : {
				/* FringeRuleAssignment store declaration */
				fringeRuleAssignmentList : {
					model : 'CapsPay.model.rules.FringeRuleAssignment',
					autoLoad : false,
					autoDestroy : true,
					proxy : {
						type : 'ajax',
						url : 'fringeRuleAssignmentController/getFringeRuleAssignmentList',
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
				// Fringe Rule combo list
				fringeRuleList : {
					model : 'CapsPay.model.rules.FringeRule',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'fringeRuleController/getFringeRuleComboList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			/* declaration end */
			}
		});