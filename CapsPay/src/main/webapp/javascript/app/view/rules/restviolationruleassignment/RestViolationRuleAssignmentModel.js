/**
 * Admin's rules - Rest Violation Rule Assignment viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.rules.restviolationruleassignment.RestViolationRuleAssignmentModel',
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
						}
					/* declaration end */
					}
				});