/**
 * Admin's rules - Rest Violation Rule Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.restviolationruleassignment.RestViolationRuleAssignmentController',
				{
					extend : 'Ext.app.ViewController',
					alias : 'controller.rules-restviolationruleassignment-viewctrl',
					/*
					 * this mixin provides the save/delete/update/clear/refresh
					 * functionality on respective button click
					 */
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

				});
