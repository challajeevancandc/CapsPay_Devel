/**
 * Admin's rules - Consec Day Rule Assignment view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.consecdayruleassignment.ConsecDayRuleAssignmentController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.rules-consecdayruleassignment-viewctrl',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ]

});
